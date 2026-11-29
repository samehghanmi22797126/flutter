import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuAbout)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.train, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.aboutDescription, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.aboutTimetableSource),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: Text(l10n.aboutMapSource),
          ),
        ],
      ),
    );
  }
}
