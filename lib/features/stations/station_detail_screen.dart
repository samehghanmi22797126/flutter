import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads.dart';
import '../../core/providers.dart';
import '../../data/timetable.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../common/common_widgets.dart';
import '../home/home_screen.dart';

/// A station's departures for today, one tab per direction.
class StationDetailScreen extends ConsumerWidget {
  const StationDetailScreen({super.key, required this.stationId});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final timetable = ref.watch(timetableProvider).value?.timetable;
    if (timetable == null) {
      return Scaffold(appBar: AppBar(), body: const LoadingView());
    }
    final station = timetable.station(stationId);
    if (station == null) {
      return Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: Icons.search_off,
          message: l10n.stationsNoResult(stationId),
        ),
      );
    }
    final (day, _) = ref.watch(todayServiceProvider);
    final groups = timetable.departuresAt(station, day);
    final uid = ref.watch(currentUidProvider);
    final favorite =
        ref
            .watch(profileProvider)
            .value
            ?.favoriteStations
            .contains(station.id) ??
        false;

    String towards(DirectionDepartures g) =>
        timetable
            .stationOnLine(g.line.id, g.towards)
            ?.localName(languageCode) ??
        g.towards;

    return DefaultTabController(
      length: groups.isEmpty ? 1 : groups.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(station.localName(languageCode)),
          actions: [
            IconButton(
              tooltip: l10n.seeOnMap,
              icon: const Icon(Icons.map_outlined),
              onPressed: () => context.goNamed(
                Routes.map,
                queryParameters: {'station': station.id},
              ),
            ),
            if (uid != null)
              IconButton(
                tooltip: favorite ? l10n.removeFavorite : l10n.addFavorite,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: Icon(
                    favorite ? Icons.star : Icons.star_border,
                    key: ValueKey(favorite),
                  ),
                ),
                onPressed: () => ref
                    .read(userDataProvider)
                    .setFavorite(uid, station.id, favorite: !favorite),
              ),
          ],
          bottom: groups.length < 2
              ? null
              : TabBar(
                  isScrollable: groups.length > 2,
                  tabs: [
                    for (final g in groups)
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LineBadge(line: g.line, short: true),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l10n.towards(towards(g)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            ref.read(chosenStationProvider.notifier).choose(station.id);
            context.goNamed(Routes.home);
          },
          icon: const Icon(Icons.home_outlined),
          label: Text(l10n.chooseThisStation),
        ),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: ServiceChip(),
            ),
            Expanded(
              child: groups.isEmpty
                  ? MessageView(
                      icon: Icons.event_busy_outlined,
                      message: l10n.stationNoDepartures,
                    )
                  : TabBarView(
                      children: [
                        for (final g in groups)
                          _DepartureList(station: station, group: g),
                      ],
                    ),
            ),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}

class _DepartureList extends ConsumerStatefulWidget {
  const _DepartureList({required this.station, required this.group});

  final Station station;
  final DirectionDepartures group;

  @override
  ConsumerState<_DepartureList> createState() => _DepartureListState();
}

class _DepartureListState extends ConsumerState<_DepartureList> {
  static const _rowHeight = 64.0;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    // Opens on the next departure, with one past one above it.
    final minute = ref.read(clockProvider)().minute;
    final next = widget.group.departures.indexWhere((d) => d.time >= minute);
    final first = next < 0 ? widget.group.departures.length - 1 : next - 1;
    _scroll = ScrollController(
      initialScrollOffset: (first < 0 ? 0 : first) * _rowHeight,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider)();
    final reports = ref.watch(liveReportsProvider);
    final departures = widget.group.departures;
    final nextIndex = departures.indexWhere(
      (d) => d.time + (reports[d.train.id]?.delay ?? 0) >= now.minute.floor(),
    );
    final languageCode = Localizations.localeOf(context).languageCode;
    final timetable = ref.watch(timetableProvider).value!.timetable;

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: 88),
      itemExtent: _rowHeight,
      itemCount: departures.length,
      itemBuilder: (context, index) {
        final d = departures[index];
        final past = nextIndex < 0 || index < nextIndex;
        final isNext = index == nextIndex;
        final terminus =
            timetable
                .stationOnLine(d.train.line, d.terminus)
                ?.localName(languageCode) ??
            d.terminus;
        return Opacity(
          opacity: past ? 0.5 : 1,
          child: ListTile(
            selected: isNext,
            selectedTileColor: theme.colorScheme.primaryContainer.withValues(
              alpha: 0.4,
            ),
            leading: Text(
              clock(d.time),
              style: theme.textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                fontWeight: isNext ? FontWeight.w700 : null,
              ),
            ),
            title: Text(l10n.trainNumber(d.train.number)),
            subtitle: Text(
              past
                  ? l10n.departed
                  : '${l10n.towards(terminus)} · ${countdown(l10n, d.time - now.minute)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: LiveBadge(report: reports[d.train.id]),
            onTap: () => context.pushNamed(
              Routes.train,
              pathParameters: {'trainId': d.train.id},
              queryParameters: {'station': widget.station.id},
            ),
          ),
        );
      },
    );
  }
}
