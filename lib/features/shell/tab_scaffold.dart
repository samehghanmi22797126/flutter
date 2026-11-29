import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';

/// The layout of a tab's top screen: an app bar with the menu and theme
/// buttons, and the drawer.
class TabScaffold extends StatelessWidget {
  const TabScaffold({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [ThemeToggleButton()]),
      drawer: const AppDrawer(),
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

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    void open(String route) {
      Navigator.of(context).pop(); // close the drawer first
      context.pushNamed(route);
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.primaryContainer),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Row(
                children: [
                  Icon(Icons.train, size: 40, color: colors.onPrimaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.appTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: colors.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.menuSettings),
            onTap: () => open(Routes.settings),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.menuAbout),
            onTap: () => open(Routes.about),
          ),
        ],
      ),
    );
  }
}

/// Placeholder body for the screens that are not built yet.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colors.outline),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).comingSoon,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
