import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config.dart';
import 'core/notifications.dart';
import 'core/preferences.dart';
import 'core/providers.dart';
import 'data/local_cache.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  final (_, preferences, cache) = await (
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    openPreferences(),
    Hive.initFlutter().then((_) => HiveCache.open()),
  ).wait;

  if (AppConfig.useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(AppConfig.emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(
      AppConfig.emulatorHost,
      8080,
    );
  }
  if (AppConfig.adsEnabled && !kIsWeb) {
    // Not awaited: ads appear once it's ready.
    MobileAds.instance.initialize();
  }

  runApp(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        localCacheProvider.overrideWithValue(cache),
      ],
      child: const App(),
    ),
  );
}
