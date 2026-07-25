import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';

/// Yeni kategori ekleme formunu gösteren alt sayfa (bottom sheet).
///
/// Bu widget henüz herhangi bir kayıt işlemi yapmaz; yalnızca
/// form arayüzünü barındırır.
class AddCategoryDialog extends StatelessWidget {
  const AddCategoryDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 34,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Text(
            'Yeni kategori',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 18),
          Text(
            'Kategori adı',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Örn. Misafir odası',
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: AppTheme.signatureRadius,
                borderSide: BorderSide(color: AppColors.border, width: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Bir ikon seç',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (index) {
              return Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 10),
                decoration: const BoxDecoration(
                  color: AppColors.iconBg,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          Text(
            'Bir renk seç',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (index) {
              return Container(
                width: 32,
                height: 32,
                margin: const EdgeInsets.only(right: 10),
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('İptal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}