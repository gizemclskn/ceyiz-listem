import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/budget/presentation/providers/budget_summary_provider.dart';
import 'package:ceyiz_listem/features/budget/presentation/providers/total_budget_provider.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';

final _wholeCurrencyFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 0,
);

final _decimalCurrencyFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 2,
);

/// Kuruş cinsinden bir tutarı "₺12.345" biçiminde formatlar.
///
/// Küsuratsız tutarlarda ondalık basmaz; küsuratlı tutarlarda
/// (ör. 32,50 ₺) yuvarlamadan virgüllü gösterir.
String _formatTL(int kurus) {
  final value = kurus / 100;
  final isWhole = value == value.roundToDouble();
  return (isWhole ? _wholeCurrencyFormat : _decimalCurrencyFormat).format(
    value,
  );
}

void _openTotalBudgetEditSheet(BuildContext context, int? currentValue) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _TotalBudgetEditSheet(initialValue: currentValue),
  );
}

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryStateNotifierProvider);
    final summary = ref.watch(budgetSummaryProvider);
    final colors = context.colors;

    // Koleksiyon bütçeleri toplamı, toplam bütçeyi aştığı için otomatik
    // bir güncelleme yapıldığında kullanıcıya bunu bildiriyoruz.
    ref.listen<int>(budgetAutoAdjustedEventProvider, (previous, next) {
      if (previous == null) return;
      final updatedTotal = ref.read(totalBudgetProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updatedTotal != null
                ? 'Koleksiyon bütçeleri toplam bütçeyi aştığı için '
                      'toplam bütçe ${_formatTL(updatedTotal)} olarak '
                      'güncellendi.'
                : 'Koleksiyon bütçeleri toplam bütçeyi aştığı için '
                      'toplam bütçe güncellendi.',
          ),
        ),
      );
    });

    return Scaffold(
      backgroundColor: colors.cream,
      body: SafeArea(
        child: categories.isEmpty
            ? const Center(child: Text('Henüz kategori eklenmedi.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'BÜTÇE ÖZETİ',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.label,
                          letterSpacing: 0.5,
                        ),
                      ),
                      InkWell(
                        onTap: () => _openTotalBudgetEditSheet(
                          context,
                          summary.totalTarget,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: colors.label,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (summary.totalTarget == null) ...[
                    _BudgetEntryCta(
                      onTap: () => _openTotalBudgetEditSheet(context, null),
                    ),
                    const SizedBox(height: 14),
                  ] else ...[
                    GestureDetector(
                      onTap: () => _openTotalBudgetEditSheet(
                        context,
                        summary.totalTarget,
                      ),
                      child: Text(
                        _formatTL(summary.totalTarget!),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _OverallDonutRow(summary: summary),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'HARCANAN',
                          value: _formatTL(summary.totalSpent),
                          background: colors.card,
                          icon: Icons.account_balance_wallet_outlined,
                          iconBadgeColor: colors.iconBg,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'KALAN TUTAR',
                          value: summary.remaining != null
                              ? _formatTL(summary.remaining!)
                              : '—',
                          background: colors.iconBg,
                          icon: Icons.track_changes_outlined,
                          iconBadgeColor: colors.cream,
                        ),
                      ),
                    ],
                  ),
                  if (summary.breakdown.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'KOLEKSİYON BAZINDA',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.label,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 20,
                      alignment: WrapAlignment.start,
                      children: [
                        for (final item in summary.breakdown)
                          SizedBox(
                            width:
                                (MediaQuery.of(context).size.width -
                                    16 * 2 -
                                    16 * 2) /
                                3,
                            child: _CategoryDonut(item: item),
                          ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 14),
                    const _InfoTipCard(
                      text:
                          'Kategori bazında özet için kategorilere bütçe '
                          'hedefi ekleyebilirsin.',
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Toplam bütçeyi kullanıcının elle girip düzenlemesini sağlayan alt sayfa.
class _TotalBudgetEditSheet extends ConsumerStatefulWidget {
  const _TotalBudgetEditSheet({required this.initialValue});

  /// Kuruş cinsinden mevcut toplam bütçe. Girilmemişse null.
  final int? initialValue;

  @override
  ConsumerState<_TotalBudgetEditSheet> createState() =>
      _TotalBudgetEditSheetState();
}

class _TotalBudgetEditSheetState extends ConsumerState<_TotalBudgetEditSheet> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();

    final initial = widget.initialValue;
    final initialText = initial == null
        ? ''
        : (initial / 100).toStringAsFixed(initial % 100 == 0 ? 0 : 2);
    _controller = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSave() {
    final raw = _controller.text.trim();

    if (raw.isEmpty) {
      ref.read(totalBudgetProvider.notifier).setTotalBudget(null);
      Navigator.of(context).pop();
      return;
    }

    final normalized = raw.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);

    if (parsed == null || parsed < 0) {
      setState(() {
        _errorText = 'Geçerli bir tutar gir.';
      });
      return;
    }

    setState(() {
      _errorText = null;
    });

    ref
        .read(totalBudgetProvider.notifier)
        .setTotalBudget((parsed * 100).round());
    Navigator.of(context).pop();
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
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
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
            Text('Toplam bütçe', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Koleksiyonlara ayrı ayrı bütçe girersen ve toplamları bu '
              'tutarı aşarsa, toplam bütçe otomatik olarak güncellenir.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.label),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}')),
              ],
              decoration: InputDecoration(
                hintText: 'Örn. 15000',
                prefixText: '₺ ',
                filled: true,
                fillColor: colors.card,
                errorText: _errorText,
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

class _OverallDonutRow extends StatelessWidget {
  const _OverallDonutRow({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final target = summary.totalTarget!;
    final progress = target == 0 ? 0.0 : summary.totalSpent / target;
    final overBudget = summary.totalSpent > target;
    final remaining = summary.remaining!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _DonutRing(
          size: 112,
          strokeWidth: 11,
          progress: progress,
          overBudget: overBudget,
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: overBudget ? colors.dangerText : colors.terracottaDark,
              ),
              const SizedBox(height: 3),
              Text(
                '%${(progress * 100).round()}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HARCANAN',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.label,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 9),
              _LegendRow(
                dotGradient: true,
                text: '${_formatTL(summary.totalSpent)} harcandı',
              ),
              const SizedBox(height: 6),
              _LegendRow(
                dotGradient: false,
                text: remaining >= 0
                    ? '${_formatTL(remaining)} kaldı'
                    : '${_formatTL(-remaining)} aşıldı',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.dotGradient, required this.text});

  final bool dotGradient;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotGradient ? null : colors.borderStrong,
            gradient: dotGradient
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFFE9A3BC), colors.terracottaDark],
                  )
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.inkSoft),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.background,
    required this.icon,
    required this.iconBadgeColor,
  });

  final String label;
  final String value;
  final Color background;
  final IconData icon;
  final Color iconBadgeColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppTheme.signatureRadius,
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: iconBadgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: colors.terracottaDark),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.label,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// Kullanıcı henüz bir toplam bütçe girmemişse gösterilen, tek bir
/// eylem çağrısı içeren kart. Boş bir metin yerine kullanıcıyı
/// doğrudan [_TotalBudgetEditSheet]'i açmaya yönlendirir.
class _BudgetEntryCta extends StatelessWidget {
  const _BudgetEntryCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
      decoration: BoxDecoration(
        color: colors.iconBg,
        borderRadius: AppTheme.signatureRadius,
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.cream,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.savings_outlined,
              size: 22,
              color: colors.terracottaDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Toplam bütçeni gir',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Harcamalarını takip edebilmek için önce hedef bir bütçe '
            'belirle.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.label),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Bütçe belirle'),
          ),
        ],
      ),
    );
  }
}

