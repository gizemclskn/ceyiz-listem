# PRD.md

# Product Requirements Document

## Metadata

| Alan                  | Değer                         |
| --------------------- | ----------------------------- |
| Belge Adı             | Product Requirements Document |
| Belge Kimliği         | PRD-001                       |
| Sürüm                 | 1.0.0                         |
| Durum                 | Review                        |
| Belge Sahibi          | Proje Sahibi                  |
| Hazırlayan            | Proje Sahibi                  |
| Oluşturulma Tarihi    | 2026-07-13                    |
| Son Güncelleme Tarihi | 2026-07-13                    |
| İlgili Belgeler       | ENGINEERING_CHARTER.md        |

---

# 1. Giriş

## 1.1 Belgenin Amacı

Bu belge, **Çeyiz Listem & Bütçe Takibim** mobil uygulamasının ürün hedeflerini, kullanıcı ihtiyaçlarını, kapsamını ve fonksiyonel gereksinimlerini tanımlamak amacıyla hazırlanmıştır.

PRD, ürünün ne yapacağını belirleyen temel referans dokümandır.

Bu belge:

* kullanıcı problemlerini,
* ürün hedeflerini,
* MVP kapsamını,
* kullanıcı beklentilerini,
* başarı kriterlerini

tanımlar.

Uygulamanın teknik olarak nasıl geliştirileceği bu belgenin kapsamı dışındadır.

---

## 1.2 Ürün Tanımı

**Çeyiz Listem & Bütçe Takibim**, kullanıcıların çeyiz hazırlama sürecindeki ürünlerini düzenli şekilde takip edebilmesini sağlayan Android öncelikli bir mobil uygulamadır.

Uygulama temel olarak kullanıcının:

* ihtiyaç listesi oluşturmasını,
* ürünlerini kategorilere ayırmasını,
* satın alma durumunu takip etmesini,
* bütçe kontrolü yapmasını

kolaylaştırmayı hedefler.

Amaç, geleneksel liste yöntemlerinin dağınıklığını azaltarak çeyiz hazırlama sürecini daha kontrollü ve anlaşılır hale getirmektir.

---

## 1.3 Ürün Vizyonu ile İlişkisi

Ürün vizyonu:

> Kullanıcıların çeyiz hazırlama sürecini daha planlı, sade ve güvenilir şekilde yönetmesini sağlayan kolay kullanılabilir bir dijital yardımcı olmak.

Ürün yaklaşımı aşağıdaki prensiplere dayanır:

* Kullanıcı deneyimi önceliklidir.
* Gereksiz karmaşıklık oluşturulmaz.
* Kullanıcı verileri güvenilir şekilde yönetilir.
* Uygulama temel kullanım için internet bağımlılığı olmadan çalışır.
* Özellikler gerçek kullanıcı ihtiyacına göre geliştirilir.

---

## 1.4 Kapsam

Bu PRD aşağıdaki alanları kapsar:

* Ürün hedefleri
* Kullanıcı ihtiyaçları
* MVP özellikleri
* Fonksiyonel gereksinimler
* Kullanıcı akışları
* Ürün başarı kriterleri

Bu PRD aşağıdaki alanları kapsamaz:

* Teknik mimari
* Veri saklama yaklaşımı
* Kodlama standartları
* Reklam entegrasyonu
* Yazılım geliştirme süreçleri

---

# 2. Problem Tanımı

## 2.1 Kullanıcı Problemi

Çeyiz hazırlama süreci uzun süre devam eden, çok sayıda ürün ve kategori içeren planlama gerektiren bir süreçtir.

Kullanıcılar bu süreçte genellikle:

* kağıt listeler,
* telefon notları,
* farklı uygulamalar,
* manuel takip yöntemleri

kullanır.

Bu yöntemler zaman içerisinde:

* ürünlerin unutulmasına,
* satın alma durumlarının karışmasına,
* bütçe kontrolünün zorlaşmasına,
* listenin güncel tutulamamasına

neden olabilir.

---

## 2.2 Mevcut Yöntemlerin Eksikleri

Mevcut yöntemlerde görülen temel problemler:

* Liste yönetiminin dağınık olması
* Kategoriler arasında düzen eksikliği
* Alınan ve alınmayan ürünlerin karışması
* Harcama takibinin zor olması
* Uzun süreçlerde kontrol kaybı yaşanması

---

## 2.3 Uygulamanın Çözdüğü İhtiyaç

Uygulama, kullanıcıya:

* merkezi bir çeyiz listesi,
* kolay kategori yönetimi,
* satın alma takibi,
* bütçe görünürlüğü

sunarak hazırlık sürecini daha düzenli hale getirmeyi amaçlar.

---

