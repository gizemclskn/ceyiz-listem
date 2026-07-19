# CODING_STANDARDS.md

## Metadata

| Alan | Değer |
|------|--------|
| **Belge Adı** | Coding Standards |
| **Belge Kimliği** | CODE-001 |
| **Sürüm** | 1.0.0 |
| **Durum** | Review |
| **Belge Sahibi** | Proje Sahibi |
| **Hazırlayan** | Proje Sahibi |
| **Oluşturulma Tarihi** | 2026-07-14 |
| **Son Güncelleme Tarihi** | 2026-07-14 |
| **İlgili Belgeler** | ENGINEERING_CHARTER.md, ARCHITECTURE.md, STATE_MANAGEMENT.md |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** projesinde uygulanacak kodlama standartlarını tanımlar.

Amacı; proje genelinde okunabilir, tutarlı, sürdürülebilir ve bakım maliyeti düşük bir kod tabanı oluşturmak için ortak kuralları belirlemektir.

Bu belge dil veya framework eğitimi vermeyi amaçlamaz. Flutter ve Dart'ın resmi standartlarını tamamlayan, projeye özgü geliştirme kurallarını tanımlar.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

- Genel kodlama prensipleri
- İsimlendirme kuralları
- Dosya organizasyonu
- Widget geliştirme standartları
- State yönetimi kuralları
- Hata yönetimi yaklaşımı
- Loglama prensipleri
- Dokümantasyon standartları
- Kod inceleme kontrol listesi
- Definition of Done

Bu belge aşağıdaki konuları kapsamaz:

- Flutter lint kuralları
- Dart dil özellikleri
- Paket kullanım kılavuzları
- Mimari kararlar
- Test stratejisinin detayları

---

# General Principles

Projedeki tüm kod aşağıdaki temel prensiplere uygun olmalıdır.

| Prensip | Açıklama |
|----------|----------|
| Readability First | Kod öncelikle okunabilir olmalıdır. |
| Simplicity | Gereksiz karmaşıklıktan kaçınılmalıdır. |
| Consistency | Aynı problemler aynı yaklaşımla çözülmelidir. |
| Single Responsibility | Her sınıf ve bileşen tek bir temel sorumluluğa sahip olmalıdır. |
| Explicitness | Davranış açık ve anlaşılır olmalıdır. |
| Maintainability | Kod gelecekte kolay değiştirilebilir olmalıdır. |

Ek kurallar:

- Çalışan en basit çözüm tercih edilir.
- Erken optimizasyon yapılmaz.
- Gereksiz soyutlama eklenmez.
- Tekrar eden kod azaltılır.
- Kod, gelecekteki geliştirici tarafından kolayca anlaşılabilmelidir.

---

# Naming Conventions

İsimlendirme açık, tutarlı ve anlamlı olmalıdır.

Kurallar:

- İsimler yaptığı işi ifade etmelidir.
- Kısaltmalardan mümkün olduğunca kaçınılmalıdır.
- Genel ifadeler yerine alanı tanımlayan isimler kullanılmalıdır.
- Aynı kavram proje genelinde aynı isimle kullanılmalıdır.
- Dosya, sınıf ve bileşen isimleri birbirleriyle uyumlu olmalıdır.

Kaçınılacak yaklaşımlar:

- Belirsiz isimler
- Anlamsız kısaltmalar
- Sayısal son ekler
- Aynı kavram için farklı isimler

---

# File Organization

Dosyalar ARCHITECTURE.md belgesinde tanımlanan Feature-First yapıya uygun şekilde organize edilmelidir.

Temel kurallar:

- Her dosyanın tek bir sorumluluğu olmalıdır.
- Dosya boyutu yönetilebilir seviyede tutulmalıdır.
- İlgili bileşenler aynı özellik altında bulunmalıdır.
- Ortak bileşenler yalnızca gerçekten ortak olduklarında paylaşılmalıdır.
- Gereksiz klasör derinliği oluşturulmamalıdır.

Dosya organizasyonu, mimariyi yansıtmalı ve proje büyüdükçe okunabilirliğini korumalıdır.

---

# Widget Standards

Widget geliştirme yaklaşımı aşağıdaki prensiplere dayanır.

- Widget'lar tek bir kullanıcı arayüzü sorumluluğuna sahip olmalıdır.
- Büyük widget'lar anlamlı alt bileşenlere ayrılmalıdır.
- İş mantığı widget içerisinde tutulmamalıdır.
- Widget'lar yeniden kullanılabilir olacak şekilde tasarlanmalıdır.
- Görsel düzen ile iş kuralları birbirinden ayrılmalıdır.

