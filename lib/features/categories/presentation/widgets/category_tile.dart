import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';

/// Kategori listesinde her bir kategoriyi temsil eden reusable kart.
///
/// Icon, renk, isim ve bir "ilerle" göstergesi içerir. Dokunulduğunda
/// [onTap] tetiklenir (düzenleme akışı için kullanılır).
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, this.onTap});

  final CategoryModel category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final categoryColor = Color(category.colorValue);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border, width: 0.5),
          borderRadius: AppTheme.signatureRadius,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.iconBg,
                borderRadius: BorderRadius.only(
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
              child: Text(
                category.name,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 16,
              color: AppColors.label,
            ),
          ],
        ),
      ),
    );
  }
}