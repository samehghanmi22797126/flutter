import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/timetable.dart';
import '../../data/user_data.dart';
import '../../l10n/app_localizations.dart';
import '../common/common_widgets.dart';
import '../shell/tab_scaffold.dart';

/// The trains the user follows, and the notifications they got.
class MyTrainsScreen extends ConsumerWidget {
  const MyTrainsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unread =
        ref.watch(notificationsProvider).value?.where((n) => !n.read).length ??
        0;
    return DefaultTabController(
      length: 2,
      child: TabScaffold(
        title: l10n.navMyTrains,
        bottom: TabBar(
          tabs: [
            Tab(
              icon: const Icon(Icons.notifications_active_outlined),
              text: l10n.myTrainsFollowed,
            ),
            Tab(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.inbox_outlined),
              ),
              text: l10n.myTrainsNotifications,
            ),
          ],
        ),
        body: const TabBarView(children: [_Follows(), _Notifications()]),
      ),
    );
  }
}

class _Follows extends ConsumerWidget {
  const _Follows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final follows = ref.watch(followsProvider);
    final timetable = ref.watch(timetableProvider).value?.timetable;
    final languageCode = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.MMMEd(languageCode);

    return switch (follows) {
      AsyncError() => MessageView.error(
        context: context,
        message: l10n.dataError,
        onRetry: () => ref.invalidate(followsProvider),
      ),
      AsyncData(value: final list) when list.isEmpty => MessageView(
        lottie: true,
        message: l10n.noFollows,
        details: l10n.noFollowsHint,
      ),
      AsyncData(value: final list) when timetable != null => ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final follow = list[index];
          final line = timetable.line(follow.line);
          final station = timetable.station(follow.stationId);
          final local = follow.departure.toUtc().add(const Duration(hours: 1));
          final time = clock(local.hour * 60 + local.minute);
          return Dismissible(
            key: ValueKey(follow.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsetsDirectional.only(end: 24),
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) => _remove(context, ref, follow),
            child: ListTile(
              leading: line == null
                  ? const Icon(Icons.train)
                  : LineBadge(line: line, short: true),
              title: Text(l10n.trainNumber(follow.number)),
              subtitle: Text(
                '${l10n.followReminder(station?.localName(languageCode) ?? follow.station, time)}\n'
                '${dateFormat.format(local)}'
                '${follow.notified ? ' · ${l10n.followReminderSent}' : ''}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remove(context, ref, follow),
              ),
              onTap: () => context.push(
                '/train/${follow.trainId}?station=${follow.stationId}',
              ),
            ),
          );
        },
      ),
      _ => const LoadingView(),
    };
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Follow follow,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    try {
      await ref.read(userDataProvider).removeFollow(uid, follow.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.followRemoved)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.dataError)));
    }
  }
}

class _Notifications extends ConsumerWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifications = ref.watch(notificationsProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final format = DateFormat.MMMd(languageCode).add_Hm();

    return switch (notifications) {
      AsyncError() => MessageView.error(
        context: context,
        message: l10n.dataError,
        onRetry: () => ref.invalidate(notificationsProvider),
      ),
      AsyncData(value: final list) when list.isEmpty => MessageView(
        icon: Icons.notifications_none,
        message: l10n.noNotifications,
      ),
      AsyncData(value: final list) => ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final n = list[index];
          return ListTile(
            leading: Icon(
              n.read ? Icons.notifications_none : Icons.notifications_active,
              color: n.read ? null : Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              n.title,
              style: TextStyle(fontWeight: n.read ? null : FontWeight.w700),
            ),
            subtitle: Text(
              '${n.body}\n${format.format(n.createdAt.toLocal())}',
            ),
            isThreeLine: true,
            onTap: () {
              final uid = ref.read(currentUidProvider);
              if (uid != null && !n.read) {
                ref.read(userDataProvider).markRead(uid, n.id);
              }
              if (n.route != null) context.push(n.route!);
            },
          );
        },
      ),
      _ => const LoadingView(),
    };
  }
}
