import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../common/common_widgets.dart';

/// The public holidays from today on, which get the Sunday timetable.
class HolidaysScreen extends ConsumerStatefulWidget {
  const HolidaysScreen({super.key});

  @override
  ConsumerState<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends ConsumerState<HolidaysScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _refreshing = true);
    try {
      await ref.read(holidaysProvider.notifier).refresh();
      messenger.showSnackBar(SnackBar(content: Text(l10n.holidaysRefreshed)));
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.holidaysRefreshFailed)),
      );
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final state = ref.watch(holidaysProvider);
    final today = ref.read(clockProvider)().date;
    final upcoming = [
      for (final h in state.holidays)
        if (!h.date.isBefore(today)) h,
    ];
    final dateFormat = DateFormat.yMMMMEEEEd(languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuHolidays),
        actions: [
          _refreshing
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              : IconButton(
                  tooltip: l10n.actionRetry,
                  icon: const Icon(Icons.refresh),
                  onPressed: _refresh,
                ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(),
        child: ListView.builder(
          itemCount: upcoming.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.holidaysExplain),
                    if (state.updatedAt == null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.holidaysFixedOnly,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              );
            }
            if (index == upcoming.length + 1) {
              final updated = state.updatedAt;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  updated == null
                      ? ''
                      : l10n.holidaysUpdated(
                          DateFormat.yMd(languageCode)
                              .add_Hm()
                              .format(updated.toLocal()),
                        ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              );
            }
            final h = upcoming[index - 1];
            final isToday = h.date == today;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isToday
                    ? theme.colorScheme.primary
                    : theme.colorScheme.secondaryContainer,
                foregroundColor: isToday
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSecondaryContainer,
                child: Text('${h.date.day}'),
              ),
              title: Text(holidayName(h.name, languageCode)),
              subtitle: Text(dateFormat.format(h.date)),
              trailing: isToday
                  ? Chip(label: Text(l10n.holidaysToday))
                  : h.tentative
                  ? Chip(
                      avatar: const Icon(Icons.help_outline, size: 16),
                      label: Text(l10n.holidaysTentative),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
