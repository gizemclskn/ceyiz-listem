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

  /// Kaydetme başladıktan sonra ikinci bir kaydı engeller. [_isProcessing]
  /// ekran yeniden çizilene kadar düğmeyi kilitlemediği için ayrıca gerekli.
  bool _isSaving = false;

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

    if (_isSaving) return;
    _isSaving = true;

    // Beklemeden önce alınır: pencere kapansa bile bunlar geçerli kalır.
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final route = ModalRoute.of(context);
    final categoryId = widget.categoryId;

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
      try {
        await container
            .read(productStateNotifierProvider.notifier)
            .update(updatedProduct);
      } catch (_) {
        _isSaving = false;
        rethrow;
      }
      _closeSheet(route);
      return;
    }

    // Yeni ürün ekleniyor: bu ekleme eşik tutuyorsa (6, 12, 18, ...)
    // kullanıcı onaylarsa ödüllü reklamı göster, sonra kaydet. Reklam
    // hazır değilse sorulmadan kaydedilir.
    final shouldShowRewarded = AdCounters.instance
        .shouldShowRewardedForNextProduct();

    if (shouldShowRewarded && AdService.adsReady.value) {
      final accepted = await _confirmRewardedAd();
      if (!mounted) return;
      if (!accepted) {
        // Form açık kalır, girilen bilgiler korunur.
        _isSaving = false;
        return;
      }

      setState(() => _isProcessing = true);
      var rewarded = true;
      try {
        rewarded = await AdService.showRewardedForProductAdd();
      } catch (_) {
        // Reklam hatası kaydı engellemez.
      }
      if (mounted) setState(() => _isProcessing = false);
      if (!rewarded) {
        _isSaving = false;
        return;
      }
    }

    // Beklerken veriler sıfırlanmış olabilir; güncel durum yeniden okunur.
    final category = container
        .read(categoryStateNotifierProvider)
        .where((c) => c.id == categoryId)
        .firstOrNull;
    if (category == null) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Koleksiyon silindiği için ürün eklenmedi.'),
        ),
      );
      _closeSheet(route);
      return;
    }

    try {
      final notifier = container.read(productStateNotifierProvider.notifier);
      final existingProducts = notifier.productsForCategory(categoryId);
      final nextSortOrder = existingProducts.isEmpty
          ? 0
          : existingProducts
                    .map((product) => product.sortOrder)
                    .reduce((a, b) => a > b ? a : b) +
                1;

      final newProduct = ProductModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmedName,
        categoryId: categoryId,
        iconCodePoint: category.iconCodePoint,
        price: (parsedPrice * 100).round(),
        note: trimmedNote.isEmpty ? null : trimmedNote,
        isPurchased: false,
        sortOrder: nextSortOrder,
        createdAt: DateTime.now(),
      );
      await notifier.add(newProduct);
      AdCounters.instance.recordProductAdded();
    } catch (_) {
      _isSaving = false;
      rethrow;
    }

    _closeSheet(route);
  }

  /// Ödüllü reklam öncesi açık onay. Pencere başka yolla kapatılırsa
  /// onay verilmemiş sayılır.
  Future<bool> _confirmRewardedAd() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yeni ürün ekle'),
        content: const Text(
          'Bu ürünü eklemek için ödüllü reklam izleyebilirsiniz. '
          'Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Şimdi değil'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reklamı izle ve devam et'),
          ),
        ],
      ),
    );
    return accepted ?? false;
  }

  /// Pencereyi yalnızca hâlâ en üstteyse kapatır; kapanmakta olan bir
  /// pencereden ikinci `pop` alttaki sayfayı kapatırdı.
  void _closeSheet(ModalRoute<Object?>? route) {
    if (mounted && (route?.isCurrent ?? false)) Navigator.of(context).pop();
  }

  /// Ödüllü reklam beklenirken geri tuşu, dışarı dokunma ve aşağı
  /// kaydırma ile kapatmayı engeller.
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isProcessing,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _isProcessing ? (_) {} : null,
        child: _buildSheet(context),
      ),
    );
  }

  Widget _buildSheet(BuildContext context) {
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
