import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads.dart';
import '../../core/location.dart';
import '../../core/providers.dart';
import '../../data/holidays.dart';
import '../../data/live_feed.dart';
import '../../data/timetable.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../common/common_widgets.dart';
import '../shell/tab_scaffold.dart';

/// The station nearest the user (or the one they picked), and when the next
/// train leaves it in each direction.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final timetable = ref.watch(timetableProvider);
    return TabScaffold(
      title: l10n.navHome,
      body: switch (timetable) {
        AsyncData(:final value) => _HomeBody(timetable: value.timetable),
        AsyncError() => MessageView.error(
          context: context,
          message: l10n.dataError,
          onRetry: () => ref.invalidate(timetableProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

/// Beyond this, the nearest station isn't offered.
const maxNearestMetres = 50000.0;

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.timetable});

  final Timetable timetable;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    // The picker returns the chosen station's id.
    final id = await context.pushNamed<String>(Routes.pickStation);
    if (id != null) ref.read(chosenStationProvider.notifier).choose(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chosenId = ref.watch(chosenStationProvider);
    final location = ref.watch(locationProvider);

    final position = location.value;
    final here = (position?.lat != null)
        ? timetable.nearest(position!.lat!, position.lon!)
        : null;
    final chosen = chosenId == null ? null : timetable.station(chosenId);
    // Far from every line, "nearest" means nothing: ask for a station.
    final nearby = here != null && here.$2 <= maxNearestMetres ? here.$1 : null;
    final station = chosen ?? nearby;

    if (station == null && here != null && nearby == null) {
      return MessageView(
        icon: Icons.wrong_location_outlined,
        message: l10n.homeFar,
        details: l10n.locationExplain,
        actionLabel: l10n.homePickStation,
        onAction: () => _pick(context, ref),
      ).withSecondary(
        label: l10n.actionRetry,
        onPressed: () => ref.invalidate(locationProvider),
      );
    }

    if (station == null) {
      if (location.isLoading) return LoadingView(message: l10n.homeLocating);
      final problem = position?.problem ?? LocationProblem.unavailable;
      final service = ref.read(locationServiceProvider);
      return MessageView(
        icon: Icons.location_off_outlined,
        message: switch (problem) {
          LocationProblem.serviceOff => l10n.locationServiceOff,
          LocationProblem.denied ||
          LocationProblem.deniedForever => l10n.locationDenied,
          LocationProblem.unavailable => l10n.locationUnavailable,
        },
        details: l10n.locationExplain,
        actionLabel: l10n.homePickStation,
        onAction: () => _pick(context, ref),
      ).withSecondary(
        label:
            problem == LocationProblem.unavailable ||
                problem == LocationProblem.denied
            ? l10n.actionRetry
            : l10n.locationOpenSettings,
        onPressed: () async {
          if (problem == LocationProblem.serviceOff ||
              problem == LocationProblem.deniedForever) {
            await service.openSettings(problem);
          }
          ref.invalidate(locationProvider);
        },
      );
    }

    final metresAway = (position?.lat != null)
        ? metres(position!.lat!, position.lon!, station.lat, station.lon)
        : null;
    final distance = metresAway != null && metresAway <= maxNearestMetres
        ? metresAway
        : null;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(liveFeedProvider);
        ref.invalidate(locationProvider);
        await ref.read(locationProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _StationHeader(
            station: station,
            chosen: chosen != null,
            distance: distance,
            onChange: () => _pick(context, ref),
            onNearest: chosen == null
                ? null
                : () => ref.read(chosenStationProvider.notifier).choose(null),
          ),
          const SizedBox(height: 12),
          const ServiceChip(),
          const SizedBox(height: 4),
          ..._directionCards(context, ref, station),
          const SizedBox(height: 16),
          const Center(child: AdBanner()),
        ],
      ),
    );
  }

  List<Widget> _directionCards(
    BuildContext context,
    WidgetRef ref,
    Station station,
  ) {
    final (day, _) = ref.watch(todayServiceProvider);
    final groups = timetable.departuresAt(station, day);
    if (groups.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppLocalizations.of(context).stationNoDepartures,
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    return [
      for (final group in groups)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: DirectionCard(
            timetable: timetable,
            station: station,
            group: group,
          ),
        ),
    ];
  }
}

extension on MessageView {
  /// Adds a second, text button under the view.
  Widget withSecondary({
    required String label,
    required VoidCallback onPressed,
  }) => Column(
    children: [
      Expanded(child: this),
      Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: TextButton(onPressed: onPressed, child: Text(label)),
      ),
    ],
  );
}

class _StationHeader extends ConsumerWidget {
  const _StationHeader({
    required this.station,
    required this.chosen,
    required this.distance,
    required this.onChange,
    required this.onNearest,
  });

