import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';
import 'validators.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  /// The email already typed on the login screen, passed as a route argument.
  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final email = _email.text.trim();
    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordReset(
            email: email,
            languageCode: Localizations.localeOf(context).languageCode,
          );
      if (mounted) setState(() => _sentTo = email);
    } catch (error) {
      if (mounted) showAuthError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sentTo = _sentTo;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authForgotTitle)),
      body: AuthLayout(
        children: [
          Icon(
            sentTo == null ? Icons.lock_reset : Icons.mark_email_read_outlined,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 24),
          // Firebase doesn't say whether the address has an account, so the
          // confirmation can't either.
          Text(
            sentTo == null ? l10n.authForgotHelp : l10n.authResetSent(sentTo),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          if (sentTo == null) ...[
            Form(
              key: _formKey,
              child: EmailField(
                controller: _email,
                validator: Validators(l10n).email,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(height: 24),
            BusyButton(
              label: l10n.actionSendResetLink,
              busy: _busy,
              onPressed: _send,
            ),
          ] else
            FilledButton.tonal(
              onPressed: () => context.pop(),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(l10n.actionBackToSignIn),
            ),
        ],
      ),
    );
  }
}
