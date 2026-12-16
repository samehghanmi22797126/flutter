import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/user_data.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_router.dart';
import '../auth/auth_widgets.dart';

/// A form to report a delay, a cancelled train or a problem; saved in the
/// `reports` Firestore collection.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _train = TextEditingController();
  final _message = TextEditingController();
  ReportKind? _kind;
  bool _busy = false;

  static const maxMessage = 1000;

  @override
  void dispose() {
    _train.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(userDataProvider)
          .addReport(
            uid,
            kind: _kind!,
            message: _message.text.trim(),
            train: _train.text.trim(),
          )
          .timeout(const Duration(seconds: 20));
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSent)));
      if (mounted) context.goNamed(Routes.reports);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuReport),
        actions: [
          IconButton(
            tooltip: l10n.myReports,
            icon: const Icon(Icons.history),
            onPressed: () => context.pushNamed(Routes.reports),
          ),
        ],
      ),
      body: AuthLayout(
        children: [
          Text(l10n.reportIntro, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<ReportKind>(
                  initialValue: _kind,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.reportKind,
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final (kind, label) in [
                      (ReportKind.delay, l10n.reportKindDelay),
                      (ReportKind.cancellation, l10n.reportKindCancellation),
                      (ReportKind.station, l10n.reportKindStation),
                      (ReportKind.app, l10n.reportKindApp),
                      (ReportKind.other, l10n.reportKindOther),
                    ])
                      DropdownMenuItem(value: kind, child: Text(label)),
                  ],
                  validator: (v) => v == null ? l10n.errKindRequired : null,
                  onChanged: (v) => setState(() => _kind = v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _train,
                  keyboardType: TextInputType.number,
                  inputFormatters: [LengthLimitingTextInputFormatter(5)],
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (text.isEmpty) return null;
                    return RegExp(r'^\d{1,5}$').hasMatch(text)
                        ? null
                        : l10n.errTrainNumber;
                  },
                  decoration: InputDecoration(
                    labelText: l10n.reportTrain,
                    prefixIcon: const Icon(Icons.train_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _message,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: maxMessage,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (text.length < 10) return l10n.errMessageShort;
                    if (text.length > maxMessage) return l10n.errMessageLong;
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: l10n.reportMessage,
                    hintText: l10n.reportMessageHint,
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BusyButton(label: l10n.reportSend, busy: _busy, onPressed: _send),
        ],
      ),
    );
  }
}
