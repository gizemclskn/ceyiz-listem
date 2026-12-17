import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/categories/constants/category_color_options.dart';
import 'package:ceyiz_listem/features/categories/constants/category_icon_options.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';

/// Kategori ekleme/düzenleme formunu gösteren alt sayfa (bottom sheet).
///
/// [category] verilirse düzenleme modunda açılır ve mevcut değerlerle
/// önceden doldurulur; verilmezse yeni kategori ekleme modunda açılır.
class AddCategoryDialog extends ConsumerStatefulWidget {
  const AddCategoryDialog({super.key, this.category});

  final CategoryModel? category;

  @override
  ConsumerState<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends ConsumerState<AddCategoryDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _budgetController;
  String? _errorText;
  String? _budgetErrorText;

  /// Yeni kategori oluşturulurken ödüllü reklam gösterilirken true
  /// olur; formu kilitlemek (çift kayıt/çıkışı engellemek) için
  /// kullanılır.
  bool _isProcessing = false;

  /// Kaydetme başladıktan sonra ikinci bir kaydı engeller. [_isProcessing]
  /// ekran yeniden çizilene kadar düğmeyi kilitlemediği için ayrıca gerekli.
  bool _isSaving = false;

  static const int _maxNameLength = 30;

  late CategoryIconOption _selectedIcon;
  late Color _selectedColor;

  bool get _isEditMode => widget.category != null;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _nameController = TextEditingController(text: category?.name ?? '');

    // budgetTarget kuruş cinsinden saklanıyor; kullanıcıya TL olarak gösteriyoruz.
    final initialBudgetText = category?.budgetTarget == null
        ? ''
        : (category!.budgetTarget! / 100).toStringAsFixed(
            category.budgetTarget! % 100 == 0 ? 0 : 2,
          );
    _budgetController = TextEditingController(text: initialBudgetText);

    _selectedIcon = category == null
        ? categoryIconOptions.first
        : categoryIconOptions.firstWhere(
            (option) => option.icon.codePoint == category.iconCodePoint,
            orElse: () => categoryIconOptions.first,
          );

    _selectedColor = category == null
        ? categoryColorOptions.first
        : categoryColorOptions.firstWhere(
            (color) => color.toARGB32() == category.colorValue,
            orElse: () => categoryColorOptions.first,
          );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  /// TL cinsinden girilen metni kuruşa çevirir. Boşsa null döner.
  /// Geçersizse [_BudgetParseException] fırlatır.
  int? _parseBudgetTarget() {
    final raw = _budgetController.text.trim();
    if (raw.isEmpty) return null;

    final normalized = raw.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);

    if (parsed == null || parsed < 0) {
      throw const _BudgetParseException('Geçerli bir tutar gir.');
    }

    return (parsed * 100).round();
  }

  Future<void> _handleSave() async {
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

    int? budgetTarget;
    try {
      budgetTarget = _parseBudgetTarget();
    } on _BudgetParseException catch (e) {
      setState(() {
        _errorText = null;
        _budgetErrorText = e.message;
      });
      return;
    }

    setState(() {
      _errorText = null;
      _budgetErrorText = null;
    });

    if (_isSaving) return;
    _isSaving = true;

    // Beklemeden önce alınır: pencere kapansa bile bunlar geçerli kalır.
    final container = ProviderScope.containerOf(context, listen: false);
    final route = ModalRoute.of(context);

    if (_isEditMode) {
      final updatedCategory = widget.category!.copyWith(
        name: trimmedName,
        iconCodePoint: _selectedIcon.icon.codePoint,
        colorValue: _selectedColor.toARGB32(),
        budgetTarget: budgetTarget,
        clearBudgetTarget: budgetTarget == null,
      );
      container
          .read(categoryStateNotifierProvider.notifier)
          .update(updatedCategory);
      _closeSheet(route);
      return;
    }

    // Yeni kategori oluşturuluyor: reklam yalnızca kullanıcı onaylarsa
    // gösterilir. Reklam hazır değilse sorulmadan kaydedilir.
    if (AdService.adsReady.value) {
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
        rewarded = await AdService.showRewardedForCategoryAdd();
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
    final existingCategories = container.read(categoryStateNotifierProvider);
    final nextSortOrder = existingCategories.isEmpty
        ? 0
        : existingCategories
                  .map((category) => category.sortOrder)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    final newCategory = CategoryModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      iconCodePoint: _selectedIcon.icon.codePoint,
      colorValue: _selectedColor.toARGB32(),
      sortOrder: nextSortOrder,
      createdAt: DateTime.now(),
      budgetTarget: budgetTarget,
    );
    container.read(categoryStateNotifierProvider.notifier).add(newCategory);

    _closeSheet(route);
  }

  /// Ödüllü reklam öncesi açık onay. Pencere başka yolla kapatılırsa
  /// onay verilmemiş sayılır.
  Future<bool> _confirmRewardedAd() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yeni kategori oluştur'),
        content: const Text(
          'Yeni kategori oluşturmak için ödüllü reklam izleyebilirsiniz. '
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
              _isEditMode ? 'Kategoriyi düzenle' : 'Yeni kategori',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Text('Kategori adı', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              enabled: !_isProcessing,
              decoration: InputDecoration(
                hintText: 'Örn. Misafir odası',
                filled: true,
                fillColor: colors.card,
                errorText: _errorText,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: colors.border, width: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Koleksiyon bütçesi (isteğe bağlı)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _budgetController,
              enabled: !_isProcessing,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}')),
              ],
              decoration: InputDecoration(
                hintText: 'Örn. 1500',
                prefixText: '₺ ',
                filled: true,
                fillColor: colors.card,
                errorText: _budgetErrorText,
                border: OutlineInputBorder(
                  borderRadius: AppTheme.signatureRadius,
                  borderSide: BorderSide(color: colors.border, width: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Bir ikon seç', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: categoryIconOptions.map((option) {
                final isSelected = option.icon == _selectedIcon.icon;
                return GestureDetector(
                  onTap: _isProcessing
                      ? null
                      : () {
                          setState(() {
                            _selectedIcon = option;
                          });
                        },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.iconBg,
                      border: Border.all(
                        color: isSelected
                            ? colors.terracottaDark
                            : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                    child: Icon(
                      option.icon,
                      size: 18,
                      color: colors.terracottaDark,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text('Bir renk seç', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: categoryColorOptions.map((color) {
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: _isProcessing
                      ? null
                      : () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? colors.ink : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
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

class _BudgetParseException implements Exception {
  const _BudgetParseException(this.message);
  final String message;
}
