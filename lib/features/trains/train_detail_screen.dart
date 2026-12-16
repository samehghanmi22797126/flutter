import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/live_feed.dart';
import '../../data/timetable.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../common/common_widgets.dart';
import 'follow.dart';

/// One train's run today: its stops, where it is, what the live list says,
/// and a button to follow it.
class TrainDetailScreen extends ConsumerWidget {
  const TrainDetailScreen({super.key, required this.trainId, this.stationId});

  final String trainId;

  /// The station the user came from, as a route argument; the default
  /// station to follow it from.
  final String? stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final timetable = ref.watch(timetableProvider).value?.timetable;
    if (timetable == null) {
      return Scaffold(appBar: AppBar(), body: const LoadingView());
    }
    final train = timetable.train(trainId);
    if (train == null) {
      return Scaffold(
        appBar: AppBar(),
        body: MessageView(icon: Icons.search_off, message: l10n.trainNotToday),
      );
    }
    final line = timetable.line(train.line)!;
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider)();
    final (day, _) = ref.watch(todayServiceProvider);
    final runsToday = runsOn(train.days, day);
    final report = ref.watch(liveReportsProvider)[train.id];
    final delay = report?.status == LiveStatus.cancelled
        ? 0
        : report?.delay ?? 0;
    final progress = runsToday && report?.status != LiveStatus.cancelled
        ? timetable.progressOf(train, now.minute - delay)
        : null;
    final first = train.times[train.firstIndex];
    final last = train.times[train.lastIndex];
    final state = !runsToday
        ? l10n.trainNotToday
        : report?.status == LiveStatus.cancelled
        ? l10n.liveCancelled
        : progress != null
        ? l10n.trainRunning
        : now.minute < first + delay
        ? l10n.trainNotStarted
        : now.minute >= last + delay
        ? l10n.trainArrived
        : l10n.trainRunning;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: Text(l10n.trainNumber(train.number))),
          SliverToBoxAdapter(
            child: _Header(
              timetable: timetable,
              train: train,
              line: line,
              state: state,
              report: report,
              trackedLine: line.id == 'erriadh' || line.id == 'sahel',
            ),
          ),
          SliverList.builder(
            itemCount: timetable.stopsOf(train).length,
            itemBuilder: (context, index) {
              final stops = timetable.stopsOf(train);
              final stop = stops[index];
              final stationIndex = timetable
                  .directionStations(train)
                  .indexOf(stop.station);
              return _StopRow(
                timetable: timetable,
                train: train,
                stop: stop,
                delay: delay,
                isFirst: index == 0,
                isLast: index == stops.length - 1,
                passed: runsToday && now.minute >= stop.time + delay,
                current:
                    progress != null &&
                    (stationIndex == progress.from ||
                        stationIndex == progress.to),
                fraction: progress != null && stationIndex == progress.from
                    ? progress.fraction
                    : null,
                highlighted:
                    timetable.stationOnLine(train.line, stop.station)?.id ==
                    stationId,
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
      floatingActionButton: runsToday
          ? _FollowButton(
              timetable: timetable,
              train: train,
              stationId: stationId,
            )
          : null,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.timetable,
    required this.train,
    required this.line,
    required this.state,
    required this.report,
    required this.trackedLine,
  });

  final Timetable timetable;
  final Train train;
  final Line line;
  final String state;
  final LiveReport? report;
  final bool trackedLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    String name(String s) =>
        timetable.stationOnLine(line.id, s)?.localName(languageCode) ?? s;
    final origin = name(timetable.originOf(train));
    final destination = name(timetable.terminusOf(train));
    final departureTime = train.times[train.firstIndex];
    final arrivalTime = train.times[train.lastIndex];
    final report = this.report;
    final liveText = report == null
        ? (trackedLine ? l10n.liveNoReport : l10n.liveNotTracked)
        : report.status == LiveStatus.cancelled
        ? l10n.liveCancelled
        : report.seenAt == null
        ? (report.delay > 0 ? l10n.liveDelay(report.delay) : l10n.liveOnTime)
        : report.delay > 0
        ? l10n.liveDelayAt(report.delay, name(report.seenAt!))
        : l10n.liveOnTimeAt(name(report.seenAt!));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 6, color: Color(0xFF000000 | line.color)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LineBadge(line: line),
                  const SizedBox(height: 8),
                  Text(
                    l10n.towards(name(timetable.terminusOf(train))),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(daysText(l10n, train.days)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.trainSchedule,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _JourneyTime(
                            label: l10n.trainDeparture,
                            station: origin,
                            time: clock(departureTime),
                            icon: Icons.trip_origin,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Expanded(
                          child: _JourneyTime(
                            label: l10n.trainArrival,
                            station: destination,
                            time: clock(arrivalTime),
                            icon: Icons.location_on_outlined,
                            alignEnd: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.train, size: 18),
                        label: Text(state),
                      ),
                      const SizedBox(width: 8),
                      LiveBadge(report: report),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    liveText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (report?.seenTime case final seen?)
                    Text(
                      l10n.liveLastSeen(clock(seen)),
                      style: theme.textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.estimatedPosition,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyTime extends StatelessWidget {
  const _JourneyTime({
    required this.label,
    required this.station,
    required this.time,
    required this.icon,
    this.alignEnd = false,
  });

  final String label;
  final String station;
  final String time;
  final IconData icon;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alignment = alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          station,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            time,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

/// A stop on the timeline. The dot grows on the stretch the train is on, and
/// the line below it fills as the train moves along (AnimatedContainer).
class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.timetable,
    required this.train,
    required this.stop,
    required this.delay,
    required this.isFirst,
    required this.isLast,
    required this.passed,
    required this.current,
    required this.fraction,
    required this.highlighted,
  });

  final Timetable timetable;
  final Train train;
  final TrainStop stop;
  final int delay;
  final bool isFirst;
  final bool isLast;
  final bool passed;
  final bool current;

  /// How far the train is towards the next stop, when it left this one last.
  final double? fraction;
  final bool highlighted;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lineColor = Color(0xFF000000 | timetable.line(train.line)!.color);
    final languageCode = Localizations.localeOf(context).languageCode;
    final station = timetable.stationOnLine(train.line, stop.station);
    final dot = current ? 18.0 : 12.0;
    final fraction = this.fraction;

    return InkWell(
      onTap: station == null
          ? null
          : () => context.goNamed(
              Routes.stationDetail,
              pathParameters: {'stationId': station.id},
            ),
      child: Container(
        height: _height,
        color: highlighted
            ? colors.primaryContainer.withValues(alpha: 0.4)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    clock(stop.time),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      decoration: delay > 0 ? TextDecoration.lineThrough : null,
                      color: delay > 0 ? colors.onSurfaceVariant : null,
                    ),
                  ),
                  if (delay > 0)
                    Text(
                      clock(stop.time + delay),
                      style: TextStyle(
                        color: colors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 24,
              height: _height,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // The track: grey, filled in the line's colour where passed.
                  Positioned(
                    top: isFirst ? _height / 2 : 0,
                    bottom: isLast ? _height / 2 : 0,
                    child: Container(
                      width: 4,
                      color: passed ? lineColor : colors.outlineVariant,
                    ),
                  ),
                  if (fraction != null)
                    Positioned(
                      top: _height / 2,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 800),
                        width: 4,
                        height: _height / 2 + _height * fraction,
                        color: lineColor,
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: dot,
                    height: dot,
                    decoration: BoxDecoration(
                      color: passed || current ? lineColor : colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: lineColor, width: 3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                station?.localName(languageCode) ?? stop.station,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: highlighted || current ? FontWeight.w700 : null,
                  color: passed ? colors.onSurfaceVariant : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowButton extends ConsumerStatefulWidget {
  const _FollowButton({
    required this.timetable,
    required this.train,
    required this.stationId,
  });

  final Timetable timetable;
  final Train train;
  final String? stationId;

  @override
  ConsumerState<_FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<_FollowButton> {
  bool _busy = false;

  Future<void> _follow() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final now = ref.read(clockProvider)().minute;
    final stops = [
      for (final s in widget.timetable.stopsOf(widget.train))
        if (s.time > now &&
            s.station != widget.timetable.terminusOf(widget.train))
          s,
    ];
    if (stops.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.followNoStop)));
      return;
    }
    final preferred = stops.indexWhere(
      (s) =>
          widget.timetable.stationOnLine(widget.train.line, s.station)?.id ==
          widget.stationId,
    );
    final stop = await showModalBottomSheet<TrainStop>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _StopPicker(
        timetable: widget.timetable,
        train: widget.train,
        stops: stops,
        initial: preferred < 0 ? 0 : preferred,
      ),
    );
    if (stop == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final outcome = await followTrain(
        ref,
        timetable: widget.timetable,
        train: widget.train,
        station: widget.timetable.stationOnLine(
          widget.train.line,
          stop.station,
        )!,
        stationName: stop.station,
        departureMinute: stop.time,
        languageCode: languageCode,
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            outcome == FollowOutcome.confirmed
                ? l10n.followDone(widget.train.number)
                : l10n.followPushFailed,
          ),
        ),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.followFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      onPressed: _busy ? null : _follow,
      icon: _busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Icon(Icons.notifications_active_outlined),
      label: Text(l10n.followTrain),
    );
  }
}

class _StopPicker extends StatefulWidget {
  const _StopPicker({
    required this.timetable,
    required this.train,
    required this.stops,
    required this.initial,
  });

  final Timetable timetable;
  final Train train;
  final List<TrainStop> stops;
  final int initial;

  @override
  State<_StopPicker> createState() => _StopPickerState();
}

class _StopPickerState extends State<_StopPicker> {
  late int _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.followPickStation,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Flexible(
              child: RadioGroup<int>(
                groupValue: _selected,
                onChanged: (i) => setState(() => _selected = i ?? _selected),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (var i = 0; i < widget.stops.length; i++)
                      RadioListTile<int>(
                        value: i,
                        title: Text(
                          widget.timetable
                                  .stationOnLine(
                                    widget.train.line,
                                    widget.stops[i].station,
                                  )
                                  ?.localName(languageCode) ??
                              widget.stops[i].station,
                        ),
                        secondary: Text(clock(widget.stops[i].time)),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.of(context).pop(widget.stops[_selected]),
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(l10n.followTrain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
