import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../firebase_options.dart';
import 'config.dart';
import 'providers.dart';

/// Runs in its own isolate when a message arrives while the app is in the
/// background or closed. Android shows notification messages by itself; this
/// only has to start Firebase.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Why the backend couldn't send a notification.
class NotifyException implements Exception {
  const NotifyException(this.reason);

  final String reason;

  @override
  String toString() => 'NotifyException($reason)';
}

/// Push notifications: receiving them (foreground, background, tap) and
/// asking the backend to send one.
abstract interface class NotificationService {
  /// Starts listening. [onOpen] gets the screen a tapped notification opens.
  Future<void> init({
    required void Function(String route) onOpen,
    required String channelName,
    required String channelDescription,
  });

  /// This device's FCM token, `null` when it can't be had.
  Future<String?> token();

  /// Asks the backend to confirm that the user follows a train: it sends the
  /// push and records it in the user's notifications.
  Future<void> confirmFollow({
    required String idToken,
    required String followId,
    required String languageCode,
  });
}

class FirebaseNotificationService implements NotificationService {
  FirebaseNotificationService(this._http);

  final http.Client _http;
  final _local = FlutterLocalNotificationsPlugin();
  static const _channelId = 'followed_trains';
  var _channel = const AndroidNotificationChannel(_channelId, 'Trains');

  @override
  Future<void> init({
    required void Function(String route) onOpen,
    required String channelName,
    required String channelDescription,
  }) async {
    _channel = AndroidNotificationChannel(
      _channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
    );
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      // A notification shown while the app was open, then tapped.
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) onOpen(route);
      },
    );
    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_channel);
    // Android 13+ asks the user.
    await FirebaseMessaging.instance.requestPermission();

    // In the foreground, Android doesn't show FCM notifications: show it.
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _local.show(
        id: message.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: message.data['route'] as String?,
      );
    });
    // Tapped while the app was in the background.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route'] as String?;
      if (route != null) onOpen(route);
    });
    // Tapped while the app was closed: it was started by the tap.
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    final route = initial?.data['route'] as String?;
    if (route != null) onOpen(route);
  }

  @override
  Future<String?> token() async {
    try {
      // The classic registration token, the `token` target of the FCM HTTP v1
      // API the backend uses. (register()/onRegistered gives an installation
      // ID for the newer direct-send API instead.)
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } on Object catch (error) {
      debugPrint('FCM token unavailable: $error');
      return null;
    }
  }

  @override
  Future<void> confirmFollow({
    required String idToken,
    required String followId,
    required String languageCode,
  }) async {
    if (AppConfig.notifyUrl.isEmpty) {
      throw const NotifyException('NOTIFY_URL not set');
    }
    final fcmToken = await token();
    if (fcmToken == null) throw const NotifyException('no-fcm-token');
    final http.Response response;
    try {
      response = await _http
          .post(
            Uri.parse('${AppConfig.notifyUrl}/follow'),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'followId': followId,
              'token': fcmToken,
              'lang': languageCode,
            }),
          )
          .timeout(const Duration(seconds: 20));
    } on Exception catch (error) {
      throw NotifyException('unreachable: $error');
    }
    if (response.statusCode != 200) {
      throw NotifyException('HTTP ${response.statusCode}: ${response.body}');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => FirebaseNotificationService(ref.watch(httpClientProvider)),
);
