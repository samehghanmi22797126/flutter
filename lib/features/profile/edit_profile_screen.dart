import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import '../auth/validators.dart';

/// A form to change the name shown in the app.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text:
        ref.read(profileProvider).value?.name ??
        ref.read(authStateProvider).value?.displayName ??
        '',
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      await (
        ref.read(authRepositoryProvider).updateDisplayName(name),
        ref.read(userDataProvider).updateName(uid, name),
      ).wait.timeout(const Duration(seconds: 20));
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      if (mounted) context.pop();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEdit)),
      body: AuthLayout(
        children: [
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: Validators(l10n).name,
              onFieldSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l10n.fieldName,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
          ),
          const SizedBox(height: 24),
          BusyButton(label: l10n.actionSave, busy: _busy, onPressed: _save),
        ],
      ),
    );
  }
}
