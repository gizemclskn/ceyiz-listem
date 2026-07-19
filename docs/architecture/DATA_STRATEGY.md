# DATA_STRATEGY.md

## Metadata

| Alan | Değer |
|------|--------|
| **Belge Adı** | Data Strategy |
| **Belge Kimliği** | DATA-001 |
| **Sürüm** | 1.0.0 |
| **Durum** | Review |
| **Belge Sahibi** | Proje Sahibi |
| **Hazırlayan** | Proje Sahibi |
| **Oluşturulma Tarihi** | 2026-07-14 |
| **Son Güncelleme Tarihi** | 2026-07-14 |
| **İlgili Belgeler** | ENGINEERING_CHARTER.md, PRD.md, ARCHITECTURE.md |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** uygulamasının veri yönetimi yaklaşımını tanımlar.

Amacı; uygulama boyunca verinin nasıl değerlendirileceğini, yaşam döngüsünü, sahipliğini, bütünlüğünü ve gizliliğini belirleyen standartları ortaya koymaktır.

Bu belge veri modellerini veya teknik implementasyonu açıklamaz. Uygulama genelinde uygulanacak veri yönetimi prensiplerini tanımlar.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

- Veri yönetimi yaklaşımı
- Veri sahipliği
- Veri yaşam döngüsü
- Veri sınıflandırması
- Yerel veri saklama yaklaşımı
- Offline çalışma prensipleri
- Veri bütünlüğü
- Veri doğrulama
- Gizlilik ilkeleri
- Performans odaklı veri yönetimi

Bu belge aşağıdaki konuları kapsamaz:

- Veri modeli tasarımları
- Hive Box yapıları
- Adapter tanımları
- Entity yapıları
- Repository implementasyonları
- Migration detayları
- Kod seviyesindeki veri erişimi

Bu konular ilgili teknik dokümanlarda ele alınacaktır.

---

# Data Strategy Vision

Uygulamanın veri stratejisi, kullanıcı verisinin güvenli, tutarlı ve tamamen cihaz üzerinde yönetilmesini hedefler.

Temel yaklaşım **Offline First** prensibidir. Kullanıcının temel işlevleri yerine getirebilmesi için sürekli internet bağlantısına ihtiyaç duyulmamalıdır.

Veri yönetimindeki temel hedefler şunlardır:

- Kullanıcı verisinin sahipliğini kullanıcıda bırakmak
- Ağ bağımlılığını en aza indirmek
- Basit ve sürdürülebilir veri yönetimi sağlamak
- Veri bütünlüğünü korumak
- Performansı veri mimarisinin doğal bir sonucu hâline getirmek

---

# Data Principles

Projede uygulanacak temel veri prensipleri aşağıdaki tabloda özetlenmiştir.

| Prensip | Açıklama |
|---------|----------|
| Offline First | Temel işlevler internet bağlantısından bağımsız çalışmalıdır. |
| Local Ownership | Kullanıcı verisi cihaz üzerinde tutulur. |
| Single Source of Truth | Aynı veri yalnızca tek mantıksal kaynaktan yönetilir. |
| Data Integrity | Tutarsız veri oluşmasına izin verilmez. |
| Simplicity | Gereksiz veri katmanlarından kaçınılır. |
| Predictability | Veri davranışı her zaman öngörülebilir olmalıdır. |
| Privacy by Design | Veri gizliliği tasarımın temel parçasıdır. |
| Performance by Design | Veri erişimi performans odaklı planlanır. |

---

# Data Ownership

Uygulama içerisinde oluşturulan tüm kullanıcı verileri kullanıcıya aittir.

Uygulama;

- kullanıcı verisini sahiplenmez,
- merkezi sunucuya aktarmayı hedeflemez,
- kullanıcı adına veri üretmez.

Veri sahipliği yaklaşımı aşağıdaki prensiplere dayanır:

- Kullanıcı tarafından oluşturulan veri yalnızca kullanıcı adına saklanır.
- Kullanıcı verileri uygulamanın temel varlığıdır.
- Kullanıcı dilediğinde verilerini silebilmelidir.
- Veri üzerinde yapılan tüm işlemler kullanıcı kontrolünde gerçekleşmelidir.

---

# Data Lifecycle

Her veri aşağıdaki yaşam döngüsünü takip eder.

```text
Oluşturma
      │
      ▼
Doğrulama
      │
      ▼
Yerel Saklama
      │
      ▼
Güncelleme
      │
      ▼
Kullanım
      │
      ▼
Arşivleme / Silme
```

Veri yaşam döngüsü boyunca;

- bütünlük korunmalı,
- gereksiz veri çoğaltılmamalı,
- eski kayıtlar kontrollü şekilde kaldırılmalıdır.

---

# Data Classification

Uygulama verileri işlevsel amaçlarına göre sınıflandırılır.

| Veri Türü | Açıklama |
|-----------|----------|
| Kullanıcı Verisi | Liste, ürün ve bütçe bilgileri |
| Uygulama Yapılandırması | Tema ve uygulama tercihleri |
| Geçici Veri | Oturum sırasında oluşturulan kısa ömürlü bilgiler |
| Sistem Verisi | Uygulamanın çalışmasını destekleyen dahili bilgiler |

Bu sınıflandırma yalnızca veri yönetim yaklaşımını tanımlar. Fiziksel depolama yapısını belirlemez.

---

# Local Storage Strategy

Uygulama verilerinin kalıcı saklama yöntemi tamamen yerel depolamaya dayanır.

