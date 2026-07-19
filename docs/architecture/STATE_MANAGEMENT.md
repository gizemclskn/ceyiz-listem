# STATE_MANAGEMENT.md

## Metadata

| Alan | Değer |
|------|--------|
| **Belge Adı** | State Management |
| **Belge Kimliği** | STATE-001 |
| **Sürüm** | 1.0.0 |
| **Durum** | Review |
| **Belge Sahibi** | Proje Sahibi |
| **Hazırlayan** | Proje Sahibi |
| **Oluşturulma Tarihi** | 2026-07-14 |
| **Son Güncelleme Tarihi** | 2026-07-14 |
| **İlgili Belgeler** | ENGINEERING_CHARTER.md, PRD.md, ARCHITECTURE.md, DATA_STRATEGY.md |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** uygulamasında kullanılacak durum (state) yönetimi yaklaşımını tanımlar.

Amacı; uygulama genelinde durumun nasıl yönetileceğini, sorumlulukların nasıl ayrılacağını ve kullanıcı arayüzü ile iş mantığı arasındaki ilişkinin hangi prensiplere göre kurulacağını standartlaştırmaktır.

Bu belge teknik implementasyonu değil, mimari yaklaşımı tanımlar.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

- Durum yönetimi yaklaşımı
- State yaşam döngüsü
- State sahipliği
- Yerel ve paylaşılan durum ayrımı
- İş mantığının ayrıştırılması
- Provider kullanım stratejisi
- Bağımlılık yönetimi
- UI ile state etkileşimi
- Hata durumlarının yönetimi
- Performans odaklı state yönetimi

Bu belge aşağıdaki konuları kapsamaz:

- Provider implementasyonları
- Riverpod API kullanımı
- Kod örnekleri
- Widget implementasyonları
- Repository detayları
- Veri modeli tasarımları

---

# State Management Vision

Uygulamanın durum yönetimi yaklaşımı; **basit, öngörülebilir, sürdürülebilir ve test edilebilir** bir yapı oluşturmayı hedefler.

State yönetimi;

- kullanıcı arayüzünü iş mantığından ayırmalı,
- veri akışını anlaşılır hâle getirmeli,
- gereksiz bağımlılık oluşturmamalı,
- büyüyen proje yapısını desteklemelidir.

Bu yaklaşım ENGINEERING_CHARTER.md belgesinde tanımlanan **Simplicity First**, **Maintainability** ve **Performance by Design** ilkeleriyle uyumludur.

---

# State Principles

Projede uygulanacak temel state yönetim prensipleri aşağıdaki tabloda özetlenmiştir.

| Prensip | Açıklama |
|---------|----------|
| Single Source of Truth | Her state tek bir mantıksal kaynaktan yönetilir. |
| Separation of Concerns | UI, iş mantığı ve veri erişimi birbirinden ayrılır. |
| Predictable State | Aynı işlem aynı state değişimini üretmelidir. |
| Immutable Thinking | State değişiklikleri kontrollü ve öngörülebilir olmalıdır. |
| Minimal State | Gereksiz state tutulmaz. |
| Scoped State | Her state yalnızca ihtiyaç duyduğu kapsamda yaşar. |
| Testability | State yönetimi kolay doğrulanabilir olmalıdır. |
| Readability | Karmaşık state akışlarından kaçınılmalıdır. |

---

# State Ownership

Her state açık bir sahipliğe sahip olmalıdır.

State'in sahibi;

- state'i oluşturan,
- güncelleyen,
- yaşam döngüsünü yöneten
bileşendir.

Bir state'in birden fazla bileşen tarafından doğrudan değiştirilmesine izin verilmez.

Bu yaklaşım;

- veri tutarlılığını artırır,
- hata olasılığını azaltır,
- bakım maliyetini düşürür.

---

# State Lifecycle

Her state aşağıdaki yaşam döngüsünü izler.

```text
Oluşturma
      │
      ▼
İlk Değer
      │
      ▼
Kullanım
      │
      ▼
Güncelleme
      │
      ▼
Yeniden Bildirim
      │
      ▼
Temizlenme
```

State yaşam döngüsü boyunca;

- gereksiz yeniden oluşturmalardan kaçınılmalı,
- yaşam süresi ihtiyaç kadar olmalı,
- kullanılmayan state zamanında kaldırılmalıdır.

---

# Local State

Yerel state yalnızca ilgili ekran veya bileşen tarafından kullanılan kısa ömürlü durumlardır.

Örnek kullanım alanları:

- form girişleri,
- geçici seçimler,
- açılır menü durumu,
- filtre seçenekleri,
- kullanıcı etkileşimleri.

Yerel state mümkün olduğunca dar kapsamda tutulmalıdır.