  final Station station;
  final bool chosen;
  final double? distance;
  final VoidCallback onChange;
  final VoidCallback? onNearest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final timetable = ref.watch(timetableProvider).value!.timetable;
    final distance = this.distance;
    return Card(
      color: colors.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.goNamed(
          Routes.stationDetail,
          pathParameters: {'stationId': station.id},
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chosen ? l10n.homeChosen : l10n.homeNearest,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                station.localName(languageCode),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (distance != null)
                Text(
                  l10n.homeDistance(
                    distanceText(distance, languageCode),
                    (distance / 80).ceil(),
                  ),
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in {for (final l in station.lines) l.line})
                    if (timetable.line(id) case final line?)
                      LineBadge(line: line),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onChange,
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(l10n.homeChangeStation),
                  ),
                  if (onNearest != null)
                    TextButton.icon(
                      onPressed: onNearest,
                      icon: const Icon(Icons.near_me_outlined),
                      label: Text(l10n.homeUseNearest),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Weekday timetable", or the holiday that makes today a Sunday service.
class ServiceChip extends ConsumerWidget {
  const ServiceChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final (day, holiday) = ref.watch(todayServiceProvider);
    final text = holiday != null
        ? l10n.serviceHoliday(holidayName(holiday.name, languageCode))
        : switch (day) {
            DayType.weekday => l10n.serviceWeekday,
            DayType.saturday => l10n.serviceSaturday,
            DayType.sunday => l10n.serviceSunday,
          };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ActionChip(
        avatar: Icon(
          holiday != null ? Icons.celebration_outlined : Icons.event_outlined,
          size: 18,
        ),
        label: Text(text),
        onPressed: () => context.pushNamed(Routes.holidays),
      ),
    );
  }
}

/// The next train in one direction, with a countdown, and the ones after it.
class DirectionCard extends ConsumerStatefulWidget {
  const DirectionCard({
    super.key,
    required this.timetable,
    required this.station,
    required this.group,
  });

  final Timetable timetable;
  final Station station;
  final DirectionDepartures group;

  @override
  ConsumerState<DirectionCard> createState() => _DirectionCardState();
}

class _DirectionCardState extends ConsumerState<DirectionCard> {
  bool _expanded = false;

  void _openTrain(Departure d) => context.pushNamed(
    Routes.train,
    pathParameters: {'trainId': d.train.id},
    queryParameters: {'station': widget.station.id},
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider)();
    final reports = ref.watch(liveReportsProvider);
    final group = widget.group;
    final towards =
        widget.timetable
            .stationOnLine(group.line.id, group.towards)
            ?.localName(languageCode) ??
        group.towards;

    final upcoming = [
      for (final d in group.departures)
        if (d.time + (reports[d.train.id]?.delay ?? 0) >= now.minute.floor()) d,
    ];
    final next = upcoming.isEmpty ? null : upcoming.first;
    final later = upcoming.skip(1).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 4, color: Color(0xFF000000 | group.line.color)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                LineBadge(line: group.line, short: true),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.towards(towards),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          if (next == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _NoMoreToday(
                timetable: widget.timetable,
                station: widget.station,
                group: group,
              ),
            )
          else ...[
            InkWell(
              onTap: () => _openTrain(next),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: _NextDeparture(
                  departure: next,
                  minutesLeft:
                      next.time +
                      (reports[next.train.id]?.delay ?? 0) -
                      now.minute,
                  report: reports[next.train.id],
                ),
              ),
            ),
            if (later.isNotEmpty) ...[
              const Divider(height: 1),
              // The later departures: three, or all of them when expanded.
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.thenAt,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      for (final d in _expanded ? later : later.take(3))
                        ActionChip(
                          label: Text(clock(d.time)),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _openTrain(d),
                        ),
                    ],
                  ),
                ),
              ),
              if (later.length > 3)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    tooltip: _expanded
                        ? MaterialLocalizations.of(context).expandedIconTapHint
                        : MaterialLocalizations.of(context)
                              .collapsedIconTapHint,
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(Icons.expand_more),
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _NextDeparture extends StatelessWidget {
  const _NextDeparture({
    required this.departure,
    required this.minutesLeft,
    required this.report,
  });

  final Departure departure;
  final double minutesLeft;
  final LiveReport? report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final soon = minutesLeft < 5;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          clock(departure.time),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Turns the accent colour as departure gets close.
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: theme.textTheme.titleMedium!.copyWith(
                  color: soon
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(countdown(l10n, minutesLeft)),
              ),
              Text(
                l10n.trainNumber(departure.train.number),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        LiveBadge(report: report),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}

class _NoMoreToday extends ConsumerWidget {
  const _NoMoreToday({
    required this.timetable,
    required this.station,
    required this.group,
  });

  final Timetable timetable;
  final Station station;
  final DirectionDepartures group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today =
        ref.watch(nowProvider).value?.date ?? ref.read(clockProvider)().date;
    final tomorrow = today.add(const Duration(days: 1));
    final day = dayTypeOf(tomorrow, ref.watch(holidaysProvider).holidays);
    final first = timetable
        .departuresAt(station, day)
        .where(
          (g) => g.line.id == group.line.id && g.direction == group.direction,
        )
        .expand((g) => g.departures)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.noMoreTrainsToday),
        if (first != null)
          Text(
            l10n.firstTomorrow(clock(first.time)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ],
    );
  }
}
