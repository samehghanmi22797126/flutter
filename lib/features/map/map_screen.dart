import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads.dart';
import '../../core/location.dart';
import '../../core/providers.dart';
import '../../data/live_feed.dart';
import '../../data/timetable.dart';
import '../../data/tracks.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../common/common_widgets.dart';
import '../shell/tab_scaffold.dart';

enum _Region { tunis, sahel }

/// The lines on an OpenStreetMap map, with every running train where the
/// timetable (and its reported delay) puts it, updated every second.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.stationId});

  /// A station to centre on, passed as a route argument (`?station=`).
  final String? stationId;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();
  Timer? _tick;
  _Region _region = _Region.tunis;
  String? _focused;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    // An interstitial (test ad) every third time the map opens.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(interstitialAdsProvider).maybeShow(),
    );
  }

  @override
  void didUpdateWidget(MapScreen old) {
    super.didUpdateWidget(old);
    if (widget.stationId != old.stationId) _focusStation();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _map.dispose();
    super.dispose();
  }

  void _focusStation() {
    final id = widget.stationId;
    final timetable = ref.read(timetableProvider).value?.timetable;
    if (id == null || id == _focused || timetable == null) return;
    final station = timetable.station(id);
    if (station == null) return;
    _focused = id;
    setState(
      () => _region = station.region == 'sahel' ? _Region.sahel : _Region.tunis,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _map.move(LatLng(station.lat, station.lon), 15),
    );
  }

  static LatLng _centre(_Region r) => r == _Region.sahel
      ? const LatLng(35.66, 10.82)
      : const LatLng(36.77, 10.20);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timetable = ref.watch(timetableProvider).value?.timetable;
    final tracks = ref.watch(tracksProvider).value;
    final location = ref.watch(locationProvider).value;
    if (timetable != null && widget.stationId != _focused) _focusStation();

    return TabScaffold(
      title: l10n.navMap,
      actions: [
        if (location?.lat != null)
          IconButton(
            tooltip: l10n.mapLocateMe,
            icon: const Icon(Icons.my_location),
            onPressed: () =>
                _map.move(LatLng(location!.lat!, location.lon!), 15),
          ),
      ],
      body: timetable == null || tracks == null
          ? const LoadingView()
          : _buildMap(context, timetable, tracks, location),
    );
  }

  Widget _buildMap(
    BuildContext context,
    Timetable timetable,
    Tracks tracks,
    LocationResult? location,
  ) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final colors = Theme.of(context).colorScheme;
    final now = ref.read(clockProvider)();
    final (day, _) = ref.watch(todayServiceProvider);
    final reports = ref.watch(liveReportsProvider);
    final region = _region == _Region.sahel ? 'sahel' : 'tunis';
    final lines = [
      for (final l in timetable.lines)
        if (l.region == region) l,
    ];

    final trains = <Marker>[];
    for (final line in lines) {
      final color = Color(0xFF000000 | line.color);
      for (final (train, progress, delay) in timetable.running(
        line.id,
        now.minute,
        day,
        delayOf: (t) => reports[t.id]?.delay ?? 0,
        cancelled: (t) => reports[t.id]?.status == LiveStatus.cancelled,
      )) {
        final stations = timetable.directionStations(train);
        final from = stations[progress.from], to = stations[progress.to];
        final here = tracks.along(line.id, from, to, progress.fraction);
        if (here == null) continue;
        final ahead = tracks.along(
          line.id,
          from,
          to,
          math.min(progress.fraction + 0.05, 1),
        );
        final heading = ahead == null
            ? 0.0
            : math.atan2(ahead.$2 - here.$2, ahead.$1 - here.$1);
        trains.add(
          Marker(
            point: LatLng(here.$1, here.$2),
            width: 36,
            height: 36,
            child: _TrainMarker(
              color: color,
              heading: heading,
              late: delay > 0,
              label: l10n.trainNumber(train.number),
              onTap: () => context.pushNamed(
                Routes.train,
                pathParameters: {'trainId': train.id},
              ),
            ),
          ),
        );
      }
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: _centre(_region),
            initialZoom: 11.5,
            minZoom: 8,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'tn.prochaintrain.prochain_train',
            ),
            PolylineLayer(
              polylines: [
                for (final line in lines)
                  for (final segment in tracks.segments(line.id))
                    Polyline(
                      points: [for (final p in segment) LatLng(p.$1, p.$2)],
                      strokeWidth: 5,
                      color: Color(0xFF000000 | line.color),
                      borderStrokeWidth: 1.5,
                      borderColor: Colors.white,
                    ),
              ],
            ),
            MarkerLayer(
              markers: [
                for (final s in timetable.stations)
                  if (s.region == region)
                    Marker(
                      point: LatLng(s.lat, s.lon),
                      width: 16,
                      height: 16,
                      child: Tooltip(
                        message: s.localName(languageCode),
                        child: GestureDetector(
                          onTap: () => context.goNamed(
                            Routes.stationDetail,
                            pathParameters: {'stationId': s.id},
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: s.id == widget.stationId
                                    ? colors.error
                                    : Colors.black87,
                                width: s.id == widget.stationId ? 4 : 2.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ...trains,
                if (location?.lat != null)
                  Marker(
                    point: LatLng(location!.lat!, location.lon!),
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E88E5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(blurRadius: 6, color: Colors.black26),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SimpleAttributionWidget(
              source: const Text('OpenStreetMap contributors'),
              alignment: AlignmentDirectional.bottomEnd.resolve(
                Directionality.of(context),
              ),
            ),
          ],
        ),
        PositionedDirectional(
          top: 12,
          start: 12,
          end: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<_Region>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  backgroundColor: colors.surface,
                ),
                segments: [
                  ButtonSegment(
                    value: _Region.tunis,
                    label: Text(l10n.regionTunis),
                  ),
                  ButtonSegment(
                    value: _Region.sahel,
                    label: Text(l10n.regionSahel),
                  ),
                ],
                selected: {_region},
                onSelectionChanged: (s) {
                  setState(() => _region = s.single);
                  _map.move(_centre(s.single), 11.5);
                },
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.mapTrainsRunning(trains.length),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        l10n.estimatedPosition,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrainMarker extends StatelessWidget {
  const _TrainMarker({
    required this.color,
    required this.heading,
    required this.late,
    required this.label,
    required this.onTap,
  });

  final Color color;

  /// Radians, from north towards east.
  final double heading;
  final bool late;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // A small pointer showing which way the train goes.
            Transform.rotate(
              angle: heading,
              child: Align(
                alignment: Alignment.topCenter,
                child: Icon(Icons.arrow_drop_up, size: 18, color: color),
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: late ? const Color(0xFFFF9800) : Colors.white,
                  width: 2.5,
                ),
                boxShadow: const [
                  BoxShadow(blurRadius: 4, color: Colors.black38),
                ],
              ),
              child: const Icon(Icons.train, size: 16, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
