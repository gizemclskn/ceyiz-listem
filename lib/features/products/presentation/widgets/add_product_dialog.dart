import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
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

  /// Yeni ürün eklerken eşik tutup ödüllü reklam gösterilirken true
  /// olur; formu kilitlemek (çift kayıt/çıkışı engellemek) için
  /// kullanılır.
  bool _isProcessing = false;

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
          : _formatPriceForInput(product.price),
    );
    _noteController = TextEditingController(text: product?.note ?? '');
  }

  /// Kuruş cinsinden fiyatı, düzenleme alanına uygun metne çevirir.
  ///
  /// Tam sayı ise ondalık göstermeden, değilse virgüllü olarak
  /// (yuvarlamadan) döndürür.
  static String _formatPriceForInput(int priceInKurus) {
    final value = priceInKurus / 100;
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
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
      await notifier.update(updatedProduct);
      if (mounted) Navigator.of(context).pop();
      return;
    }

    // Yeni ürün ekleniyor: bu ekleme eşik tutuyorsa (6, 14, 22, ...)
    // önce ödüllü reklamı göster, sonra kaydet.
    final shouldShowRewarded = AdCounters.instance
        .shouldShowRewardedForNextProduct();

    if (shouldShowRewarded) {
      setState(() => _isProcessing = true);
      await AdService.showRewardedForProductAdd();
      if (!mounted) return;
      setState(() => _isProcessing = false);
    }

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
    await notifier.add(newProduct);
    AdCounters.instance.recordProductAdded();

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.cream,
        borderRadius: const BorderRadius.only(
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
                  color: colors.borderStrong,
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
              enabled: !_isProcessing,
              decoration: InputDecoration(
                hintText: 'Örn. Kahve makinesi',
                filled: true,
                fillColor: colors.card,
                errorText: _nameError,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: colors.border, width: 0.5),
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
              enabled: !_isProcessing,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Örn. 3200',
                filled: true,
                fillColor: colors.card,
                errorText: _priceError,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: colors.border, width: 0.5),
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
              enabled: !_isProcessing,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'İsteğe bağlı not...',
                filled: true,
                fillColor: colors.card,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: colors.border, width: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('İptal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handleSave,
                    child: _isProcessing
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Kaydet'),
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
