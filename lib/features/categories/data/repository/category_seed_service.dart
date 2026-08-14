import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/categories/constants/category_icon_options.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';

/// Uygulama ilk açıldığında varsayılan kategorileri ve ürünleri ekleyen servis.
class CategorySeedService {
  const CategorySeedService(this._categoryRepository, this._productRepository);

  final CategoryRepository _categoryRepository;
  final ProductRepository _productRepository;

  static const String _seededFlagKey = 'categoriesSeeded';

  Future<void> seedIfNeeded() async {
    final settingsBox = Hive.box(HiveBoxConstants.appSettingsBox);

    final alreadySeeded =
        settingsBox.get(_seededFlagKey, defaultValue: false) as bool;

    if (alreadySeeded) return;

    await _seed();
  }

  /// Flag'e bakmaksızın varsayılan kategori ve ürünleri yeniden ekler.
  ///
  /// "Verileri sıfırla" akışında kullanılır: kategoriler ve ürünler
  /// silindikten sonra bu metot çağrılarak uygulama ilk kurulumdaki
  /// varsayılan haline döndürülür. [seedIfNeeded]'ın aksine
  /// [_seededFlagKey] daha önce `true` olsa bile tohumlama yapılır.
  Future<void> reseed() async {
    await _seed();
  }

  Future<void> _seed() async {
    final settingsBox = Hive.box(HiveBoxConstants.appSettingsBox);
    final now = DateTime.now();

    IconData iconFor(String label) {
      final option = categoryIconOptions.where((e) => e.label == label);

      if (option.isEmpty) {
        debugPrint('İkon bulunamadı: $label');
        return Icons.category_outlined;
      }

      return option.first.icon;
    }

    final defaults = <(String name, int color)>[
      ('Oturma Odası', 0xFFE3A8B5),
      ('Yatak Odası', 0xFFC0A8CC),
      ('Mutfak', 0xFFA8BC9C),
      ('Banyo', 0xFFA3B7C4),
      ('Tekstil', 0xFF9AC0B9),
      ('Beyaz Eşyalar', 0xFFDCC08A),
      ('Küçük Ev Aletleri', 0xFFCBA890),
    ];

    const defaultProducts = <String, List<String>>{
      'Oturma Odası': [
        'Koltuk Takımı',
        'TV Ünitesi',
        'Televizyon',
        'Orta Sehpa',
        'Yan Sehpa',
        'Halı',
        'Fon Perde',
        'Tül Perde',
        'Güneşlik',
        'Lambader',
        'Dekoratif Ayna',
        'Yemek Masası',
        'Kitaplık',
        'Konsol',
        'Masa Örtüsü',
        'Koltuk Örtüsü',
        'Kırlent',
        'Dekoratif Objeler',
      ],
      'Yatak Odası': [
        'Baza',
        'Yatak',
        'Gardırop',
        'Komodin',
        'Şifonyer',
        'Boy Aynası',
        'Halı',
        'Makyaj Aynası',
        'Abajur',
        'Elbise Askısı',
        'Fon Perde',
        'Tül Perde',
        'Güneşlik',
        'Organizer',
      ],
      'Mutfak': [
        'Cezve',
        'Çelik Tencere Seti',
        'Tencere Seti',
        'Tava Seti',
        'Sahan Seti',
        'Düdüklü Tencere',
        'Misafir Yemek Takımı',
        'Günlük Yemek Takımı',
        'Çatal Kaşık Bıçak Takımı',
        'Bardak Takımı',
        'Günlük Kahvaltı Takımı',
        'Misafir Kahvaltı Takımı',
        'Çay Bardak Takımı',
        'Kahve Fincanı Takımı',
        'Saklama Kabı Seti',
        'Günlük Su Bardağı Seti',
        'Misafir Su Bardağı Seti',
        'Kesme Tahtası',
        'Döküm Tava',
        'Kek Kalıbı',
        'Çöp Kovası',
        'Bıçak Seti',
        'Rende',
        'Süzgeç',
        'Baharatlık Seti',
        'Sürahi',
        'Borcam Seti',
        'Salata Tabağı',
        'Kase Seti',
        'Fırın Tabağı',
        'Pasata Tabağı',
        'Kepçe',
        'Spatula',
        'Maşa',
        'Tespsi',
        'Bakliyat Kavanozu',
        'Yağdanlık',
        'Sarımsak Ezici',
        'Çırpma Teli',
        'Kevgir',
        'Sos Tavası',
        'Kupa Seti',
        'Fırın Eldiveni',
        'Bulaşık Matı',
        'Mutfak Önlüğü',
        'Karıştırma Kabı',
        'Servis Seti',
        'Kahve Yanı Su Bardağı Seti',
        'Çerezlik',
        'Sunum Tabağı',
        'Mutfak Perdesi',
        'Mutfak Halısı',
      ],
      'Banyo': [
        'Havlu Seti',
        'Bornoz Takımı',
        'Banyo Paspası',
        'Kirli Çamaşır Sepeti',
        'Sabunluk Seti',
        'Diş Fırçalık',
        'Ayna',
        'Organizer',
        'Çöp Kovası',
        'Banyo Terliği',
      ],
      'Tekstil': [
        'Nevresim Takımı',
        'Lastikli Çarşaf',
        'Pike',
        'Battaniye',
        'Yorgan',
        'Yastık',
        'El Havlusu',
        'Banyo Havlusu',
        'Mutfak Havlusu',
        'Masa Örtüsü',
        'Runner',
        'Fon Perde',
        'Misafir Havlusu',
        'Alez',
        'Yatak Örtüsü',
        'Kırlent Kılıfı',
        'Amerikan Servis Seti',
      ],
      'Beyaz Eşyalar': [
        'Buzdolabı',
        'Çamaşır Makinesi',
        'Bulaşık Makinesi',
        'Kurutma Makinesi',
        'Ocak',
        'Fırın',
      ],
      'Küçük Ev Aletleri': [
        'Robot Süpürge',
        'Elektrikli Süpürge',
        'Ütü',
        'Ütü Masası',
        'Saç Kurutma Makinesi',
        'Kahve Makinesi',
        'Kettle',
        'Mikrodalga Fırın',
        'Blender',
        'Mikser',
        'Tost Makinesi',
        'Dijital Mutfak Tartısı',
        'Çaycı',
      ],
    };

    for (var i = 0; i < defaults.length; i++) {
      final (name, color) = defaults[i];

      final category = CategoryModel(
        id: '${now.microsecondsSinceEpoch}_$i',
        name: name,
        iconCodePoint: iconFor(name).codePoint,
        colorValue: color,
        sortOrder: i,
        createdAt: now,
      );

      await _categoryRepository.add(category);

      final products = defaultProducts[name] ?? [];

      for (var j = 0; j < products.length; j++) {
        await _productRepository.add(
          ProductModel(
            id: '${category.id}_$j',
            name: products[j],
            categoryId: category.id,
            iconCodePoint: iconFor(name).codePoint,
            price: 0,
            note: null,
            isPurchased: false,
            sortOrder: j,
            createdAt: now,
          ),
        );
      }
    }

    await settingsBox.put(_seededFlagKey, true);
  }
}
