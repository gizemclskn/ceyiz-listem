/// Hive box isimlerinin tek kaynaktan tanımlandığı sabitler sınıfı.
///
/// DATA_STRATEGY.md'deki Single Source of Truth ilkesi gereği,
/// box isimleri kod içinde farklı yerlerde tekrar yazılmaz;
/// yalnızca bu sınıf üzerinden referans alınır.
class HiveBoxConstants {
  const HiveBoxConstants._();

  /// Kategoriler için kullanılan Hive box adı.
  static const String categoriesBox = 'categories';

  /// Ürünler için kullanılan Hive box adı.
  static const String productsBox = 'products';

  /// Bütçe/harcama kayıtları için kullanılan Hive box adı.
  static const String budgetBox = 'budget';

  /// Uygulama ayarları / kalıcı bayraklar için kullanılan Hive box adı.
  static const String appSettingsBox = 'app_settings';
}
