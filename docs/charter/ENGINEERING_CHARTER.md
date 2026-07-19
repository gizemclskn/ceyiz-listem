# ENGINEERING_CHARTER.md

## Metadata

| Alan                  | Değer                              |
| --------------------- | ---------------------------------- |
| Belge Kimliği         | CHARTER-001                        |
| Sürüm                 | 1.0.0                              |
| Durum                 | Review                             |
| Belge Sahibi          | Proje Sahibi                       |
| Hazırlayan            | Proje Sahibi                       |
| Oluşturulma Tarihi    | 2026-07-13                         |
| Son Güncelleme Tarihi | 2026-07-13                         |
| Sorumlu Rol           | Project Owner / Software Architect |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** projesinin temel mühendislik yaklaşımını, geliştirme felsefesini ve karar alma prensiplerini tanımlar.

Engineering Charter, proje boyunca alınacak teknik ve ürün kararlarının değerlendirilmesinde temel referans olarak kullanılacaktır.

Bu belge bir uygulama detay dokümanı değildir. Amacı; ekip büyüklüğünden bağımsız olarak projenin hangi prensiplere göre geliştirileceğini netleştirmektir.

Ana hedef:

> Kullanıcı değerini merkeze alan, sade, sürdürülebilir, güvenilir ve uzun vadede geliştirilebilir bir mobil uygulama geliştirmek.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

* Proje geliştirme felsefesi
* Temel mühendislik prensipleri
* Ürün geliştirme prensipleri
* Teknik karar alma yaklaşımı
* Architecture Freeze politikası
* ADR kullanım kuralları
* AI destekli geliştirme yaklaşımı
* Kalite standartları

Bu belge aşağıdaki konuları kapsamaz:

* Flutter proje mimarisinin detayları
* Klasör yapısı
* Veri modelleri
* Hive kullanım detayları
* Riverpod kullanım standartları
* Reklam entegrasyon detayları
* Test stratejisi
* Sprint planları
* Yayın süreçleri

Bu konular ilgili Sprint 0 belgelerinde tanımlanacaktır.

---

# Temel Kararlar

| Konu                       | Karar                                                         |
| -------------------------- | ------------------------------------------------------------- |
| Platform                   | Android öncelikli mobil uygulama                              |
| Framework                  | Flutter Stable                                                |
| Programlama Dili           | Dart 3+                                                       |
| Tasarım Sistemi            | Material 3                                                    |
| Mimari Yaklaşım            | Feature-First Architecture + Hafifletilmiş Clean Architecture |
| State Management           | Riverpod                                                      |
| Yerel Veri Saklama         | Hive                                                          |
| Navigation                 | GoRouter                                                      |
| Gelir Modeli               | Google Mobile Ads                                             |
| Çalışma Modeli             | Offline First                                                 |
| Geliştirme Yaklaşımı       | KISS, YAGNI, SOLID dengesi                                    |
| Mimari Değişiklik Yönetimi | ADR zorunluluğu                                               |

---

# Proje Felsefesi

## User First

Bu projenin temel önceliği kullanıcı deneyimidir.

Teknik kararlar yalnızca geliştirici kolaylığı açısından değil, kullanıcının uygulama içerisindeki deneyimi açısından değerlendirilir.

Kullanıcı:

* hızlı,
* anlaşılır,
* güvenilir,
* gereksiz karmaşıklık içermeyen

bir deneyim yaşamalıdır.

---

## Product First

Kod kalitesi önemlidir ancak ürün hedeflerinden bağımsız değildir.

Her teknik karar şu soruyla değerlendirilir:

> "Bu karar kullanıcıya veya ürünün sürdürülebilirliğine gerçek bir değer sağlıyor mu?"

Gereksiz mühendislik, ürün geliştirme hızını düşüren bir risk olarak kabul edilir.

---

## Offline First

Uygulama temel çalışma prensibi olarak internet bağlantısına bağımlı olmayacaktır.

Kullanıcının oluşturduğu veriler öncelikli olarak cihaz üzerinde güvenli şekilde yönetilecektir.

Online servis veya harici bağımlılık gerektiren özellikler ürün gereksinimi oluşmadıkça uygulanmayacaktır.

---

## Simplicity First

Basitlik bu projenin temel mühendislik yaklaşımıdır.

Hedef:

> En karmaşık sistemi oluşturmak değil, ihtiyacı karşılayan en sade doğru sistemi oluşturmaktır.

Bu nedenle:

* Gereksiz abstraction oluşturulmaz.
* Gelecekte kullanılabilir düşüncesiyle gereksiz yapı kurulmaz.
* Kod okunabilirliği karmaşık tasarım tercihlerinden üstün tutulur.

---

## Maintainability

