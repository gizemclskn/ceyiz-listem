import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 1)
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.iconCodePoint,
    required this.price,
    required this.note,
    required this.isPurchased,
    required this.sortOrder,
    required this.createdAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String categoryId;

  @HiveField(3)
  final int iconCodePoint;

  /// Fiyat, kuruş cinsinden saklanır (örn. ₺3.200,00 → 320000).
  /// Bu, bütçe toplamalarında yuvarlama hatasını önlemek için
  /// bilinçli bir tercihtir.
  @HiveField(4)
  final int price;

  @HiveField(5)
  final String? note;

  @HiveField(6)
  final bool isPurchased;

  @HiveField(7)
  final int sortOrder;

  @HiveField(8)
  final DateTime createdAt;
}
