import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 0)
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.sortOrder,
    required this.createdAt,
    this.budgetTarget,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int iconCodePoint;

  @HiveField(3)
  final int colorValue;

  @HiveField(4)
  final int sortOrder;

  @HiveField(5)
  final DateTime createdAt;

  /// Kategori bazlı bütçe hedefi, kuruş cinsinden. Girilmemişse null.
  @HiveField(6)
  final int? budgetTarget;

  CategoryModel copyWith({
    String? id,
    String? name,
    int? iconCodePoint,
    int? colorValue,
    int? sortOrder,
    DateTime? createdAt,
    int? budgetTarget,
    bool clearBudgetTarget = false,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      budgetTarget: clearBudgetTarget
          ? null
          : (budgetTarget ?? this.budgetTarget),
    );
  }
}
