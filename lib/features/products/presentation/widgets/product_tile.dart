import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';

/// Ürün listesinde her bir ürünü temsil eden reusable kart.
///
/// Icon, isim, fiyat ve satın alma durumu rozeti içerir. Durum
/// rozetine dokunulduğunda [onToggleStatus] tetiklenir.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.index,
    this.onTap,
    this.onToggleStatus,
    this.onDelete,
    this.showDragHandle = true,
  });

  final ProductModel product;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onDelete;

  /// Sürükleyerek sıralama kolunun gösterilip gösterilmeyeceği.
  ///
  /// Arama/filtre uygulanmışken liste [ReorderableListView] içinde
  /// olmadığından (sıra index'leri filtrelenmiş listeye göre kaydığı
  /// için) bu durumda `false` geçilmelidir.
  final bool showDragHandle;

  String get _formattedPrice {
    final value = product.price / 100;
    final isWhole = value == value.roundToDouble();
    final formatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: isWhole ? 0 : 2,
    );
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: context.colors.card,
          border: Border.all(color: context.colors.border, width: 0.5),
          borderRadius: AppTheme.signatureRadius,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.colors.iconBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Icon(
                // TODO(Task 24 kararına paralel): iconCodePoint yerine
                // isim/key tabanlı bir ikon eşlemesine geçilecek.
                // ignore: non_const_argument_for_const_parameter
                IconData(product.iconCodePoint, fontFamily: 'MaterialIcons'),
                size: 17,
                color: context.colors.terracottaDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    _formattedPrice,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onToggleStatus,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: product.isPurchased
                      ? context.colors.successBg
                      : context.colors.warnBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  product.isPurchased ? 'Alındı' : 'Bekliyor',
                  style: TextStyle(
                    fontSize: 11,
                    color: product.isPurchased
                        ? context.colors.successText
                        : context.colors.warnText,
                  ),
                ),
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: context.colors.dangerText,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                splashRadius: 18,
              ),
            ],
            if (showDragHandle) ...[
              const SizedBox(width: 4),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.drag_handle,
                    size: 20,
                    color: context.colors.borderStrong,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
