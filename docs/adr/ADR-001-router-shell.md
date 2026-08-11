# ADR-001: Ana Navigasyon için StatefulShellRoute.indexedStack

**Durum:** Kabul edildi
**Tarih:** 2026-08-11
**İlgili task'lar:** Sprint 4 — 13, 14, 15

## Bağlam

Uygulamanın 3 (ileride 4) ana sekmesi var: Ana sayfa, Koleksiyon, Bütçe
(ve Sprint 7'de Ayarlar). Mevcut router düz `GoRoute` listesiydi; her
ekran kendi `Scaffold`'ında ayrı ayrı `AppBottomNav` örnekliyor, sekme
değişimi `context.go()` ile yapılıyordu. Bunun getirdiği sorunlar:

- Sekmeler arasında geçiş yapıldığında her ekran sıfırdan build ediliyor;
  scroll pozisyonu, `ReorderableListView` state'i gibi UI state korunmuyor.
- Koleksiyon → Ürünler ekranına gidip sekme değiştirip geri dönüldüğünde
  ürün ekranı state'i kaybolabiliyor.
- `AppBottomNav`'ın hangi sekmede olduğunu bilmesi için her ekranın
  manuel olarak `currentIndex` geçmesi gerekiyor — kolayca unutulabilir/
  yanlış geçirilebilir bir kaynak.
- Geri tuşu davranışı ekrandan ekrana tutarsız (bkz. `product_screen.dart`
  içindeki elle eklenen geri butonu — Task 16).

## Değerlendirilen Seçenekler

1. **Mevcut yapıyı koru, sadece `currentIndex` yönetimini merkezi bir
   provider'a taşı.** Sekme state'i korunma sorununu çözmüyor; her
   ekran hâlâ ayrı ayrı build ediliyor.
2. **`ShellRoute` (indexed olmayan, tek Navigator).** Tüm sekmeler tek
   bir `Navigator` paylaşır; bottom nav'ı tek yerde toplamayı sağlar
   ama sekme değişiminde widget tree yine yeniden build edilir, state
   korunmaz.
3. **`StatefulShellRoute.indexedStack`.** Her sekme (branch) kendi
   `Navigator`'ına ve kendi push/pop yığınına sahip olur; go_router,
   `IndexedStack` ile sekmeler arasında geçerken widget'ları canlı
   tutar. Bottom nav tek bir `AppShell` widget'ında yaşar ve
   `StatefulNavigationShell.currentIndex` / `goBranch()` üzerinden
   sekme durumunu okur/değiştirir.

## Karar

**`StatefulShellRoute.indexedStack`** kullanılacak.

- Her sekme kendi `GlobalKey<NavigatorState>`'ine sahip bir
  `StatefulShellBranch` olur (Ana sayfa, Koleksiyon, Bütçe).
- Koleksiyon branch'i, ürün ekranını (`/categories/:categoryId/products`)
  kendi alt rotası olarak barındırır — böylece ürün ekranından sekme
  değiştirip geri dönüldüğünde o ekran state'i korunur, geri tuşu da
  doğal olarak kategori listesine döner.
- Tüm sekmelerin ortak gövdesi tek bir `AppShell` widget'ında toplanır;
  `AppBottomNav` artık `currentIndex` yerine `navigationShell` parametresi
  alır ve `navigationShell.goBranch(index)` ile sekme değiştirir.
- Ayarlar sekmesi (index 3) Sprint 7'ye kadar gerçek bir ekrana/branch'e
  sahip olmadığı için `AppBottomNav` içinde özel durum olarak ele alınır
  (branch geçişi yerine bilgilendirme snackbar'ı).

## Sonuçlar

**Artılar**
- Sekme değişiminde ekran state'i (scroll, form, liste sıralaması vb.)
  korunur.
- Bottom nav tek bir yerde tanımlı; ekranların kendi `currentIndex`'lerini
  elle geçirmesi gerekmiyor — hata payı azalıyor.
- Her branch'in kendi geri tuşu yığını olduğu için nested route'larda
  (ürün ekranı gibi) geri davranışı tutarlı ve öngörülebilir.

**Eksiler / dikkat edilecekler**
- `IndexedStack` tüm sekmeleri aynı anda bellekte tutar — sekme sayısı
  arttıkça (Sprint 7 sonrası 4 sekme) bellek kullanımı bir miktar artar;
  şu an için kabul edilebilir.
- Ayarlar sekmesi gerçek bir branch olmadığı için `AppBottomNav`'da özel
  durum kodu var; Sprint 7'de gerçek route eklenince bu özel durum
  kaldırılıp normal bir `StatefulShellBranch`'e dönüştürülecek.
- Task 17'de gerçek cihazda regresyon testi (sekme geçişi + geri tuşu +
  state korunumu) bu kararı doğrulamadan Sprint 4 kapanmayacak.
