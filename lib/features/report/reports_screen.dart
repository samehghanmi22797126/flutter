import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/user_data.dart';
import '../../l10n/app_localizations.dart';
import '../common/common_widgets.dart';

/// The signed-in user's submitted problem reports.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMd(languageCode).add_Hm();
    final reports = ref.watch(reportsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myReports)),
      body: switch (reports) {
        AsyncError() => MessageView.error(
          context: context,
          message: l10n.reportsLoadFailed,
          onRetry: () => ref.invalidate(reportsProvider),
        ),
        AsyncData(value: final list) when list.isEmpty => MessageView(
          lottie: true,
          message: l10n.reportsEmpty,
        ),
        AsyncData(value: final list) => ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final report = list[index];
            final kind = switch (report.kind) {
              ReportKind.delay => l10n.reportKindDelay,
              ReportKind.cancellation => l10n.reportKindCancellation,
              ReportKind.station => l10n.reportKindStation,
              ReportKind.app => l10n.reportKindApp,
              ReportKind.other => l10n.reportKindOther,
            };

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.report_outlined),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            kind,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dateFormat.format(report.createdAt.toLocal()),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (report.train case final train?) ...[
                      const SizedBox(height: 6),
                      Text('${l10n.reportTrain}: $train'),
                    ],
                    const SizedBox(height: 10),
                    Text(report.message),
                  ],
                ),
              ),
            );
          },
        ),
        _ => const LoadingView(),
      },
    );
  }
}
