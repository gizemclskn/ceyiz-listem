import 'package:flutter/foundation.dart';

/// Reklam birimi ID'lerini tek yerden yönetir.
///
/// Kurallar:
/// * **Release** build'de platforma uygun GERÇEK ID kullanılır.
/// * Debug/profile build'de HER ZAMAN Google'ın test ID'leri kullanılır.
///   Böylece geliştirme sırasında kendi reklamına gerçek ID ile istek
///   atılmaz (AdMob'da geçersiz trafik sayılır ve hesap kapanabilir).
/// * Android ve iOS birimleri AdMob'da AYRI uygulamalara aittir; bir
///   platformun birimi diğerinde kullanılamaz.
class AdUnitIds {
  const AdUnitIds._();

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  // ---------------------------------------------------------------------
  // Android — production (AdMob: Android uygulaması)
  // ---------------------------------------------------------------------
  static const String _androidBanner = 'ca-app-pub-8867314922877228/6415802869';
  static const String _androidRewarded =
      'ca-app-pub-8867314922877228/6643791746';
  static const String _androidInterstitial =
      'ca-app-pub-8867314922877228/6476270780';

  // ---------------------------------------------------------------------
  // iOS — production (AdMob: iOS uygulaması)
  //
  // TODO(yayın öncesi): AdMob'da iOS uygulamasını oluşturup buradaki
  // değerleri GERÇEK iOS birim ID'leriyle değiştir. Şimdilik Google'ın
  // test ID'leri durur: iOS'ta çökme/ret olmaz ama gelir de gelmez.
  // Aynı şekilde ios/Runner/Info.plist içindeki GADApplicationIdentifier
  // değerini de iOS App ID ile değiştir.
  // ---------------------------------------------------------------------
  static const String _iosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const String _iosRewarded = 'ca-app-pub-3940256099942544/1712485313';
  static const String _iosInterstitial =
      'ca-app-pub-3940256099942544/4411468910';

  // ---------------------------------------------------------------------
  // Google'ın resmi test reklam birimleri (debug/profile)
  // ---------------------------------------------------------------------
  static const String _testAndroidBanner =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testAndroidRewarded =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testAndroidInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testIosRewarded =
      'ca-app-pub-3940256099942544/1712485313';
  static const String _testIosInterstitial =
      'ca-app-pub-3940256099942544/4411468910';

  static String _resolve({
    required String androidProd,
    required String iosProd,
    required String androidTest,
    required String iosTest,
  }) {
    if (!kReleaseMode) return _isIos ? iosTest : androidTest;
    return _isIos ? iosProd : androidProd;
  }

  /// Ana iskelette gösterilen banner ("categories_screen_banner").
  static String get banner => _resolve(
    androidProd: _androidBanner,
    iosProd: _iosBanner,
    androidTest: _testAndroidBanner,
    iosTest: _testIosBanner,
  );

  /// Ürün ekleme / koleksiyon oluşturma akışındaki ödüllü reklam.
  static String get rewarded => _resolve(
    androidProd: _androidRewarded,
    iosProd: _iosRewarded,
    androidTest: _testAndroidRewarded,
    iosTest: _testIosRewarded,
  );

  /// Kategori girişi ve 40 dakikalık kullanım kuralı için geçiş reklamı.
  static String get interstitial => _resolve(
    androidProd: _androidInterstitial,
    iosProd: _iosInterstitial,
    androidTest: _testAndroidInterstitial,
    iosTest: _testIosInterstitial,
  );
}