Proje yalnızca bugün çalışması için değil, gelecekte geliştirilebilir olması için tasarlanır.

Sürdürülebilirlik için:

* Açık kararlar alınır.
* Önemli değişiklikler kayıt altına alınır.
* Teknik borç kontrol altında tutulur.
* Kod ve dokümantasyon birlikte ilerletilir.

---

# Engineering Principles

## KISS (Keep It Simple)

Çözüm mümkün olan en sade şekilde tasarlanmalıdır.

Bu projede gereksiz karmaşıklık teknik kalite olarak kabul edilmez.

Uygulama prensipleri:

* Basit kod tercih edilir.
* Gereksiz katman eklenmez.
* Abstraction yalnızca gerçek ihtiyaç olduğunda oluşturulur.

Kaçınılacak yaklaşımlar:

* Sırf mimari olarak daha profesyonel görünmek için yapı oluşturmak.
* Küçük problemleri büyük sistemlerle çözmek.

---

## YAGNI (You Aren't Gonna Need It)

Henüz ihtiyaç duyulmayan özellik veya altyapılar önceden geliştirilmez.

Gelecekte gerekli olabilir düşüncesi tek başına geliştirme sebebi değildir.

Yeni yapı eklenmesi için:

* gerçek ihtiyaç,
* mevcut problem,
* ölçülebilir fayda

olmalıdır.

---

## DRY (Don't Repeat Yourself)

Aynı bilgi veya davranış gereksiz şekilde tekrar edilmemelidir.

Ancak DRY uygulanırken aşırı soyutlama yapılmaz.

Tercih:

> Anlamlı tekrarları azaltmak, yapay soyutlamalardan kaçınmak.

---

## SOLID (Need-Based Application)

SOLID prensipleri proje içerisinde uygulanacaktır ancak zorunlu bir şablon olarak kullanılmayacaktır.

Amaç:

* sorumlulukların net ayrılması,
* değişikliğin kolaylaştırılması,
* test edilebilirliğin korunmasıdır.

SOLID uygulanırken KISS ve YAGNI prensipleri dengede tutulur.

---

## Composition Over Inheritance

Kod tasarımında kalıtım yerine bileşen tabanlı yaklaşım tercih edilir.

Özellikle Flutter geliştirmesinde:

* widget composition,
* küçük yeniden kullanılabilir parçalar,
* açık sorumluluk ayrımı

önceliklidir.

---

## Readability Over Cleverness

Kodun kolay anlaşılması, kısa veya akıllı görünmesinden daha önemlidir.

Tercih edilen kod:

* açık,
* tahmin edilebilir,
* kolay bakım yapılabilir

olmalıdır.

---

## Performance By Design

Performans sonradan düzeltilecek bir konu olarak görülmez.

Başlangıçtan itibaren:

* gereksiz rebuildlerden kaçınılır,
* gereksiz disk erişimi yapılmaz,
* kullanıcı deneyimini etkileyen gecikmeler önlenir.

---

## Testability

Kod yapısı test edilebilir olacak şekilde tasarlanır.

Test edilebilirlik:

* sorumlulukların ayrılması,
* bağımlılıkların kontrol edilmesi,
* temiz veri akışı

ile desteklenir.

---

## Maintainability

Kodun gelecekte başka geliştiriciler tarafından anlaşılabilir olması hedeflenir.

Bakım kolaylığı için:

* tutarlı isimlendirme,
* açık yapı,
* güncel dokümantasyon

korunur.

---

# Product Principles

## Kullanıcı Deneyimi Önceliği

Ürün kararlarında öncelik sırası:

1. Kullanıcı değeri
2. Güvenilirlik
3. Performans
4. Bakım kolaylığı
5. Gelir modeli

olarak belirlenmiştir.

---

## Reliability

Uygulama beklenmeyen durumlarda güvenilir davranmalıdır.

Öncelikler:

* Veri kaybını önlemek
* Hataları kontrollü yönetmek
* Kullanıcıyı belirsizlik içinde bırakmamak

---

## Privacy

Kullanıcı gizliliği temel prensiptir.

Yaklaşım:

* Gereksiz veri toplanmaz.
* Kullanıcı verileri üçüncü taraflarla paylaşılmaz.
* Gereksiz izin talep edilmez.

---

## Monetization Never Comes First

Reklam ve gelir modeli ürünün sürdürülebilirliği için kullanılacaktır.

Ancak:

> Monetization hiçbir zaman kullanıcı deneyiminin önüne geçmez.

Reklam gösterimleri:

* kullanıcı akışını bozmayacak,
* rahatsız edici olmayacak,
* uygulama değerini azaltmayacak

şekilde uygulanır.

---

# Decision Making Framework

Projede alınacak kararlar aşağıdaki sıraya göre değerlendirilir:

