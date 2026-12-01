/// Build-time settings, passed with `--dart-define`.
abstract final class AppConfig {
  /// The notification backend (the Cloudflare Worker in `backend/`).
  /// `flutter run --dart-define=NOTIFY_URL=https://…workers.dev`.
  static const notifyUrl = String.fromEnvironment('NOTIFY_URL');

  /// Use the local Firebase emulators (Auth and Firestore) instead of the
  /// real project. `flutter run --dart-define=USE_FIREBASE_EMULATORS=true`.
  static const useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');

  /// The Android emulator reaches the Mac at this address.
  static const emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  /// Shows Google's test ads. Only test IDs are used.
  static const adsEnabled = bool.fromEnvironment('ADS', defaultValue: true);
}

/// Google's sample ad unit IDs, which always serve test ads. Never real ones.
/// https://developers.google.com/admob/android/test-ads
abstract final class TestAdUnits {
  static const banner = 'ca-app-pub-3940256099942544/9214589741';
  static const interstitial = 'ca-app-pub-3940256099942544/1033173712';
}