Paylaşılmayan bilgiler global duruma taşınmamalıdır.

---

# Shared State

Paylaşılan state uygulamanın birden fazla ekranı veya özelliği tarafından kullanılan verilerdir.

Paylaşılan state;

- tek kaynaktan yönetilmeli,
- tutarlı olmalı,
- yaşam süresi kontrollü olmalıdır.

Yalnızca gerçekten paylaşılması gereken bilgiler ortak state olarak yönetilecektir.

Bu yaklaşım YAGNI prensibiyle uyumludur.

---

# Business Logic Separation

İş mantığı kullanıcı arayüzünün bir parçası değildir.

Bu nedenle;

- UI yalnızca görüntüleme ve kullanıcı etkileşiminden sorumludur.
- İş kuralları bağımsız olarak yönetilir.
- Veri erişimi doğrudan kullanıcı arayüzü tarafından gerçekleştirilmez.
- UI katmanı uygulama kurallarını içermez.

Bu ayrım;

- bakım kolaylığı,
- test edilebilirlik,
- yeniden kullanılabilirlik
sağlar.

---

# Provider Strategy

Provider yapıları uygulamanın bağımlılık yönetimi ve state erişimi için kullanılacaktır.

Provider kullanımında aşağıdaki prensipler uygulanacaktır:

- Her provider tek bir sorumluluğa sahip olmalıdır.
- Gereksiz provider zincirlerinden kaçınılmalıdır.
- Aynı amaç için birden fazla provider oluşturulmamalıdır.
- Provider kapsamı mümkün olduğunca dar tutulmalıdır.
- Yaşam döngüsü ihtiyaca göre belirlenmelidir.

Provider'lar uygulama mimarisini karmaşıklaştıracak şekilde kullanılmayacaktır.

---

# Dependency Management

State katmanındaki bağımlılıklar tek yönlü olmalıdır.

Temel kurallar:

- UI, iş mantığına bağımlıdır.
- İş mantığı veri katmanına bağımlıdır.
- Alt katmanlar üst katmanlara bağımlı olamaz.
- Döngüsel bağımlılıklar oluşturulmaz.
- Bağımlılıklar açık ve yönetilebilir olmalıdır.

Bu yaklaşım ARCHITECTURE.md belgesinde tanımlanan katman kurallarıyla uyumludur.

---

# UI Interaction Principles

Kullanıcı arayüzü state değişikliklerini tetikleyebilir ancak state'in nasıl yönetileceğine karar vermez.

UI;

- kullanıcı olaylarını iletir,
- state değişikliklerini gözlemler,
- güncel durumu gösterir.

İş kurallarının kullanıcı arayüzüne taşınmasına izin verilmez.

Bu yaklaşım okunabilirliği ve yeniden kullanılabilirliği artırır.

---

# Error State Handling

Hata durumları state yönetiminin doğal bir parçasıdır.

Her hata;

- öngörülebilir,
- yönetilebilir,
- kullanıcıya uygun şekilde bildirilebilir
olmalıdır.

Hata durumları;

- uygulamanın çalışmasını durdurmamalı,
- kullanıcı deneyimini mümkün olduğunca korumalı,
- gerektiğinde yeniden denemeye izin vermelidir.

Teknik hata ayrıntıları kullanıcıya doğrudan gösterilmez.

---

# Performance Considerations

State yönetimi performansı doğrudan etkiler.

Bu nedenle aşağıdaki prensipler uygulanacaktır:

- Gereksiz yeniden oluşturmalardan kaçınılacaktır.
- Gereksiz state güncellemeleri yapılmayacaktır.
- Dar kapsamlı state tercih edilecektir.
- Büyük veri değişimlerinde yalnızca gerekli bölümler güncellenecektir.
- Kullanılmayan state yaşam döngüsü sonlandırılacaktır.

Amaç en fazla optimizasyon değil, sürdürülebilir performanstır.

---

# State Constraints

Sprint 0 kapsamında aşağıdaki state yönetim kararları kabul edilmiştir.

| Konu | Karar |
|------|--------|
| State Yönetimi | Riverpod |
| Durum Yaklaşımı | Tek yönlü veri akışı |
| İş Mantığı | UI'dan ayrılmış |
| Yerel State | Ekran seviyesinde |
| Paylaşılan State | Gerektiğinde ortak yönetim |
| Provider Kullanımı | Tek sorumluluk prensibi |
| Kod Seviyesi Kurallar | CODING_STANDARDS.md belgesinde tanımlanacaktır |

Bu kararlar Architecture Freeze v1.0 kapsamındadır ve yalnızca yeni bir ADR ile değiştirilebilir.

---

# Related Documents

