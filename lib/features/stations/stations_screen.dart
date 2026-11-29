import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../shell/tab_scaffold.dart';

class StationsScreen extends StatelessWidget {
  const StationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      title: AppLocalizations.of(context).navStations,
      body: const ComingSoon(icon: Icons.train),
    );
  }
}