/// Alt bilgilendirme metnini (ör. "kategori bazında özet için...")
/// küçük bir ikonla birlikte kart içinde gösterir.
class _InfoTipCard extends StatelessWidget {
  const _InfoTipCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 15, color: colors.label),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.label),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDonut extends StatelessWidget {
  const _CategoryDonut({required this.item});

  final CategoryBudgetBreakdown item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categoryColor = Color(item.colorValue);

    return Column(
      children: [
        _DonutRing(
          size: 64,
          strokeWidth: 8,
          progress: item.progress,
          overBudget: item.isOverBudget,
          center: Text(
            '%${(item.progress * 100).round()}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          badge: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.iconBg,
              border: Border.all(color: colors.cream, width: 2),
            ),
            child: Icon(
              // TODO(Task 24): iconCodePoint yerine isim/key tabanlı bir
              // ikon eşlemesine geçilecek; dinamik codePoint icon
              // tree-shaking ile uyumlu değil (bkz. category_tile.dart).
              // ignore: non_const_argument_for_const_parameter
              IconData(item.iconCodePoint, fontFamily: 'MaterialIcons'),
              size: 11,
              color: categoryColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.categoryName,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.inkSoft),
        ),
        const SizedBox(height: 2),
        Text(
          '${_formatTL(item.spent)}/${_formatTL(item.budgetTarget)}',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.label, fontSize: 11),
        ),
      ],
    );
  }
}

/// Ortasında ve/veya köşesinde içerik gösterilebilen dairesel ilerleme
/// halkası. Gradient dolgu için [_DonutPainter] kullanır.
class _DonutRing extends StatelessWidget {
  const _DonutRing({
    required this.size,
    required this.strokeWidth,
    required this.progress,
    this.overBudget = false,
    this.center,
    this.badge,
  });

  final double size;
  final double strokeWidth;
  final double progress;
  final bool overBudget;
  final Widget? center;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              progress: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              overBudget: overBudget,
              trackColor: colors.border,
              dangerColor: colors.dangerText,
              gradientEndColor: colors.terracottaDark,
            ),
          ),
          if (center != null) Center(child: center),
          if (badge != null) Positioned(top: -5, right: -5, child: badge!),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.progress,
    required this.strokeWidth,
    required this.overBudget,
    required this.trackColor,
    required this.dangerColor,
    required this.gradientEndColor,
  });

  final double progress;
  final double strokeWidth;
  final bool overBudget;
  final Color trackColor;
  final Color dangerColor;
  final Color gradientEndColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (overBudget) {
      progressPaint.color = dangerColor;
    } else {
      progressPaint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [const Color(0xFFE9A3BC), gradientEndColor],
      ).createShader(rect);
    }

    final sweep = 2 * math.pi * progress;
    if (sweep > 0) {
      canvas.drawArc(rect, -math.pi / 2, sweep, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.overBudget != overBudget ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.dangerColor != dangerColor ||
      oldDelegate.gradientEndColor != gradientEndColor;
}
