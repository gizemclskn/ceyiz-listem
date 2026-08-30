import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/home/presentation/providers/home_summary_provider.dart';

final _currencyFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 0,
);

/// Kuruş cinsinden bir tutarı "₺12.345" biçiminde formatlar.
String _formatTL(int kurus) => _currencyFormat.format(kurus / 100);

String _greeting() {
  final hour = DateTime.now().hour;

  if (hour < 6) return 'İYİ GECELER';
  if (hour < 12) return 'GÜNAYDIN';
  if (hour < 18) return 'İYİ GÜNLER';

  return 'İYİ AKŞAMLAR';
}

/// Ana sayfadaki koleksiyon kartına dokunulduğunda çağrılır.
///
/// Sayaç burada, tıklama anında artırılır (ekran oluşturulduğunda
/// değil) — böylece aynı koleksiyona sekme değişimiyle (Navigator
/// pop'u olmadan) tekrar tekrar girilse bile her tıklama sayılır.
/// Eşiğe ulaşılmışsa, koleksiyona girmeden hemen önce interstitial
/// denenir.
Future<void> _openCollection(BuildContext context, String categoryId) async {
  AdCounters.instance.recordCategoryEntry();

  final dueToCategory = AdCounters.instance.hasCategoryPending;
  final dueToUsage = AdCounters.instance.hasUsagePending;
  if (dueToCategory || dueToUsage) {
    await AdService.tryShowInterstitial(
      dueToCategoryThreshold: dueToCategory,
      dueToUsageThreshold: dueToUsage,
    );
  }
  if (context.mounted) {
    context.go('/categories/$categoryId/products');
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          children: [
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.label,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Çeyiz Hazırlığım',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            _OverallProgressSection(summary: summary),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'KALAN BÜTÇE',
                    value: _remainingBudgetText(summary),
                    valueColor: summary.isOverBudget ? colors.dangerText : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'EKSİK ÜRÜN',
                    value: '${summary.missingProductCount} adet',
                  ),
                ),
              ],
            ),
            if (summary.collectionProgress.isNotEmpty) ...[
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'KOLEKSİYONLARIN',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.label,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${summary.collectionProgress.length} koleksiyon',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.label,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: summary.collectionProgress.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.98,
                ),
                itemBuilder: (context, index) {
                  final item = summary.collectionProgress[index];
                  return _CollectionCard(
                    item: item,
                    onTap: () => _openCollection(context, item.categoryId),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _remainingBudgetText(HomeSummary summary) {
    final remaining = summary.remainingBudget;

    if (remaining == null) return 'Hedef girilmedi';
    if (remaining < 0) return '-${_formatTL(-remaining)}';

    return _formatTL(remaining);
  }
}

class _OverallProgressSection extends StatelessWidget {
  const _OverallProgressSection({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'GENEL İLERLEME',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.label,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              '%${(summary.overallProgress * 100).round()}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProgressBar(progress: summary.overallProgress),
        if (summary.totalProductCount == 0) ...[
          const SizedBox(height: 8),
          Text(
            'Henüz ürün eklenmedi.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.inkSoft),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppTheme.signatureRadius,
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.label,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.item, required this.onTap});

  final CollectionProgress item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categoryColor = Color(item.colorValue);

    return Material(
      color: colors.card,
      borderRadius: AppTheme.signatureRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.signatureRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: AppTheme.signatureRadius,
            border: Border.all(color: colors.border, width: 0.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: _EmbroideryBadgePainter(
                        progress: item.progress,
                        color: categoryColor,
                        trackColor: colors.border,
                      ),
                    ),
                    Icon(
                      // TODO(Task 24): iconCodePoint yerine isim/key tabanlı
                      // bir ikon eşlemesine geçilecek.
                      // ignore: non_const_argument_for_const_parameter
                      IconData(item.iconCodePoint, fontFamily: 'MaterialIcons'),
                      size: 20,
                      color: categoryColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.categoryName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${item.purchasedCount}/${item.totalCount}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Çiçek yaprağı görünümünde kesikli nakış çemberi.
///
/// Her kesik düz bir çizgi değildir.
/// Kesik parçanın kendisi iki yana kıvrılan küçük bir yaprak/petal
/// formunda çizilir.
///
/// Genel görünüm:
///
///       ❯❯  ❯❯
///    ❯❯        ❯❯
///   ❯❯          ❯❯
///
/// Ancak parçalar çok küçük tutulduğu için bütün olarak
/// zarif bir çiçek/nakış çemberi oluşturur.
class _EmbroideryBadgePainter extends CustomPainter {
  const _EmbroideryBadgePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  /// Çiçek yaprağının uzunluğu.
  static const double _petalLength = 5.0;

  /// Yaprağın yanlara ne kadar açılacağı.
  static const double _petalWidth = 1.65;

  /// İki motif arasındaki boşluk.
  static const double _petalGap = 3.8;

  /// İnce nakış çizgisi.
  static const double _strokeWidth = 1.65;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);

    _drawFloralRing(
      canvas: canvas,
      rect: rect,
      progress: progress.clamp(0.0, 1.0),
    );
  }

  /// Çember boyunca küçük yaprak/çiçek motifleri oluşturur.
  ///
  /// Her motif TEK SEFER çizilir: ilerlemeye göre önce geçilenler
  /// [color] ile, kalanlar [trackColor] ile boyanır. Böylece pembe
  /// (track) ve renkli (progress) yapraklar aynı konuma üst üste
  /// çizilmez — her açı için tek bir yaprak vardır.
  void _drawFloralRing({
    required Canvas canvas,
    required Rect rect,
    required double progress,
  }) {
    final center = rect.center;
    final radius = rect.shortestSide / 2;

    final circumference = 2 * math.pi * radius;

    final motifSpacing = _petalLength + _petalGap;

    final motifCount = math.max(12, (circumference / motifSpacing).round());

    final angleStep = (2 * math.pi) / motifCount;

    final visibleMotifs = (motifCount * progress).ceil();

    for (int i = 0; i < motifCount; i++) {
      final angle = -math.pi / 2 + angleStep * i;

      // Çok küçük organik yarıçap değişimi.
      final organicOffset = math.sin(i * 1.37) * 0.35;

      final motifRadius = radius + organicOffset;

      final motifCenter = Offset(
        center.dx + math.cos(angle) * motifRadius,
        center.dy + math.sin(angle) * motifRadius,
      );

      final isFilled = i < visibleMotifs;

      _drawFloralStroke(
        canvas: canvas,
        center: motifCenter,
        angle: angle,
        // İlerlenen yapraklar hafifçe daha belirgin (uzun) çizilir.
        length: isFilled ? _petalLength + 0.7 : _petalLength,
        color: isFilled ? color : trackColor,
      );
    }
  }

  /// Tek bir çiçek yaprağı benzeri kesik çizgi çizer.
  ///
  /// Bu artık ayrı bir çiçek ikonu değildir.
  /// Kesik çizginin kendisi yaprak formundadır.
  void _drawFloralStroke({
    required Canvas canvas,
    required Offset center,
    required double angle,
    required double length,
    required Color color,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    // ------------------------------------------------------------
    // Çizginin yönü
    // ------------------------------------------------------------

    final direction = Offset(math.cos(angle), math.sin(angle));

    // Çizgiye dik yön.
    final normal = Offset(-math.sin(angle), math.cos(angle));

    // ------------------------------------------------------------
    // BAŞLANGIÇ
    // ------------------------------------------------------------

    final start = center - direction * (length * 0.5);

    // ------------------------------------------------------------
    // BİTİŞ
    // ------------------------------------------------------------

    final end = center + direction * (length * 0.5);

    // ------------------------------------------------------------
    // ÜST YAPRAK KAVİSİ
    // ------------------------------------------------------------

    final upperControl1 =
        center - direction * (length * 0.18) + normal * _petalWidth;

    final upperControl2 =
        center + direction * (length * 0.18) + normal * _petalWidth;

    path.moveTo(start.dx, start.dy);

    path.cubicTo(
      upperControl1.dx,
      upperControl1.dy,
      upperControl2.dx,
      upperControl2.dy,
      end.dx,
      end.dy,
    );

    // ------------------------------------------------------------
    // ALT YAPRAK KAVİSİ
    // ------------------------------------------------------------

    final lowerControl1 =
        center + direction * (length * 0.18) - normal * _petalWidth;

    final lowerControl2 =
        center - direction * (length * 0.18) - normal * _petalWidth;

    path.cubicTo(
      lowerControl1.dx,
      lowerControl1.dy,
      lowerControl2.dx,
      lowerControl2.dy,
      start.dx,
      start.dy,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EmbroideryBadgePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Yuvarlak uçlu, tek renkli yatay ilerleme çubuğu.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  static const double _height = 8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_height / 2),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: _height,
        backgroundColor: colors.border,
        valueColor: AlwaysStoppedAnimation<Color>(colors.terracottaDark),
      ),
    );
  }
}
