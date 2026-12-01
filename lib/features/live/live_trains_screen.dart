import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/live_feed.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../common/common_widgets.dart';

/// Every train SNCFT's live list reports right now: a REST call (http),
/// shown with a FutureBuilder and a ListView.builder.
class LiveTrainsScreen extends ConsumerStatefulWidget {
  const LiveTrainsScreen({super.key});

  @override
  ConsumerState<LiveTrainsScreen> createState() => _LiveTrainsScreenState();
}

class _LiveTrainsScreenState extends ConsumerState<LiveTrainsScreen> {
  late Future<List<LiveTrain>> _future;
  bool _suburban = true;

  @override
  void initState() {
    super.initState();
    _future = ref.read(liveFeedClientProvider).fetch();
  }

  Future<void> _reload() {
    final future = ref.read(liveFeedClientProvider).fetch();
    setState(() {
      _future = future;
    });
    return future.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuLive),
        actions: [
          IconButton(
            tooltip: l10n.actionRetry,
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(l10n.liveSuburban)),
                ButtonSegment(value: false, label: Text(l10n.liveMainLines)),
              ],
              selected: {_suburban},
              onSelectionChanged: (s) => setState(() => _suburban = s.single),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<LiveTrain>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  return MessageView.error(
                    context: context,
                    message:
                        error is LiveFeedException &&
                            error.error == LiveFeedError.invalid
                        ? l10n.liveInvalid
                        : l10n.liveUnreachable,
                    onRetry: _reload,
                  );
                }
                final trains = [
                  for (final t in snapshot.data!)
                    if (t.suburban == _suburban) t,
                ]..sort((a, b) => _order(a).compareTo(_order(b)));
                if (trains.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      children: [
                        SizedBox(
                          height: 320,
                          child: MessageView(
                            icon: Icons.train_outlined,
                            message: l10n.liveEmpty,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    itemCount: trains.length + 1,
                    itemBuilder: (context, index) {
                      if (index == trains.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.liveSource,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        );
                      }
                      return _LiveTile(train: trains[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Trains under way first, then those to come, then cancelled and arrived.
int _order(LiveTrain t) => switch (t.status) {
  LiveStatus.running => 0,
  LiveStatus.planned => 1,
  LiveStatus.cancelled => 2,
  LiveStatus.done => 3,
};

class _LiveTile extends ConsumerWidget {
  const _LiveTile({required this.train});

  final LiveTrain train;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final last = ar
        ? train.lastStationAr ?? train.lastStation
        : train.lastStation;
    final next = ar
        ? train.nextStationAr ?? train.nextStation
        : train.nextStation;
    final status = switch (train.status) {
      LiveStatus.planned => l10n.liveStatusPlanned,
      LiveStatus.running => l10n.liveStatusRunning,
      LiveStatus.done => l10n.liveStatusDone,
      LiveStatus.cancelled => l10n.liveCancelled,
    };
    // A suburban train of one of our lines opens its timetable.
    final timetable = ref.watch(timetableProvider).value?.timetable;
    final lineId = lineOfRoute(train.route);
    final ours =
        (timetable != null && lineId != null && train.plainNumber != null)
        ? timetable.trainByNumber(lineId, train.plainNumber!)
        : null;

    return ListTile(
      onTap: ours == null
          ? null
          : () => context.pushNamed(
              Routes.train,
              pathParameters: {'trainId': ours.id},
            ),
      title: Row(
        children: [
          Text(
            train.number,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ar ? train.routeAr : train.route,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(status),
              if (train.status != LiveStatus.cancelled && train.delay > 0)
                Text(
                  l10n.liveDelay(train.delay),
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (train.arrivalForecast ?? train.arrivalPlanned case final at?)
                Text(l10n.liveArrival(at)),
            ],
          ),
          if (last != null)
            Text(next == null ? last : '$last → $next', maxLines: 1),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: train.status == LiveStatus.done ? 1 : train.progress,
            color: train.status == LiveStatus.cancelled
                ? theme.colorScheme.error
                : null,
          ),
        ],
      ),
      trailing: ours == null ? null : const Icon(Icons.chevron_right),
    );
  }
}
