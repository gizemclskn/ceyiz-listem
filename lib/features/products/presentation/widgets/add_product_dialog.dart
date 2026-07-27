import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Ürün ekleme/düzenleme formunu gösteren alt sayfa (bottom sheet).
///
/// [product] verilirse düzenleme modunda açılır ve mevcut değerlerle
/// önceden doldurulur; verilmezse yeni ürün ekleme modunda açılır.
/// İkon her zaman kategoriden miras alınır.
class AddProductDialog extends ConsumerStatefulWidget {
  const AddProductDialog({super.key, required this.categoryId, this.product});

  final String categoryId;
  final ProductModel? product;

  @override
  ConsumerState<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends ConsumerState<AddProductDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _noteController;

  String? _nameError;
  String? _priceError;

  static const int _maxNameLength = 50;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product == null || product.price == 0
          ? ''
          : (product.price / 100).toStringAsFixed(0),
    );
    _noteController = TextEditingController(text: product?.note ?? '');
  }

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
    final trimmedNote = _noteController.text.trim();

    String? nameError;
    String? priceError;
    double parsedPrice = 0;

    if (trimmedName.isEmpty) {
      nameError = 'Ürün adı boş olamaz.';
    } else if (trimmedName.length > _maxNameLength) {
      nameError = 'Ürün adı en fazla $_maxNameLength karakter olabilir.';
    }

    if (priceText.isNotEmpty) {
      final value = double.tryParse(priceText.replaceAll(',', '.'));
      if (value == null) {
        priceError = 'Geçerli bir fiyat girin.';
      } else if (value < 0) {
        priceError = 'Fiyat negatif olamaz.';
      } else {
        parsedPrice = value;
      }
    }

    setState(() {
      _nameError = nameError;
      _priceError = priceError;
    });

    if (nameError != null || priceError != null) {
      return;
    }

    final notifier = ref.read(productStateNotifierProvider.notifier);

    if (_isEditMode) {
      final existing = widget.product!;
      final updatedProduct = ProductModel(
        id: existing.id,
        name: trimmedName,
        categoryId: existing.categoryId,
        iconCodePoint: existing.iconCodePoint,
        price: (parsedPrice * 100).round(),
        note: trimmedNote.isEmpty ? null : trimmedNote,
        isPurchased: existing.isPurchased,
        sortOrder: existing.sortOrder,
        createdAt: existing.createdAt,
      );
      notifier.update(updatedProduct);
    } else {
      final categories = ref.read(categoryStateNotifierProvider);
      final category = categories
          .where((c) => c.id == widget.categoryId)
          .firstOrNull;
      final iconCodePoint =
          category?.iconCodePoint ?? Icons.category_outlined.codePoint;

      final existingProducts = notifier.productsForCategory(widget.categoryId);
      final nextSortOrder = existingProducts.isEmpty
          ? 0
          : existingProducts
                    .map((product) => product.sortOrder)
                    .reduce((a, b) => a > b ? a : b) +
                1;

      final newProduct = ProductModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmedName,
        categoryId: widget.categoryId,
        iconCodePoint: iconCodePoint,
        price: (parsedPrice * 100).round(),
        note: trimmedNote.isEmpty ? null : trimmedNote,
        isPurchased: false,
        sortOrder: nextSortOrder,
        createdAt: DateTime.now(),
      );
      notifier.add(newProduct);
    }

    Navigator.of(context).pop();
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
            Text(
              _isEditMode ? 'Ürünü düzenle' : 'Yeni ürün',
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