# 3. Hedef Kullanıcı

## 3.1 Ana Kullanıcı Profili

Ana kullanıcı grubu:

Çeyiz hazırlığı yapan ve hazırlık sürecindeki ürünlerini düzenli takip etmek isteyen kişiler.

---

## 3.2 Kullanıcı İhtiyaçları

Kullanıcıların temel ihtiyaçları:

* İhtiyaç listesini düzenlemek
* Eksik ürünleri görmek
* Alınan ürünleri takip etmek
* Harcamalarını kontrol etmek
* Hazırlık sürecini planlamak

---

## 3.3 Kullanıcı Beklentileri

Kullanıcılar uygulamadan:

* kolay kullanım,
* hızlı erişim,
* sade arayüz,
* güvenilir veri saklama,
* karmaşık olmayan deneyim

bekler.

---

# 4. Kullanıcı Değer Önerisi

Çeyiz Listem & Bütçe Takibim kullanıcıya şu temel değeri sağlar:

> Çeyiz hazırlama sürecindeki tüm ihtiyaçlarını tek bir yerde düzenleyerek daha kontrollü ve stressiz bir hazırlık deneyimi sunar.

Temel faydalar:

* Dağınık listeleri tek noktada toplama
* Hazırlık sürecini takip edebilme
* Eksikleri kolay fark etme
* Harcamaları daha bilinçli yönetme

---

# 5. MVP Kapsamı

MVP, temel kullanıcı ihtiyacını karşılayacak minimum özellik setini içerir.

---

## 5.1 Kategori Bazlı Liste Yönetimi

**Amaç:**

Çeyiz ürünlerinin düzenli şekilde kategorilere ayrılmasını sağlamak.

**Kullanıcı Değeri:**

Kullanıcı ürünlerini daha kolay bulur ve takip eder.

---

## 5.2 Ürün Yönetimi

**Amaç:**

Kullanıcının çeyiz listesine ürün ekleyebilmesini ve düzenleyebilmesini sağlamak.

**Kullanıcı Değeri:**

Kullanıcı kendi ihtiyaç listesini oluşturabilir.

---

## 5.3 Satın Alma Durumu Takibi

**Amaç:**

Ürünlerin alınıp alınmadığını takip etmek.

**Kullanıcı Değeri:**

Eksik ve tamamlanan ürünler kolayca ayırt edilir.

---

## 5.4 Bütçe Takibi

**Amaç:**

Çeyiz hazırlama sürecindeki harcamaları takip etmek.

**Kullanıcı Değeri:**

Kullanıcı toplam maliyetini kontrol altında tutabilir.

---

## 5.5 Özel Kategori Oluşturma

**Amaç:**

Kullanıcının kendi ihtiyaçlarına göre özel kategori oluşturabilmesini sağlamak.

**Kullanıcı Değeri:**

Standart kategorilerin dışında kişisel ihtiyaçlarını yönetebilir.

---

# 6. MVP Dışı Kapsam

İlk sürümde aşağıdaki özellikler kapsam dışıdır:

| Özellik                       | Neden Kapsam Dışı                                |
| ----------------------------- | ------------------------------------------------ |
| Kullanıcı hesabı              | İlk sürümde kişisel kullanım deneyimi yeterlidir |
| Cloud senkronizasyon          | Offline kullanım önceliklidir                    |
| Çoklu cihaz desteği           | MVP için gerekli değildir                        |
| Sosyal özellikler             | Temel kullanıcı ihtiyacına katkısı düşüktür      |
| Kullanıcılar arası paylaşım   | Karmaşıklık oluşturur                            |
| Online alışveriş entegrasyonu | MVP kapsamını genişletir                         |

---

# 7. Functional Requirements

## FR-001 Kategori Yönetimi

**Gereksinim:**

Kullanıcı kategorileri görüntüleyebilmelidir.

**Açıklama:**

Kullanıcı çeyiz listesini farklı kategoriler altında düzenleyebilmelidir.

**Öncelik:**

High

---

## FR-002 Ürün Ekleme

**Gereksinim:**

Kullanıcı listeye yeni ürün ekleyebilmelidir.

**Açıklama:**

Kullanıcı ihtiyaç duyduğu ürünleri kendi listesine dahil edebilmelidir.

**Öncelik:**

High

---

## FR-003 Ürün Düzenleme

**Gereksinim:**

Kullanıcı mevcut ürün bilgilerini değiştirebilmelidir.

**Açıklama:**

Liste güncel tutulabilmelidir.

**Öncelik:**

Medium

---

## FR-004 Ürün Tamamlama Durumu

**Gereksinim:**

Kullanıcı ürünün satın alınma durumunu değiştirebilmelidir.

**Açıklama:**

