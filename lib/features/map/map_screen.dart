import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../shell/tab_scaffold.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      title: AppLocalizations.of(context).navMap,
      body: const ComingSoon(icon: Icons.map),
    );
  }
}