- ENGINEERING_CHARTER.md
- PRD.md
- ARCHITECTURE.md
- DATA_STRATEGY.md
- MONETIZATION.md
- CODING_STANDARDS.md

---

# Revision History

| Sürüm | Tarih | Açıklama |
|--------|--------|----------|
| 1.0.0 | 2026-07-14 | İlk Review sürümü oluşturuldu. |
```
```````markdown
# MONETIZATION.md

## Metadata

| Alan | Değer |
|------|--------|
| **Belge Adı** | Monetization Strategy |
| **Belge Kimliği** | MON-001 |
| **Sürüm** | 1.0.0 |
| **Durum** | Review |
| **Belge Sahibi** | Proje Sahibi |
| **Hazırlayan** | Proje Sahibi |
| **Oluşturulma Tarihi** | 2026-07-14 |
| **Son Güncelleme Tarihi** | 2026-07-14 |
| **İlgili Belgeler** | ENGINEERING_CHARTER.md, PRD.md, ARCHITECTURE.md |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** uygulamasının gelir elde etme yaklaşımını tanımlar.

Amacı; reklam kullanımına ilişkin temel prensipleri, kullanıcı deneyimini koruyan gelir modelini ve uygulama boyunca izlenecek para kazanma politikalarını standartlaştırmaktır.

Bu belge reklam entegrasyonunu veya teknik implementasyonu açıklamaz. Gelir modelinin ürün ve mühendislik açısından uygulanacak kurallarını tanımlar.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

- Gelir modeli yaklaşımı
- Reklam kullanım prensipleri
- Reklam gösterim politikası
- Kullanıcı deneyimi kuralları
- Reklam sıklığı prensipleri
- Gizlilik yaklaşımı
- Google Play uyumluluğu
- Performans odaklı reklam yönetimi

Bu belge aşağıdaki konuları kapsamaz:

- Reklam SDK entegrasyonu
- Reklam kodları
- Reklam birim kimlikleri
- Teknik implementasyon
- UI yerleşim tasarımları
- Google Mobile Ads API kullanımı

Bu konular ilgili teknik dokümanlarda ele alınacaktır.

---

# Monetization Vision

Gelir modeli, uygulamanın sürdürülebilir gelişimini destekleyen bir araçtır; ürünün temel amacı değildir.

Para kazanma yaklaşımı aşağıdaki hedeflere dayanır:

- Uygulamanın ücretsiz kullanılabilmesini sağlamak.
- Kullanıcı deneyimini koruyarak sürdürülebilir gelir elde etmek.
- Reklam gösterimini doğal kullanım akışına entegre etmek.
- Kullanıcının uygulamaya olan güvenini zedelememek.
- Reklam gelirini ürün kalitesinin önüne koymamak.

Temel ilke:

> **Monetization hiçbir zaman kullanıcı deneyiminin önüne geçmez.**

Bu ilke ENGINEERING_CHARTER.md belgesinde tanımlanan **User First** yaklaşımının doğrudan bir uzantısıdır.

---

# Revenue Principles

Gelir modeli aşağıdaki temel prensiplere göre yönetilecektir.

| Prensip | Açıklama |
|---------|----------|
| User First | Gelir modeli kullanıcı deneyimini olumsuz etkilemez. |
| Value Before Revenue | Önce kullanıcıya değer sunulur, ardından gelir modeli uygulanır. |
| Fair Monetization | Reklamlar adil ve ölçülü şekilde gösterilir. |
| Non-Intrusive | Reklamlar uygulamanın kullanımını engellemez. |
| Sustainable | Gelir modeli uzun vadeli sürdürülebilirliği hedefler. |
| Transparency | Reklam gösterimleri kullanıcıyı yanıltmayacak şekilde uygulanır. |

---

# Advertisement Principles

Reklamlar ürün deneyiminin doğal bir parçası olacak şekilde kullanılacaktır.

Uygulama aşağıdaki reklam türlerini destekler:

| Reklam Türü | Kullanım Amacı |
|-------------|----------------|
| Banner | Pasif gelir sağlamak |
| Interstitial | Belirli kullanım eşiğinde kontrollü gösterim |
| Rewarded | Kullanıcının isteğe bağlı olarak ek içerik veya özellik kazanması |

Her reklam türü yalnızca uygun kullanım senaryolarında gösterilecektir.

Reklam gösterimi hiçbir zaman kullanıcıyı zorlayıcı bir mekanizmaya dönüşmeyecektir.

---

# User Experience Policy

Gelir modeli tasarlanırken aşağıdaki kullanıcı deneyimi kuralları uygulanacaktır.

