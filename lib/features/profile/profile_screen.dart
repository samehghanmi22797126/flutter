import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(authStateProvider).value;
    final profile = ref.watch(profileProvider).value;
    final follows = ref.watch(followsProvider).value ?? const [];
    final profileName = profile?.name.trim() ?? '';
    final name = profileName.isNotEmpty
        ? profileName
        : (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : l10n.profileNoName;
    final photoUrl = user?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Hero(
              tag: 'profile-avatar',
              child: CircleAvatar(
                radius: 44,
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundImage: photoUrl == null
                    ? null
                    : NetworkImage(photoUrl),
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (user?.email case final email?)
            Text(
              email,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(
                    l10n.profileFavoritesCount(
                      profile?.favoriteStations.length ?? 0,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(l10n.profileFollowsCount(follows.length)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () => context.pushNamed(Routes.editProfile),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.profileEdit),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            // The router goes back to the login screen once signed out.
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: Text(l10n.actionSignOut),
          ),
        ],
      ),
    );
  }
}
