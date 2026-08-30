import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';

/// Kullanıcının elle girdiği, kuruş cinsinden toplam bütçeyi yönetir.
///
/// [HiveBoxConstants.appSettingsBox] içinde kalıcı olarak saklanır.
/// Kullanıcı hiç toplam bütçe girmemişse state null'dır; bu durumda
/// [budgetSummaryProvider] hiçbir hedef göstermez (bkz. BudgetScreen'de
/// "Toplam bütçe girilmedi" durumu).
class TotalBudgetNotifier extends StateNotifier<int?> {
  TotalBudgetNotifier() : _persist = true, super(null) {
    _load();
  }

  /// Yalnızca testler için: Hive'a hiç dokunmadan, doğrudan verilen
  /// [initialValue] ile bir notifier oluşturur. `setTotalBudget` (ve
  /// dolayısıyla `syncWithCategoryBudgetSum`) çağrıldığında da state
  /// değişir ama Hive box'a yazma/silme yapılmaz.
  @visibleForTesting
  TotalBudgetNotifier.forTesting(super.initialValue) : _persist = false;

  /// Hive'a kalıcı yazma yapılıp yapılmayacağı. Yalnızca `forTesting`
  /// ile oluşturulduğunda false olur.
  final bool _persist;

  static const _key = 'totalBudget';

  Box get _box => Hive.box(HiveBoxConstants.appSettingsBox);

  void _load() {
    final stored = _box.get(_key);
    state = stored is int ? stored : null;
  }

  /// Kullanıcının elle girdiği toplam bütçeyi kaydeder.
  ///
  /// [value] null verilirse toplam bütçe temizlenir (ör. kullanıcı alanı
  /// boş bırakıp kaydettiğinde).
  Future<void> setTotalBudget(int? value) async {
    state = value;
    if (!_persist) return;
    if (value == null) {
      await _box.delete(_key);
    } else {
      await _box.put(_key, value);
    }
  }

  /// Koleksiyon bütçeleri toplamı [categoryBudgetSum], mevcut toplam
  /// bütçeyi aşıyorsa toplam bütçeyi bu değere yükseltir.
  ///
  /// Yalnızca kullanıcı zaten bir toplam bütçe girmişse ("aşma" ancak bir
  /// hedef varsa anlamlıdır) ve koleksiyon toplamı bu hedefi geçiyorsa
  /// devreye girer. Güncelleme yapıldıysa true döner; çağıran taraf
  /// (bkz. CategoryStateNotifier) bunu kullanıcıya bildirmek için
  /// kullanabilir.
  Future<bool> syncWithCategoryBudgetSum(int categoryBudgetSum) async {
    final current = state;
    if (current != null && categoryBudgetSum > current) {
      await setTotalBudget(categoryBudgetSum);
      return true;
    }
    return false;
  }
}

final totalBudgetProvider = StateNotifierProvider<TotalBudgetNotifier, int?>((
  ref,
) {
  return TotalBudgetNotifier();
});

/// Koleksiyon bütçeleri toplam bütçeyi aştığı için otomatik bir
/// güncelleme yapıldığında artan bir sayaç.
///
/// UI katmanı (bkz. BudgetScreen) bu sayacı `ref.listen` ile dinleyip
/// değiştiğinde kullanıcıya bir bildirim (SnackBar) gösterir. State'in
/// kendisi anlamsızdır; yalnızca değişim bir olay tetikler.
final budgetAutoAdjustedEventProvider = StateProvider<int>((ref) => 0);
