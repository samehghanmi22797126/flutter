import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../shell/tab_scaffold.dart';
import 'station_list.dart';

class StationsScreen extends StatelessWidget {
  const StationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      title: AppLocalizations.of(context).navStations,
      // Nested: the detail opens inside this tab, which keeps its stack.
      body: StationList(
        onTap: (station) => context.goNamed(
          Routes.stationDetail,
          pathParameters: {'stationId': station.id},
        ),
      ),
    );
  }
}

/// Opened from the home screen to choose its station. Returns the chosen
/// station's id to the screen that opened it.
class StationPickerScreen extends StatelessWidget {
  const StationPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).homePickStation)),
      body: StationList(onTap: (station) => context.pop(station.id)),
    );
  }
}