- Reklamlar temel iş akışını kesintiye uğratmamalıdır.
- Reklam yüklenmediğinde kullanıcı bekletilmemelidir.
- Reklam başarısız olduğunda uygulama normal şekilde çalışmaya devam etmelidir.
- Kullanıcı reklam nedeniyle veri kaybı yaşamamalıdır.
- Reklam gösterimi uygulamanın kullanım amacını gölgelememelidir.

Ürün başarısı kısa vadeli reklam gelirinden daha önceliklidir.

---

# Ad Placement Strategy

Reklam yerleşimi, ürün akışına uygun ve öngörülebilir olmalıdır.

Sprint 0 kapsamında belirlenen strateji aşağıdaki gibidir.

| Reklam Türü | Strateji |
|-------------|----------|
| Banner | Sürekli etkileşim gerektirmeyen uygun ekranlarda gösterilir. |
| Interstitial | Kullanıcı etkileşim sayısına bağlı olarak uygun ekran geçişlerinde gösterilir. |
| Rewarded | Tamamen isteğe bağlıdır ve yalnızca belirli bir özelliğin kilidini açmak için kullanılır. |

Yerleşim kararları PRD kapsamındaki kullanıcı deneyimi hedefleriyle uyumlu olacaktır.

---

# Frequency Principles

Reklam sıklığı kullanıcı memnuniyetini koruyacak şekilde yönetilecektir.

Temel kurallar:

- Aynı kullanıcıya kısa aralıklarla tekrar eden reklam gösterilmez.
- Reklam sıklığı kullanım yoğunluğuna göre dengelenir.
- Reklam gösterimi kullanıcı davranışını cezalandıracak şekilde kullanılmaz.
- Ödüllü reklam yalnızca kullanıcının açık isteğiyle başlatılır.
- Reklam sıklığı gerektiğinde yapılandırılabilir olacak şekilde tasarlanır.

Amaç maksimum reklam gösterimi değil, sürdürülebilir kullanıcı memnuniyetidir.

---

# Privacy Considerations

Gelir modeli uygulanırken kullanıcı gizliliği korunacaktır.

Bu kapsamda:

- Gereksiz kişisel veri toplanmaz.
- Reklam dışında ek analiz veya takip mekanizmaları eklenmez.
- Kullanıcı verileri reklam amacıyla saklanmaz.
- Reklam sağlayıcısı dışındaki üçüncü taraflarla veri paylaşılmaz.
- Uygulamanın temel işlevleri kişisel veri toplamaya bağlı değildir.

Bu yaklaşım ENGINEERING_CHARTER.md belgesindeki gizlilik ilkeleriyle uyumludur.

---

# Google Play Compliance

Gelir modeli Google Play politikalarına uygun şekilde uygulanacaktır.

Temel kurallar:

- Yanıltıcı reklam kullanılmaz.
- Yanlış tıklamaya yönlendiren yerleşimler oluşturulmaz.
- Reklam ile uygulama içeriği açık şekilde ayrılır.
- Ödüllü reklamlar yalnızca gönüllü katılımla çalışır.
- Kullanıcı deneyimini bozan agresif reklam politikalarından kaçınılır.

Politika değişiklikleri gerektiğinde yeni bir ADR ile değerlendirilir.

---

# Performance Considerations

Reklam yönetimi uygulamanın performansını olumsuz etkilememelidir.

Bu nedenle:

- Reklam yükleme işlemleri kullanıcı deneyimini geciktirmemelidir.
- Reklam başarısızlıkları uygulama akışını durdurmamalıdır.
- Reklam gösterimi nedeniyle ekran geçişleri yavaşlamamalıdır.
- Reklam kaynaklı gereksiz bellek kullanımı önlenmelidir.
- Gelir modeli performans yerine kullanıcı deneyimini desteklemelidir.

---

# Monetization Constraints

Sprint 0 kapsamında aşağıdaki kararlar kabul edilmiştir.

| Konu | Karar |
|------|--------|
| Gelir Modeli | Reklam tabanlı |
| Banner Reklam | Desteklenir |
| Interstitial Reklam | Desteklenir |
| Rewarded Reklam | Desteklenir |
| Zorunlu Reklam İzleme | Kullanılmaz |
| Ücretli Premium Sürüm | MVP kapsamında yok |
| Kullanıcı Deneyimi Önceliği | Zorunlu |
| Architecture Freeze | Geçerlidir |

Bu kararlar yalnızca yeni bir ADR ile değiştirilebilir.

---

# Related Documents

- ENGINEERING_CHARTER.md
- PRD.md
- ARCHITECTURE.md
- DATA_STRATEGY.md
- STATE_MANAGEMENT.md
- CODING_STANDARDS.md

---

# Revision History

| Sürüm | Tarih | Açıklama |
|--------|--------|----------|
| 1.0.0 | 2026-07-14 | İlk Review sürümü oluşturuldu. |
```

