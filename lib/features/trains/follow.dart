import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth.dart';
import '../../core/notifications.dart';
import '../../core/providers.dart';
import '../../data/timetable.dart';
import '../../data/tunis_time.dart';
import '../../data/user_data.dart';

/// How long before a departure the reminder is sent.
const reminderLead = Duration(minutes: 10);

enum FollowOutcome {
  /// Saved, and the backend sent the confirmation notification.
  confirmed,

  /// Saved, but the confirmation couldn't be sent.
  savedWithoutPush,
}

/// Follows [train] from [station] today: saves it in Firestore (the backend
/// sends a reminder [reminderLead] before the departure), then asks the
/// backend for the confirmation notification.
Future<FollowOutcome> followTrain(
  WidgetRef ref, {
  required Timetable timetable,
  required Train train,
  required Station station,
  required String stationName,
  required int departureMinute,
  required String languageCode,
}) async {
  final uid = ref.read(currentUidProvider);
  if (uid == null) throw StateError('not signed in');
  final now = ref.read(clockProvider)();
  final departure = TunisTime.instantAt(now.date, departureMinute);
  var notifyAt = departure.subtract(reminderLead);
  final instantNow = now.wall.subtract(const Duration(hours: 1));
  if (notifyAt.isBefore(instantNow)) notifyAt = instantNow;

  final followId = await ref
      .read(userDataProvider)
      .addFollow(
        uid,
        Follow(
          id: '',
          line: train.line,
          trainId: train.id,
          number: train.number,
          station: stationName,
          stationId: station.id,
          stationLabel: station.localName(languageCode),
          departure: departure,
          notifyAt: notifyAt,
          notified: false,
        ),
      );

  try {
    final idToken = await ref.read(authRepositoryProvider).idToken();
    if (idToken == null) return FollowOutcome.savedWithoutPush;
    await ref
        .read(notificationServiceProvider)
        .confirmFollow(
          idToken: idToken,
          followId: followId,
          languageCode: languageCode,
        );
    return FollowOutcome.confirmed;
  } on NotifyException {
    return FollowOutcome.savedWithoutPush;
  }
}
