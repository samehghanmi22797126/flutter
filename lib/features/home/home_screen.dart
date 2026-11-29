import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../shell/tab_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      title: AppLocalizations.of(context).navHome,
      body: const ComingSoon(icon: Icons.schedule),
    );
  }
}
