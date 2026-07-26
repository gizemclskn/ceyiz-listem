import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  String? _errorText;

  static const int _maxNameLength = 30;

  late CategoryIconOption _selectedIcon;
  late Color _selectedColor;

  bool get _isEditMode => widget.category != null;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _nameController = TextEditingController(text: category?.name ?? '');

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

    final notifier = ref.read(categoryStateNotifierProvider.notifier);

    if (_isEditMode) {
      final updatedCategory = CategoryModel(
        id: widget.category!.id,
        name: trimmedName,
        iconCodePoint: _selectedIcon.icon.codePoint,
        colorValue: _selectedColor.toARGB32(),
        sortOrder: widget.category!.sortOrder,
        createdAt: widget.category!.createdAt,
      );
      notifier.update(updatedCategory);
    } else {
      final existingCategories = ref.read(categoryStateNotifierProvider);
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
      );
      notifier.add(newCategory);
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
              _isEditMode ? 'Kategoriyi düzenle' : 'Yeni kategori',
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
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: categoryIconOptions.map((option) {
                final isSelected = option.icon == _selectedIcon.icon;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIcon = option;
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.iconBg,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.terracottaDark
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
                      color: AppColors.terracottaDark,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text(
              'Bir renk seç',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: categoryColorOptions.map((color) {
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: () {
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
                        color: isSelected ? AppColors.ink : Colors.transparent,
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