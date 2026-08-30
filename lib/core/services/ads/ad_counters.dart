import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';

/// Reklam tetikleme kurallarının dayandığı tüm sayaçları ve bayrakları
/// [HiveBoxConstants.appSettingsBox] üzerinde kalıcı olarak tutan servis.
///
/// Burada tutulan hiçbir değer ekran/route'a bağlı değildir — hepsi
/// global'dir (kategori bazlı ayrı sayaç yoktur), bu yüzden uygulama
/// kapatılıp açılsa bile kaldığı yerden devam eder.
class AdCounters {
  AdCounters._();

  static final AdCounters instance = AdCounters._();

  Box get _box => Hive.box(HiveBoxConstants.appSettingsBox);

  static const _kProductAddCount = 'ads_product_add_count';
  static const _kCategoryEntryCount = 'ads_category_entry_count';
  static const _kUsageSeconds = 'ads_usage_seconds';
  static const _kUsagePending = 'ads_usage_pending';
  static const _kLastInterstitialShownAtMs =
      'ads_last_interstitial_shown_at_ms';

  /// Ödüllü reklamın kaç üründe bir gösterileceği (6, 12, 18, 24, ...).
  static const int rewardedEveryNProducts = 6;

  /// Kaç kategori girişinde bir interstitial denemesi yapılacağı.
  static const int categoryEntryThreshold = 15;

  /// Kaç saniyelik kümülatif aktif kullanımda bir interstitial
  /// denemesi yapılacağı (40 dakika).
  static const int usageThresholdSeconds = 40 * 60;

  /// İki interstitial gösterimi arasında beklenmesi gereken minimum süre.
  static const Duration interstitialCooldown = Duration(minutes: 3);

  // ---------------- Ürün ekleme (ödüllü reklam) ----------------

  /// Şu ana kadar başarıyla eklenmiş ürün sayısı (global, kategoriden
  /// bağımsız).
  int get productAddCount =>
      (_box.get(_kProductAddCount, defaultValue: 0) as int);

  /// Henüz kaydedilmemiş bir sonraki ürün eklemenin ödüllü reklam
  /// tetikleyip tetiklemeyeceğini hesaplar. Sayacı DEĞİŞTİRMEZ; asıl
  /// artış, ürün gerçekten eklendikten sonra [recordProductAdded] ile
  /// yapılmalıdır.
  bool shouldShowRewardedForNextProduct() {
    final nextCount = productAddCount + 1;
    return nextCount % rewardedEveryNProducts == 0;
  }

  /// Bir ürün başarıyla eklendikten sonra çağrılmalıdır.
  void recordProductAdded() {
    _box.put(_kProductAddCount, productAddCount + 1);
  }

  // ---------------- Kategori girişi (interstitial) ----------------

  int get categoryEntryCount =>
      (_box.get(_kCategoryEntryCount, defaultValue: 0) as int);

  /// Eşiğe (15) ulaşılmış ama henüz interstitial gösterilmemiş mi?
  ///
  /// Gerçek zamanlı bir getter'dır — herhangi bir doğal ara noktadan
  /// (ekran çıkışı, sekme değişimi, vb.) çağrılabilir; tek bir ekranın
  /// state'ine bağlı değildir.
  bool get hasCategoryPending => categoryEntryCount >= categoryEntryThreshold;

  /// Kullanıcı bir kategoriye girdiğinde (ürün ekranı açıldığında)
  /// çağrılır. Sayacı kalıcı olarak 1 artırır.
  ///
  /// Asıl reklam gösterimi burada değil; [hasCategoryPending] uygun
  /// bir doğal ara noktada (ekran çıkışı, sekme değişimi vb.) kontrol
  /// edilerek yapılır. Eşiğe ulaşılmışsa ve reklam o an gösterilemezse
  /// (cooldown/hazır değil), sayaç sıfırlanmaz — bir sonraki uygun
  /// noktada tekrar denenir.
  void recordCategoryEntry() {
    _box.put(_kCategoryEntryCount, categoryEntryCount + 1);
  }

  /// Yalnızca interstitial gerçekten gösterildiğinde çağrılmalıdır.
  void resetCategoryEntryCount() {
    _box.put(_kCategoryEntryCount, 0);
  }

  // ---------------- Kümülatif kullanım süresi (interstitial) ----------------

  /// Uygulama ön planda aktifken periyodik olarak (örn. 30 sn'de bir)
  /// çağrılır. Eşiğe ulaşılırsa süre sayacı sıfırlanır ve "bekleyen
  /// reklam" bayrağı set edilir; asıl gösterim uygun bir doğal ara
  /// noktada yapılır.
  void addUsageSeconds(int seconds) {
    final current =
        (_box.get(_kUsageSeconds, defaultValue: 0) as int) + seconds;
    if (current >= usageThresholdSeconds) {
      _box.put(_kUsageSeconds, 0);
      _box.put(_kUsagePending, true);
    } else {
      _box.put(_kUsageSeconds, current);
    }
  }

  /// 40 dakikalık eşiğe ulaşılmış ama henüz reklam gösterilmemiş mi?
  bool get hasUsagePending =>
      (_box.get(_kUsagePending, defaultValue: false) as bool);

  /// Yalnızca interstitial gerçekten gösterildiğinde çağrılmalıdır.
  void clearUsagePending() {
    _box.put(_kUsagePending, false);
  }

  // ---------------- Paylaşılan interstitial cooldown'u ----------------

  DateTime? get lastInterstitialShownAt {
    final ms = _box.get(_kLastInterstitialShownAtMs) as int?;
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Son interstitial gösteriminden bu yana [interstitialCooldown]
  /// geçmediyse `true` döner (yeni gösterim beklemelidir).
  bool get isInterstitialCooldownActive {
    final last = lastInterstitialShownAt;
    if (last == null) return false;
    return DateTime.now().difference(last) < interstitialCooldown;
  }

  void markInterstitialShownNow() {
    _box.put(
      _kLastInterstitialShownAtMs,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}
