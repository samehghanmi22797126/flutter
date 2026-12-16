import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';

/// The layout of a tab's top screen: an app bar with the menu and theme
/// buttons, and the drawer.
class TabScaffold extends StatelessWidget {
  const TabScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.actions = const [],
    this.floatingActionButton,
  });

  final String title;
  final Widget body;

  /// A TabBar under the title.
  final PreferredSizeWidget? bottom;
  final List<Widget> actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [...actions, const ThemeToggleButton()],
        bottom: bottom,
      ),
      drawer: const AppDrawer(),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }
}

/// Switches between the light and dark themes. The choice is saved.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shown = Theme.of(context).brightness;
    final isDark = shown == Brightness.dark;
    return IconButton(
      tooltip: isDark ? l10n.switchToLightTheme : l10n.switchToDarkTheme,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 0.75, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(isDark),
        ),
      ),
      onPressed: () => ref.read(themeModeProvider.notifier).toggle(shown),
    );
  }
}

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final user = ref.watch(authStateProvider).value;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : l10n.profileNoName;

    void open(String route) {
      Navigator.of(context).pop(); // close the drawer first
      context.pushNamed(route);
    }

    Widget item(IconData icon, String label, String route) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () => open(route),
    );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.primaryContainer),
            child: InkWell(
              onTap: () => open(Routes.profile),
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: colors.primary,
                      foregroundImage: user?.photoUrl == null
                          ? null
                          : NetworkImage(user!.photoUrl!),
                      child: Text(
                        name.characters.first.toUpperCase(),
                        style: TextStyle(color: colors.onPrimary, fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          if (user?.email case final email?)
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          item(Icons.person_outline, l10n.menuProfile, Routes.profile),
          item(Icons.sensors, l10n.menuLive, Routes.live),
          item(Icons.event_outlined, l10n.menuHolidays, Routes.holidays),
          item(Icons.report_outlined, l10n.menuReport, Routes.report),
          item(Icons.history, l10n.myReports, Routes.reports),
          const Divider(),
          item(Icons.settings_outlined, l10n.menuSettings, Routes.settings),
          item(Icons.info_outline, l10n.menuAbout, Routes.about),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.actionSignOut),
            onTap: () {
              Navigator.of(context).pop();
              ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}
