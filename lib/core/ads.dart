import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'config.dart';

/// Whether ads are shown. Off in tests.
final adsEnabledProvider = Provider<bool>(
  (ref) => AppConfig.adsEnabled && !kIsWeb,
);

/// A banner (Google's test ad unit), taking no space until an ad has loaded.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ad != null || !ref.read(adsEnabledProvider)) return;
    _ad = BannerAd(
      adUnitId: TestAdUnits.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: $error');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context).adLabel,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ],
    );
  }
}

/// An interstitial (Google's test ad unit), shown at most every third time
/// [maybeShow] is called, so it doesn't get in the way.
class InterstitialAds {
  InterstitialAds({required this.enabled}) {
    _load();
  }

  final bool enabled;
  InterstitialAd? _ad;
  int _calls = 0;

  void _load() {
    if (!enabled) return;
    InterstitialAd.load(
      adUnitId: TestAdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _ad = null;
        },
      ),
    );
  }

  void maybeShow() {
    _calls++;
    final ad = _ad;
    if (ad == null || _calls % 3 != 1) return;
    _ad = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _load();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _load();
      },
    );
    ad.show();
  }

  void dispose() => _ad?.dispose();
}

final interstitialAdsProvider = Provider<InterstitialAds>((ref) {
  final ads = InterstitialAds(enabled: ref.watch(adsEnabledProvider));
  ref.onDispose(ads.dispose);
  return ads;
});
