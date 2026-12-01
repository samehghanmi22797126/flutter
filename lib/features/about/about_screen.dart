import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/repositories.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loaded = ref.watch(timetableProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuAbout)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: AppLogo(size: 72)),
          const SizedBox(height: 16),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.aboutDescription, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.aboutTimetableSource),
            subtitle: loaded == null
                ? null
                : Text(
                    '${l10n.aboutTimetableVersion(loaded.timetable.version, switch (loaded.source) {
                      TimetableSource.bundled => l10n.sourceBundled,
                      TimetableSource.cache => l10n.sourceCache,
                      TimetableSource.firestore => l10n.sourceFirestore,
                    })}\n${l10n.aboutValidity(loaded.timetable.validFrom, loaded.timetable.validTo)}',
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.sensors),
            title: Text(l10n.aboutLiveSource),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.aboutHolidaySource),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: Text(l10n.aboutMapSource),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.aboutDisclaimer,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
