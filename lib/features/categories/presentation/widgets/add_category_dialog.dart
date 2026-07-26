import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';

/// Yeni kategori ekleme formunu gösteren alt sayfa (bottom sheet).
///
/// Bu widget form validasyonu yapar ancak henüz gerçek bir kayıt
/// işlemi gerçekleştirmez.
class AddCategoryDialog extends StatefulWidget {
  const AddCategoryDialog({super.key});

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  String? _errorText;

  static const int _maxNameLength = 30;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final trimmedName = _nameController.text.trim();

    if (trimmedName.isEmpty) {
      setState(() {
        _errorText = 'Kategori adı boş olamaz.';
      });
      return;
    }

    if (trimmedName.length > _maxNameLength) {
      setState(() {
        _errorText = 'Kategori adı en fazla $_maxNameLength karakter olabilir.';
      });
      return;
    }

    setState(() {
      _errorText = null;
    });

    // Gerçek kayıt işlemi Task 26'da eklenecek.
  }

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
      TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Örn. Misafir odası',
              filled: true,
              fillColor: AppColors.card,
              errorText: _errorText,
              border: const OutlineInputBorder(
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
                  onPressed: _handleSave,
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