| Öncelik | Kriter                     |
| ------- | -------------------------- |
| 1       | Kullanıcı değeri           |
| 2       | Güvenilirlik               |
| 3       | Veri güvenliği ve gizlilik |
| 4       | Performans                 |
| 5       | Bakım kolaylığı            |
| 6       | Kod okunabilirliği         |
| 7       | Gelir modeli               |

Bir karar teknik olarak başarılı görünse bile kullanıcı değerini azaltıyorsa tercih edilmez.

---

# Architecture Freeze Policy

Architecture Freeze v1.0 kapsamında aşağıdaki kararlar sabit kabul edilir:

* Flutter Stable kullanımı
* Dart 3+ kullanımı
* Feature-First Architecture
* Hafifletilmiş Clean Architecture
* Repository Pattern
* Riverpod kullanımı
* Hive offline storage
* GoRouter navigation
* Material 3 tasarım sistemi

Bu kararlar Sprint 1 ve sonrası geliştirmelerde temel referans olacaktır.

Mimari değişiklik ancak:

1. Gerçek teknik problem oluşması,
2. Alternatif çözümün açık fayda sağlaması,
3. ADR hazırlanması,
4. Değişikliğin değerlendirilmesi

sonrasında yapılabilir.

---

# ADR Policy

Architecture Decision Record (ADR), önemli teknik kararların kayıt altına alınması için kullanılır.

ADR oluşturulması gereken durumlar:

* Mimari değişiklikler
* Yeni teknoloji ekleme
* Kritik paket değişiklikleri
* Veri stratejisi değişiklikleri
* Büyük tasarım kararları

ADR içeriği:

* Problem
* Alternatifler
* Seçilen karar
* Gerekçe
* Sonuçlar
* Etkilenen alanlar

Amaç:

Geçmiş kararların neden alındığını korumaktır.

---

# AI Collaboration Policy

AI araçları geliştirme sürecinde yardımcı araç olarak kullanılacaktır.

AI kullanım alanları:

* Teknik araştırma
* Kod inceleme
* Refactoring önerileri
* Dokümantasyon desteği
* Hata analizi

Ancak:

* Nihai teknik karar proje sahibine aittir.
* Üretilen kod gözden geçirilmeden kullanılmaz.
* Mimari kararlar otomatik olarak kabul edilmez.

AI, geliştiricinin yerine karar veren değil, geliştirme kalitesini artıran yardımcı araçtır.

---

# Quality Standards

Bir geliştirme çıktısı tamamlanmış kabul edilmeden önce:

* Kod formatlanmış olmalıdır.
* Statik analiz temiz olmalıdır.
* Null Safety standartlarına uygun olmalıdır.
* Mevcut mimari prensiplere uyum göstermelidir.
* Dokümantasyon gerekiyorsa güncellenmelidir.

Kalite yalnızca çalışan kod ile ölçülmez.

Kalite:

> Çalışan, anlaşılır, sürdürülebilir ve geliştirilebilir kod üretmektir.

---

# İlgili Belgeler

* PRD.md
* ARCHITECTURE.md
* DATA_STRATEGY.md
* STATE_MANAGEMENT.md
* MONETIZATION.md
* CODING_STANDARDS.md

---

# Revision History

| Versiyon | Tarih      | Açıklama                      |
| -------- | ---------- | ----------------------------- |
| 1.0.0    | 2026-07-13 | İlk Review sürümü oluşturuldu |

---

# Yönetici Özeti

ENGINEERING_CHARTER.md, Çeyiz Listem & Bütçe Takibim projesinin temel geliştirme anayasasıdır.

Bu belge:

* ürün önceliklerini,
* mühendislik prensiplerini,
* karar alma yaklaşımını,
* mimari değişiklik politikasını,
* kalite anlayışını

tanımlar.

---

# Alınan Kararlar

* Kullanıcı deneyimi gelir modelinden önce gelir.
* Basitlik ve sürdürülebilirlik temel mühendislik hedefidir.
* Mimari kararlar ADR olmadan değiştirilemez.
* AI destekli geliştirme kontrollü şekilde kullanılacaktır.
* Dokümantasyon ve kod birlikte ilerleyecektir.

---

# Açık Sorular

Bulunmamaktadır.

---

# Gelecek Revizyonlar

Bu belge aşağıdaki durumlarda güncellenebilir:

* Yeni mühendislik prensibi eklenmesi
* Proje yönünün değişmesi
* Architecture Freeze kararlarının ADR ile değiştirilmesi

---

# Etkilenen Belgeler

* ARCHITECTURE.md
* CODING_STANDARDS.md
* MONETIZATION.md
* PRD.md

---

**Durum: Review v1.0.0**
