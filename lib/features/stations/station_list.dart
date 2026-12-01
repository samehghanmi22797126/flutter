import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/live_feed.dart';
import '../../data/timetable.dart';
import '../../l10n/app_localizations.dart';
import '../common/common_widgets.dart';

/// A searchable list of every station, favourites first.
class StationList extends ConsumerStatefulWidget {
  const StationList({super.key, required this.onTap});

  final void Function(Station station) onTap;

  @override
  ConsumerState<StationList> createState() => _StationListState();
}

class _StationListState extends ConsumerState<StationList> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// Whether [station] matches the search, in French or Arabic, ignoring
  /// accents and case.
  bool _matches(Station station, String query) {
    if (query.isEmpty) return true;
    final q = normalizeName(query);
    return (q.isNotEmpty && normalizeName(station.name).contains(q)) ||
        station.nameAr.contains(query.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final timetable = ref.watch(timetableProvider);
    final favorites =
        ref.watch(profileProvider).value?.favoriteStations ?? const [];

    return switch (timetable) {
      AsyncData(value: final loaded) => Builder(
        builder: (context) {
          final query = _query.text;
          final all = [
            for (final s in loaded.timetable.stations)
              if (_matches(s, query)) s,
          ];
          final favs = [
            for (final s in all)
              if (favorites.contains(s.id)) s,
          ];
          // Rows: section titles (String) and stations.
          final rows = <Object>[
            if (favs.isNotEmpty) ...[l10n.stationsFavorites, ...favs],
            if (favs.isNotEmpty) l10n.stationsAll,
            ...all,
          ];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SearchBar(
                  controller: _query,
                  hintText: l10n.stationsSearchHint,
                  leading: const Icon(Icons.search),
                  trailing: [
                    if (query.isNotEmpty)
                      IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .deleteButtonTooltip,
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_query.clear),
                      ),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: all.isEmpty
                    ? MessageView(
                        icon: Icons.search_off,
                        message: l10n.stationsNoResult(query.trim()),
                      )
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          if (row is String) {
                            return Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                16,
                                16,
                                16,
                                4,
                              ),
                              child: Text(
                                row,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                            );
                          }
                          final station = row as Station;
                          return _StationTile(
                            station: station,
                            timetable: loaded.timetable,
                            languageCode: languageCode,
                            favorite: favorites.contains(station.id),
                            onTap: () => widget.onTap(station),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      AsyncError() => MessageView.error(
        context: context,
        message: l10n.dataError,
        onRetry: () => ref.invalidate(timetableProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

class _StationTile extends StatelessWidget {
  const _StationTile({
    required this.station,
    required this.timetable,
    required this.languageCode,
    required this.favorite,
    required this.onTap,
  });

  final Station station;
  final Timetable timetable;
  final String languageCode;
  final bool favorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(favorite ? Icons.star : Icons.train_outlined),
      title: Text(station.localName(languageCode)),
      subtitle: Text(
        station.region == 'sahel' ? l10n.regionSahel : l10n.regionTunis,
      ),
      trailing: Wrap(
        spacing: 4,
        children: [
          for (final id in {for (final l in station.lines) l.line})
            if (timetable.line(id) case final line?)
              LineBadge(line: line, short: true),
        ],
      ),
      onTap: onTap,
    );
  }
}
