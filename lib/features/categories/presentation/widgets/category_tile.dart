import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Kategori listesinde her bir kategoriyi temsil eden reusable kart.
///
/// Karta dokunulduğunda [onTap] (ürün listesine gitme), kalem
/// ikonuna dokunulduğunda [onEdit] (düzenleme), çöp kutusu ikonuna
/// dokunulduğunda [onDelete] (silme) tetiklenir. Kategoriye ait
/// ürün sayısı ve satın alma yüzdesi otomatik hesaplanır.
class CategoryTile extends ConsumerWidget {
  const CategoryTile({
    super.key,
    required this.category,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final CategoryModel category;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final categoryColor = Color(category.colorValue);

    final allProducts = ref.watch(productStateNotifierProvider);
    final categoryProducts = allProducts
        .where((product) => product.categoryId == category.id)
        .toList();
    final totalCount = categoryProducts.length;
    final purchasedCount = categoryProducts
        .where((product) => product.isPurchased)
        .length;
    final progressPercent = totalCount == 0
        ? 0
        : ((purchasedCount / totalCount) * 100).round();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.border, width: 0.5),
          borderRadius: AppTheme.signatureRadius,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.iconBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Icon(
                // TODO(Task 24): iconCodePoint yerine isim/key tabanlı bir
                // ikon eşlemesine geçilecek; dinamik codePoint icon
                // tree-shaking ile uyumlu değil.
                // ignore: non_const_argument_for_const_parameter
                IconData(category.iconCodePoint, fontFamily: 'MaterialIcons'),
                size: 17,
                color: categoryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (totalCount > 0)
                    Text(
                      '$purchasedCount/$totalCount ürün',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (totalCount > 0) ...[
              Text(
                '%$progressPercent',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.terracottaDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: colors.label,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                splashRadius: 18,
              ),
            const SizedBox(width: 8),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: colors.dangerText,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                splashRadius: 18,
              ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 16, color: colors.label),
          ],
        ),
      ),
    );
  }
}
