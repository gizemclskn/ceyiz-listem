// test/features/products/product_performance_test.dart
//
// ceyiz_listem projesindeki gerçek ProductRepository, ProductModel ve
// ProductStateNotifier ile 50+ ürünlü bir kategori senaryosunda performans
// ölçümü yapar.
//
// Gerekli paket (pubspec.yaml -> dev_dependencies):
//   hive_test: ^1.0.1
//
// Çalıştırma:
//   flutter test test/features/products/product_performance_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

void main() {
  group('Ürün performansı - kategori altında 50+ ürün', () {
    late ProductRepository repository;
    const categoryId = 'perf-test-category';

    setUp(() async {
      await setUpTestHive();
      // product_model.g.dart içindeki generated adapter.
      // hive_test her testte depolamayı sıfırlıyor ama adapter registry'si
      // isolate boyunca kalıyor; bu yüzden tekrar kaydetmeden önce kontrol
      // etmek gerekiyor, yoksa 2. testten itibaren HiveError alınır.
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(ProductModelAdapter());
      }
      await Hive.openBox<ProductModel>(HiveBoxConstants.productsBox);
      repository = const ProductRepository();
    });

    tearDown(() async {
      if (Hive.isBoxOpen(HiveBoxConstants.productsBox)) {
        await Hive.box<ProductModel>(HiveBoxConstants.productsBox).clear();
      }
      await tearDownTestHive();
    });

    ProductModel buildProduct({
      required int index,
      String catId = categoryId,
      int sortOrder = 0,
    }) {
      return ProductModel(
        id: 'product-$index',
        name: 'Ürün $index',
        categoryId: catId,
        iconCodePoint: 0xe000,
        price: 10000 + index * 100, // kuruş cinsinden
        note: null,
        isPurchased: false,
        sortOrder: sortOrder,
        createdAt: DateTime(2026, 1, 1),
      );
    }

    test('getByCategoryId: 500 karışık üründen 50 tanesini filtreleyip '
        'sıralama hızlı olmalı', () async {
      for (var i = 0; i < 50; i++) {
        await repository.add(buildProduct(index: i, sortOrder: 49 - i));
      }
      for (var i = 0; i < 450; i++) {
        await repository.add(
          buildProduct(index: 1000 + i, catId: 'other-category'),
        );
      }

      final stopwatch = Stopwatch()..start();
      final result = repository.getByCategoryId(categoryId);
      stopwatch.stop();

      expect(result.length, 50);
      // sortOrder tersten verildi (49..0), artan sırada gelmeli.
      expect(result.first.sortOrder, 0);
      expect(result.last.sortOrder, 49);
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(50),
        reason:
            'getByCategoryId beklenenden yavaş: '
            '${stopwatch.elapsedMilliseconds}ms',
      );
    });

    test('ProductStateNotifier.add(): 50 ürün tek tek eklenirken her seferinde '
        'tüm box yeniden okunuyor (load() -> getAll()) — bu O(n^2) davranış '
        'kaç ürüne kadar sorun olmuyor, ölç', () async {
      final notifier = ProductStateNotifier(repository);
      // Notifier constructor'da otomatik load() çağırıyor, state boş
      // box'tan geldiği için burada boş olmalı.
      expect(notifier.state, isEmpty);

      final stopwatch = Stopwatch()..start();
      for (var i = 0; i < 50; i++) {
        await notifier.add(buildProduct(index: i, sortOrder: i));
      }
      stopwatch.stop();

      expect(notifier.state.length, 50);
      // 50 ekleme + her ekleme sonrası tüm box'ın yeniden okunması
      // (1+2+...+50 = 1275 kayıt okuma toplamda) 300ms altında kalmalı.
      // Bu eşiği aşarsan, add() sırasında load() çağırmak yerine
      // state'e doğrudan ekleme (state = [...state, product]) yapmayı
      // düşün — özellikle ürün sayısı yüzlere çıkarsa fark hızla açılır.
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(300),
        reason:
            '50 ürünlük ekleme döngüsü beklenenden yavaş: '
            '${stopwatch.elapsedMilliseconds}ms. '
            'add() içindeki load() her seferinde tüm box\'ı okuyor.',
      );
    });

    test('deleteByCategoryId: 50 ürünlük bir kategoriyi toplu silme '
        '(sequential await) süresi', () async {
      for (var i = 0; i < 50; i++) {
        await repository.add(buildProduct(index: i));
      }
      expect(repository.getByCategoryId(categoryId).length, 50);

      final stopwatch = Stopwatch()..start();
      await repository.deleteByCategoryId(categoryId);
      stopwatch.stop();

      expect(repository.getByCategoryId(categoryId), isEmpty);
      // deleteByCategoryId, 50 kaydı TEK TEK awaited box.delete() ile
      // siliyor. Hive.box.deleteAll(keys) ile toplu silmek genelde daha
      // hızlıdır — bu test mevcut yaklaşımın maliyetini görünür kılar.
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(300),
        reason:
            'Sıralı (sequential) silme beklenenden yavaş: '
            '${stopwatch.elapsedMilliseconds}ms. '
            'box.deleteAll(idsToDelete) kullanmayı değerlendir.',
      );
    });

    test('reorder(): 50 ürünlük kategoride bir ürünü en sona taşımak '
        '(worst-case: tüm sortOrder değerleri değişir)', () async {
      final notifier = ProductStateNotifier(repository);
      for (var i = 0; i < 50; i++) {
        await notifier.add(buildProduct(index: i, sortOrder: i));
      }
      expect(notifier.state.length, 50);

      final stopwatch = Stopwatch()..start();
      // İlk ürünü en sona taşı: worst-case, 50 ürünün de sortOrder'ı
      // değişir ve her biri için ayrı ayrı await repository.update()
      // çağrılır.
      await notifier.reorder(categoryId, 0, 49);
      stopwatch.stop();

      final reordered = notifier.productsForCategory(categoryId);
      expect(reordered.length, 50);
      expect(reordered.last.id, 'product-0');
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(400),
        reason:
            'Worst-case reorder beklenenden yavaş: '
            '${stopwatch.elapsedMilliseconds}ms. '
            '50 ürünün tamamı için sıralı update() çağrısı yapılıyor.',
      );
    });
  });
}