Bir widget büyüdüğünde ilk çözüm daha fazla koşul eklemek değil, sorumluluklarını ayırmak olmalıdır.

---

# State Management Standards

State yönetimi, STATE_MANAGEMENT.md belgesinde tanımlanan prensiplere uygun olmalıdır.

Ek standartlar:

- State yalnızca gerektiği yerde tutulmalıdır.
- Geçici UI durumları global state'e taşınmamalıdır.
- İş mantığı kullanıcı arayüzüne yazılmamalıdır.
- State değişiklikleri öngörülebilir olmalıdır.
- Gereksiz yeniden oluşturmalara neden olacak yapıdan kaçınılmalıdır.
- Aynı veri birden fazla state içerisinde yönetilmemelidir.

State yönetimi okunabilirliği azaltacak seviyede karmaşık hâle getirilmemelidir.

---

# Error Handling Standards

Hatalar kontrollü ve tutarlı şekilde yönetilmelidir.

Kurallar:

- Hatalar sessizce yok sayılmaz.
- Kullanıcıya teknik hata mesajı gösterilmez.
- Beklenebilir hatalar uygulama akışının doğal parçası olarak ele alınır.
- Kritik olmayan hatalar uygulamanın çalışmasını durdurmamalıdır.
- Hata yönetimi kullanıcı deneyimini koruyacak şekilde uygulanmalıdır.

Hata yönetimi, sistem davranışını öngörülebilir hâle getirmelidir.

---

# Logging Standards

Loglama yalnızca geliştirme, hata analizi ve bakım amacıyla kullanılmalıdır.

Kurallar:

- Hassas kullanıcı verileri loglanmaz.
- Gereksiz bilgi üretilmez.
- Aynı olay tekrar tekrar kaydedilmez.
- Log mesajları anlamlı ve bağlam içermelidir.
- Üretim ortamında gereksiz ayrıntılı loglardan kaçınılmalıdır.

Loglama hata ayıklamayı kolaylaştırmalı, performansı olumsuz etkilememelidir.

---

# Documentation Standards

Kod ile dokümantasyon birlikte gelişmelidir.

Aşağıdaki durumlarda ilgili belgeler güncellenmelidir:

- Mimari karar değişikliği
- Yeni özellik eklenmesi
- Davranış değişikliği
- Yeni teknik kural eklenmesi
- Yeni ADR oluşturulması

Kod ile dokümantasyon arasında çelişki oluşmasına izin verilmez.

---

# Code Review Checklist

Her geliştirme tamamlandığında aşağıdaki kontrol listesi uygulanmalıdır.

| Kontrol | Durum |
|----------|--------|
| Mimariye uygun mu? | ☐ |
| Kod okunabilir mi? | ☐ |
| Gereksiz karmaşıklık var mı? | ☐ |
| Tek sorumluluk prensibi korunmuş mu? | ☐ |
| İş mantığı doğru katmanda mı? | ☐ |
| State yönetimi standartlara uygun mu? | ☐ |
| Hata yönetimi yeterli mi? | ☐ |
| Gereksiz tekrar var mı? | ☐ |
| Dokümantasyon güncellendi mi? | ☐ |
| Yeni ADR gerekiyor mu? | ☐ |

Kod incelemesinin amacı yalnızca hata bulmak değil, proje standartlarının korunmasını sağlamaktır.

---

# Definition of Done

Bir geliştirme görevi aşağıdaki koşullar sağlandığında tamamlanmış kabul edilir.

- Gereksinimler eksiksiz karşılanmıştır.
- Mimari standartlara uygundur.
- Kod okunabilir ve sürdürülebilirdir.
- `flutter analyze` çıktısı temizdir.
- Kod biçimlendirme uygulanmıştır.
- Hata senaryoları değerlendirilmiştir.
- İlgili dokümantasyon güncellenmiştir.
- Yeni teknik borç oluşturulmamıştır.
- Gerekliyse ADR oluşturulmuştur.

Bu kriterler Sprint tamamlanma ölçütü olarak da kullanılacaktır.

---

# Related Documents

- ENGINEERING_CHARTER.md
- PRD.md
- ARCHITECTURE.md
- DATA_STRATEGY.md
- STATE_MANAGEMENT.md
- MONETIZATION.md

---

# Revision History

| Sürüm | Tarih | Açıklama |
|--------|--------|----------|
| 1.0.0 | 2026-07-14 | İlk Review sürümü oluşturuldu. |
```
