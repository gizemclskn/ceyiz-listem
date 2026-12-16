import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/services/ads/ad_unit_ids.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _checkingConsent = false;

  @override
  void initState() {
    super.initState();
    // İzin akışı bitip SDK başlatılana kadar reklam istenmez.
    AdService.adsReady.addListener(_onAdsReadyChanged);
    if (AdService.adsReady.value) _loadAd();
  }

  void _onAdsReadyChanged() {
    if (AdService.adsReady.value) {
      if (_bannerAd == null) _loadAd();
    } else {
      // İzin geri çekildi: mevcut banner kaldırılır.
      _clearAd();
    }
  }

  Future<void> _loadAd() async {
    if (_bannerAd != null || _checkingConsent) return;

    // Savunma amaçlı rıza kontrolü: UMP izin vermiyorsa banner istenmez.
    _checkingConsent = true;
    final bool allowed;
    try {
      allowed = await AdService.canLoadAds();
    } finally {
      _checkingConsent = false;
    }
    if (!allowed || !mounted || _bannerAd != null) return;

    final ad = BannerAd(
      adUnitId: AdUnitIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (loaded) {
          if (!mounted || !identical(_bannerAd, loaded)) {
            loaded.dispose();
            return;
          }
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (failed, error) {
          failed.dispose();
          if (identical(_bannerAd, failed)) _bannerAd = null;
        },
      ),
    );
    _bannerAd = ad;
    ad.load();
  }

  /// Banner'ı önce ağaçtan çıkarır, sonra (bir kare sonra) serbest bırakır;
  /// böylece ekranda hâlâ çizilen bir AdWidget'ın reklamı dispose edilmez.
  void _clearAd() {
    final ad = _bannerAd;
    _bannerAd = null;
    if (mounted && _isLoaded) {
      setState(() => _isLoaded = false);
    } else {
      _isLoaded = false;
    }
    if (ad != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ad.dispose());
    }
  }

  @override
  void dispose() {
    AdService.adsReady.removeListener(_onAdsReadyChanged);
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_isLoaded || ad == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
