import 'package:hive_flutter/hive_flutter.dart';

/// Hive'ın uygulama başlangıcında tek bir yerden başlatılmasından
/// sorumlu yardımcı sınıf.
///
/// Bu sınıf yalnızca Hive'ın initialize edilmesinden sorumludur.
/// Box açma işlemleri ilgili feature'ların repository katmanında
/// yapılır; adapter register işlemleri henüz bir model/adapter
/// bulunmadığı için burada yer almaz.
class HiveInitializer {
  const HiveInitializer._();

  /// Hive'ı Flutter için başlatır.
  ///
  /// Uygulama başlangıcında (bootstrap aşamasında) bir kez çağrılmalıdır.
  static Future<void> init() async {
    await Hive.initFlutter();

    // Adapter register işlemleri:
    // Henüz bir Hive modeli/adapter'ı bulunmadığı için burada
    // herhangi bir Hive.registerAdapter() çağrısı yapılmamaktadır.
    // İlgili model ve adapter oluşturulduğunda buraya eklenecektir.
  }
}