Temel ilkeler:

- Kullanıcı verisi cihaz üzerinde saklanır.
- İnternet bağlantısı temel kullanım için zorunlu değildir.
- Yerel depolama uygulamanın ana veri kaynağıdır.
- Aynı verinin gereksiz kopyaları oluşturulmaz.
- Veri erişimi mümkün olduğunca hızlı tutulur.

Bu yaklaşım, kullanıcı deneyimini ağ koşullarından bağımsız hâle getirir.

---

# Offline Data Strategy

Offline çalışma, uygulamanın temel tasarım kararlarından biridir.

Bu kapsamda;

- temel işlevler çevrimdışı kullanılabilir,
- kullanıcı verisi internet bağlantısından bağımsız yönetilir,
- bağlantı kesintileri uygulamanın kullanılabilirliğini etkilemez.

İnternet bağlantısı yalnızca gerekli üçüncü taraf servisleri (örneğin reklam gösterimi) için kullanılabilir.

---

# Data Integrity

Veri bütünlüğü uygulamanın güvenilirliği açısından kritik öneme sahiptir.

Bu nedenle;

- eksik kayıt oluşmamalıdır,
- mantıksal tutarsızlıklara izin verilmemelidir,
- ilişkili bilgiler birlikte güncellenmelidir,
- silme işlemleri kontrollü gerçekleştirilmelidir.

Veri bütünlüğü, uygulama katmanlarının ortak sorumluluğudur.

---

# Data Consistency

Kullanıcı aynı işlemi aynı koşullarda gerçekleştirdiğinde her zaman aynı sonucu almalıdır.

Veri tutarlılığı için aşağıdaki kurallar uygulanır:

- Aynı bilgi farklı yerlerde farklı değerlerle tutulmaz.
- Tek bir doğruluk kaynağı yaklaşımı korunur.
- Güncelleme işlemleri deterministik olmalıdır.
- Görüntülenen veri ile saklanan veri uyumlu olmalıdır.

---

# Data Validation

Veri doğrulama, yalnızca kullanıcı girişinde değil veri yaşam döngüsünün tamamında uygulanmalıdır.

Doğrulama prensipleri:

- Geçersiz veri kaydedilmemelidir.
- Zorunlu alanlar kontrol edilmelidir.
- Mantıksal kurallar korunmalıdır.
- Kullanıcı hataları mümkün olduğunca erken tespit edilmelidir.

Doğrulama kurallarının teknik implementasyonu ilgili katmanlarda gerçekleştirilecektir.

---

# Backup & Recovery Considerations

İlk sürüm kapsamında uygulama otomatik yedekleme veya bulut senkronizasyonu sağlamaz.

Bununla birlikte veri stratejisi gelecekte aşağıdaki geliştirmeleri destekleyecek şekilde tasarlanacaktır:

- kullanıcı kontrollü dışa aktarma,
- kullanıcı kontrollü içe aktarma,
- yerel yedekleme seçenekleri.

Bu özellikler mevcut sürüm kapsamı dışında değerlendirilmektedir.

---

# Privacy Principles

Veri gizliliği ürün geliştirme sürecinin temel ilkelerinden biridir.

Bu doğrultuda;

- gereksiz kişisel veri toplanmaz,
- kullanıcı hesabı zorunlu değildir,
- kullanıcı davranışı takip edilmez,
- kullanıcı verisi üçüncü taraflarla paylaşılmaz,
- yalnızca uygulamanın çalışması için gerekli minimum veri işlenir.

Bu yaklaşım, ENGINEERING_CHARTER.md belgesinde tanımlanan **User First** ve **Privacy First** ilkeleriyle uyumludur.

---

# Performance Considerations

Veri yönetimi performansı doğrudan etkileyen bir bileşendir.

Bu nedenle aşağıdaki prensipler benimsenmiştir:

- Gereksiz veri tekrarından kaçınılacaktır.
- Veri erişimi mümkün olduğunca düşük maliyetli olacaktır.
- Sık kullanılan verilere hızlı erişim sağlanacaktır.
- Gereksiz disk işlemleri azaltılacaktır.
- Büyük veri kümeleri ölçeklenebilir şekilde yönetilecektir.

Performans optimizasyonu sonradan eklenen bir süreç değil, veri stratejisinin doğal bir parçasıdır.

---

# Data Constraints

Sprint 0 kapsamında aşağıdaki veri kısıtları kabul edilmiştir.

| Konu | Karar |
|------|--------|
| Veri Kaynağı | Yerel depolama |
| Çalışma Modeli | Offline First |
| Sunucu Bağımlılığı | Yok |
| Kullanıcı Hesabı | Yok |
| Bulut Senkronizasyonu | MVP dışında |
| Çoklu Cihaz Senkronizasyonu | MVP dışında |
| Merkezi Veri Yönetimi | Kullanılmayacak |

Bu kısıtlar Architecture Freeze v1.0 kapsamında değerlendirilir ve yalnızca yeni bir ADR ile değiştirilebilir.

---

# Related Documents

- ENGINEERING_CHARTER.md
- PRD.md
- ARCHITECTURE.md
- STATE_MANAGEMENT.md
- MONETIZATION.md
- CODING_STANDARDS.md

---

# Revision History

| Sürüm | Tarih | Açıklama |
|--------|--------|----------|
| 1.0.0 | 2026-07-14 | İlk Review sürümü oluşturuldu. |