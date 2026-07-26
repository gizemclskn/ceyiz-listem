import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/categories/constants/category_icon_options.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';

/// Uygulama ilk açıldığında varsayılan kategorileri ekleyen servis.
///
/// Kategoriler yalnızca daha önce hiç seed edilmemişse eklenir; bu
/// durum "categoriesSeeded" bayrağıyla kalıcı olarak izlenir, box'ın
/// boş olup olmaması bu kararı etkilemez. Böylece kullanıcı tüm
/// kategorilerini silse bile varsayılanlar geri gelmez.
class CategorySeedService {
  const CategorySeedService(this._repository);

  final CategoryRepository _repository;

  static const String _seededFlagKey = 'categoriesSeeded';

  /// Daha önce hiç seed edilmemişse varsayılan kategorileri ekler.
  Future<void> seedIfNeeded() async {
    final settingsBox = Hive.box(HiveBoxConstants.appSettingsBox);
    final alreadySeeded =
        settingsBox.get(_seededFlagKey, defaultValue: false) as bool;

    if (alreadySeeded) {
      return;
    }

    final now = DateTime.now();

    IconData iconFor(String label) {
      return categoryIconOptions
          .firstWhere((option) => option.label == label)
          .icon;
    }

    final defaults = <(String name, int color)>[
      ('Oturma Odası', 0xFFE3A8B5),
      ('Yatak Odası', 0xFFC0A8CC),
      ('Mutfak', 0xFFA8BC9C),
      ('Banyo', 0xFFA3B7C4),
      ('Tekstil', 0xFF9AC0B9),
      ('Dekorasyon', 0xFFDCC08A),
      ('Elektronik', 0xFFCBA890),
    ];

    for (var i = 0; i < defaults.length; i++) {
      final (name, color) = defaults[i];
      await _repository.add(
        CategoryModel(
          id: '${now.microsecondsSinceEpoch}_$i',
          name: name,
          iconCodePoint: iconFor(name).codePoint,
          colorValue: color,
          sortOrder: i,
          createdAt: now,
        ),
      );
    }

    await settingsBox.put(_seededFlagKey, true);
  }
}