Hazırlık ilerlemesi takip edilebilir olmalıdır.

**Öncelik:**

High

---

## FR-005 Bütçe Takibi

**Gereksinim:**

Kullanıcı ürün maliyetlerini takip edebilmelidir.

**Açıklama:**

Toplam harcama görünürlüğü sağlanmalıdır.

**Öncelik:**

High

---

## FR-006 Özel Kategori Oluşturma

**Gereksinim:**

Kullanıcı kendi kategorilerini oluşturabilmelidir.

**Açıklama:**

Kişisel ihtiyaçlara göre liste genişletilebilir.

**Öncelik:**

Medium

---

# 8. Non Functional Requirements

## Performans

* Uygulama hızlı açılmalıdır.
* Temel kullanıcı işlemleri gecikme oluşturmamalıdır.

---

## Kullanılabilirlik

* Kullanıcı temel işlemleri kolayca anlayabilmelidir.
* Öğrenme süresi düşük olmalıdır.

---

## Güvenilirlik

* Kullanıcı verileri korunmalıdır.
* Beklenmeyen durumlarda veri kaybı önlenmelidir.

---

## Offline Çalışma

* Temel özellikler internet bağlantısına bağlı olmamalıdır.

---

## Gizlilik

* Gereksiz kullanıcı verisi toplanmamalıdır.

---

# 9. User Stories

## US-001

Bir kullanıcı olarak çeyiz kategorilerini görmek istiyorum, böylece ihtiyaçlarımı düzenli takip edebilirim.

---

## US-002

Bir kullanıcı olarak ürün eklemek istiyorum, böylece ihtiyaç listemi oluşturabilirim.

---

## US-003

Bir kullanıcı olarak aldığım ürünleri işaretlemek istiyorum, böylece eksiklerimi görebilirim.

---

## US-004

Bir kullanıcı olarak harcamalarımı görmek istiyorum, böylece bütçemi kontrol edebilirim.

---

## US-005

Bir kullanıcı olarak kendi kategorimi oluşturmak istiyorum, böylece özel ihtiyaçlarımı takip edebilirim.

---

# 10. User Flows

## İlk Açılış

1. Kullanıcı uygulamayı açar.
2. Ana ekran görüntülenir.
3. Kullanıcı kategorilere erişir.

---

## Ürün Ekleme

1. Kullanıcı kategori seçer.
2. Ürün ekleme işlemini başlatır.
3. Ürün bilgilerini girer.
4. Liste güncellenir.

---

## Ürün Tamamlama

1. Kullanıcı ürün listesine girer.
2. Ürünü seçer.
3. Satın alma durumunu günceller.

---

## Bütçe Görüntüleme

1. Kullanıcı bütçe alanına erişir.
2. Toplam harcamaları görüntüler.

---

# 11. Product Priorities

Ürün geliştirme öncelikleri:

1. Kullanıcı değeri
2. Kullanım kolaylığı
3. Güvenilirlik
4. Performans
5. Genişleme imkanı
6. Gelir modeli

---

# 12. Success Metrics

Ürün başarısı aşağıdaki kriterlerle değerlendirilir:

## Kullanılabilirlik

* Kullanıcı temel işlemleri zorlanmadan tamamlayabilmelidir.

## Kullanıcı Memnuniyeti

* Uygulama hazırlık sürecinde gerçek fayda sağlamalıdır.

## Kullanım Sürekliliği

* Kullanıcı liste yönetimi için uygulamayı tekrar kullanmalıdır.

## Stabilite

* Uygulama güvenilir şekilde çalışmalıdır.

---

# 13. Risks

## Gereksiz Özellik Eklenmesi

Risk:

MVP'nin gereksiz şekilde büyümesi.

Çözüm:

Özellikler kullanıcı değerine göre değerlendirilir.

---

## Karmaşık Kullanıcı Deneyimi

Risk:

Çok fazla seçenek kullanıcıyı zorlaştırabilir.

Çözüm:

Basit kullanım öncelikli tutulur.

---

## Kullanıcı İhtiyacının Yanlış Anlaşılması

Risk:

Gerçek kullanıcı problemlerinden uzaklaşılması.

Çözüm:

Ürün kararları kullanıcı değerine göre değerlendirilir.

---

# 14. Future Considerations

Gelecekte değerlendirilebilecek alanlar:

* Kullanıcı geri bildirimlerine göre yeni özellikler
* Kullanım alışkanlıklarına göre geliştirmeler
* Ürün deneyimini artıracak iyileştirmeler

Bu alanlar mevcut MVP kapsamının dışında değerlendirilir.

---

# 15. Related Documents

* ENGINEERING_CHARTER.md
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

# Belge Durumu

**Review v1.0.0**
