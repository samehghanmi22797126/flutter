import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import 'auth_widgets.dart';
import 'validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

enum _Busy { none, email, google }

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  _Busy _busy = _Busy.none;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // On success the router leaves this screen by itself: it follows the
  // sign-in state.
  Future<void> _run(_Busy kind, Future<void> Function() action) async {
    if (_busy != _Busy.none) return;
    setState(() => _busy = kind);
    try {
      await action();
    } catch (error) {
      if (mounted) showAuthError(context, error);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    _run(
      _Busy.email,
      () => ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: _email.text.trim(), password: _password.text),
    );
  }

  void _signInWithGoogle() {
    _run(
      _Busy.google,
      () => ref.read(authRepositoryProvider).signInWithGoogle(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators(l10n);
    final theme = Theme.of(context);

    return Scaffold(
      body: AuthLayout(
        children: [
          const Center(child: AppLogo()),
          const SizedBox(height: 24),
          Text(
            l10n.authWelcome,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.authWelcomeSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EmailField(controller: _email, validator: validators.email),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: _password,
                    label: l10n.fieldPassword,
                    validator: validators.existingPassword,
                    onFieldSubmitted: (_) => _signIn(),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              // The email typed so far is passed on, so it needn't be typed again.
              onPressed: () => context.pushNamed(
                Routes.forgotPassword,
                queryParameters: {
                  if (_email.text.trim().isNotEmpty)
                    'email': _email.text.trim(),
                },
              ),
              child: Text(l10n.actionForgotPassword),
            ),
          ),
          const SizedBox(height: 8),
          BusyButton(
            label: l10n.actionSignIn,
            busy: _busy == _Busy.email,
            onPressed: _busy == _Busy.none ? _signIn : null,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.orSeparator),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _busy == _Busy.none ? _signInWithGoogle : null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: _busy == _Busy.google
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const _GoogleMark(),
            label: Text(l10n.actionGoogle),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.noAccountYet),
              TextButton(
                onPressed: _busy == _Busy.none
                    ? () => context.pushNamed(Routes.register)
                    : null,
                child: Text(l10n.actionRegister),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A plain "G" in Google's blue, standing in for the logo.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4285F4),
      ),
    );
  }
}
