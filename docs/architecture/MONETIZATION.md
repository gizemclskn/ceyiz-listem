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