import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';

/// Yeni ürün ekleme formunu gösteren alt sayfa (bottom sheet).
///
/// İkon, kategoriden otomatik alınır. Fiyat isteğe bağlıdır (henüz
/// alınmamış, hediye gelmiş vb. ürünler için). Bu widget form
/// validasyonu yapar ancak henüz gerçek bir kayıt işlemi
/// gerçekleştirmez.
class AddProductDialog extends StatefulWidget {
  const AddProductDialog({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _nameError;
  String? _priceError;

  static const int _maxNameLength = 50;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final trimmedName = _nameController.text.trim();
    final priceText = _priceController.text.trim();

    String? nameError;
    String? priceError;

    if (trimmedName.isEmpty) {
      nameError = 'Ürün adı boş olamaz.';
    } else if (trimmedName.length > _maxNameLength) {
      nameError = 'Ürün adı en fazla $_maxNameLength karakter olabilir.';
    }

    // Fiyat isteğe bağlıdır; yalnızca girildiyse doğrulanır.
    if (priceText.isNotEmpty) {
      final parsedPrice = double.tryParse(priceText.replaceAll(',', '.'));
      if (parsedPrice == null) {
        priceError = 'Geçerli bir fiyat girin.';
      } else if (parsedPrice < 0) {
        priceError = 'Fiyat negatif olamaz.';
      }
    }

    setState(() {
      _nameError = nameError;
      _priceError = priceError;
    });

    if (nameError != null || priceError != null) {
      return;
    }

    // Gerçek kayıt işlemi Task 51'de eklenecek.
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
      child: SingleChildScrollView(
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
            Text('Yeni ürün', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 18),
            Text('Ürün adı', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Örn. Kahve makinesi',
                filled: true,
                fillColor: AppColors.card,
                errorText: _nameError,
                border: const OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: AppColors.border, width: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Fiyat (₺) — isteğe bağlı',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Örn. 3200',
                filled: true,
                fillColor: AppColors.card,
                errorText: _priceError,
                border: const OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: AppColors.border, width: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Not (isteğe bağlı)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'İsteğe bağlı not...',
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: AppColors.border, width: 0.5),
                ),
              ),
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
      ),
    );
  }
}
