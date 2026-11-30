import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

/// Shown while Firebase works out whether someone is signed in. The router
/// leaves it as soon as it knows.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 112),
            const SizedBox(height: 24),
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 32),
            Semantics(
              label: l10n.loading,
              child: const CircularProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }
}
