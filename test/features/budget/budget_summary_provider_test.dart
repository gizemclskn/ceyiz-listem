import 'package:flutter_test/flutter_test.dart';

import 'package:ceyiz_listem/features/budget/presentation/providers/total_budget_provider.dart';

void main() {
  group('TotalBudgetNotifier', () {
    test('başlangıç değeri null olabilir', () {
      final notifier = TotalBudgetNotifier.forTesting(null);

      expect(notifier.state, isNull);

      notifier.dispose();
    });

    test('başlangıç değeri verilen değer olmalıdır', () {
      final notifier = TotalBudgetNotifier.forTesting(100000);

      expect(notifier.state, 100000);

      notifier.dispose();
    });

    test('kategori bütçesi mevcut bütçeyi aşmıyorsa değiştirmez', () async {
      final notifier = TotalBudgetNotifier.forTesting(100000);

      final adjusted = await notifier.syncWithCategoryBudgetSum(90000);

      expect(adjusted, isFalse);
      expect(notifier.state, 100000);

      notifier.dispose();
    });

    test('kategori bütçesi mevcut bütçeyi aşarsa bütçeyi yükseltir', () async {
      final notifier = TotalBudgetNotifier.forTesting(100000);

      final adjusted = await notifier.syncWithCategoryBudgetSum(150000);

      expect(adjusted, isTrue);
      expect(notifier.state, 150000);

      notifier.dispose();
    });

    test('kategori bütçesi mevcut bütçeye eşitse değiştirmez', () async {
      final notifier = TotalBudgetNotifier.forTesting(100000);

      final adjusted = await notifier.syncWithCategoryBudgetSum(100000);

      expect(adjusted, isFalse);
      expect(notifier.state, 100000);

      notifier.dispose();
    });

    test('mevcut toplam bütçe null ise otomatik güncelleme yapmaz', () async {
      final notifier = TotalBudgetNotifier.forTesting(null);

      final adjusted = await notifier.syncWithCategoryBudgetSum(150000);

      expect(adjusted, isFalse);
      expect(notifier.state, isNull);

      notifier.dispose();
    });
  });
}