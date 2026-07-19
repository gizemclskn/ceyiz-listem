# ARCHITECTURE.md

## Metadata

| Alan | Değer |
|------|--------|
| Belge Adı | Architecture |
| Belge Kimliği | ARCH-001 |
| Sürüm | 1.0.0 |
| Durum | Review |
| Belge Sahibi | Proje Sahibi |
| Hazırlayan | Proje Sahibi |
| Oluşturulma Tarihi | 2026-07-14 |
| Son Güncelleme Tarihi | 2026-07-14 |
| İlgili Belgeler | ENGINEERING_CHARTER.md, PRD.md |

---

# Amaç

Bu belge, **Çeyiz Listem & Bütçe Takibim** uygulamasının yazılım mimarisini tanımlayan temel referans dokümandır.

Belgenin amacı;

- mimari yaklaşımı standartlaştırmak,
- katmanların sorumluluklarını tanımlamak,
- bağımlılık kurallarını belirlemek,
- gelecekte yapılacak geliştirmelerin aynı mimari doğrultusunda ilerlemesini sağlamaktır.

Bu belge uygulamanın **nasıl geliştirileceğini** tanımlar; ürün gereksinimlerini veya kod implementasyonlarını içermez.

---

# Kapsam

Bu belge aşağıdaki konuları kapsar:

- Genel mimari yaklaşım
- Katman yapısı
- Feature organizasyonu
- Veri akışı
- State Management yaklaşımı
- Navigation yaklaşımı
- Offline-first mimarisi
- Bağımlılık kuralları
- Mimari kısıtlar

Bu belge aşağıdaki konuları kapsamaz:

- Veri modeli detayları
- Hive şema tasarımı
- Riverpod implementasyon detayları
- Widget tasarımları
- Reklam yerleşimleri
- Kodlama standartları
- Test stratejisi

Bu konular ilgili dokümanlarda tanımlanacaktır.

---

# Architecture Vision

Uygulamanın mimarisi;

- sade,
- okunabilir,
- sürdürülebilir,
- ölçeklenebilir,
- tek geliştiricili projeye uygun

bir yapı üzerine kurulacaktır.

Mimari tercihlerin temel amacı mümkün olan en fazla katmanı oluşturmak değil, sorumlulukların doğru ayrıldığı, bakım maliyeti düşük ve uzun yıllar geliştirilebilecek bir yapı oluşturmaktır.

Her mimari karar aşağıdaki öncelik sırasına göre değerlendirilir:

1. Kullanıcı deneyimi
2. Güvenilirlik
3. Offline çalışabilirlik
4. Performans
5. Kod okunabilirliği
6. Bakım kolaylığı

---

# Architecture Principles

Proje aşağıdaki mimari prensiplere bağlıdır.

| Prensip | Açıklama |
|----------|----------|
| Feature-First | Kod organizasyonu özellik bazlı yapılacaktır. |
| Offline First | Yerel veri uygulamanın birincil veri kaynağıdır. |
| Separation of Concerns | Her katman tek sorumluluk taşır. |
| Lightweight Clean Architecture | Gereksiz soyutlamadan kaçınılır. |
| Repository Pattern | Veri erişimi merkezi olarak yönetilir. |
| Dependency Injection | Bağımlılıklar Riverpod üzerinden sağlanır. |
| Scalability | Yeni özellikler mevcut yapıyı bozmadan eklenebilir. |

---

# System Overview

Uygulama tamamen istemci tarafında çalışan bir Android mobil uygulamasıdır.

Temel sistem bileşenleri şunlardır:

- Kullanıcı Arayüzü
- State Management
- İş Kuralları
- Veri Katmanı
- Yerel Depolama
- Reklam Servisleri

Merkezi bir sunucu veya çevrim içi senkronizasyon mimarisi bulunmamaktadır.

Yerel veri uygulamanın ana veri kaynağıdır.

---

# Application Architecture

Uygulama aşağıdaki genel akış üzerine kurulacaktır.

```text
Presentation Layer
        │
        ▼
Application Logic
        │
        ▼
Repository
        │
        ▼
Local Storage (Hive)
```

Reklam servisleri bu akıştan bağımsız çalışır ve yalnızca gerekli kullanıcı etkileşimlerinde devreye girer.

---

# Feature-First Architecture

Kod organizasyonu özellik odaklı olacaktır.

Her özellik kendi yaşam döngüsünü yönetir.

Bir özellik;

- ekranlarını,
- state yönetimini,
- repository erişimini,
- modellerini,
- bileşenlerini

kendi sınırları içerisinde barındırmalıdır.

Bu yaklaşımın temel amaçları:

- yüksek modülerlik
- düşük bağımlılık
- kolay bakım
- yeni özellik ekleme kolaylığı

Ortak kullanılan bileşenler yalnızca gerçekten paylaşılması gerektiğinde ortak alanlara taşınacaktır.

---

# Clean Architecture Approach

Projede tam katmanlı klasik Clean Architecture uygulanmayacaktır.

Bunun yerine ihtiyaç odaklı hafifletilmiş bir yaklaşım benimsenmiştir.

Temel prensipler:

- Katmanlar sorumluluklarına göre ayrılır.
- Gereksiz interface üretimi yapılmaz.
- Gereksiz abstraction eklenmez.
- Domain katmanı yalnızca gerçek ihtiyaç oluşursa eklenir.
- Mimari basit kalacak şekilde korunur.

Bu yaklaşım KISS ve YAGNI ilkeleriyle uyumludur.

---

# Layer Responsibilities

| Katman | Sorumluluk |
|---------|------------|
| Presentation | Kullanıcı arayüzü ve etkileşimleri |
| Application | İş kuralları ve uygulama akışları |
| Repository | Veri erişimini yönetmek |
| Local Storage | Yerel veri saklama |
| External Services | Reklam gibi dış servislerle iletişim |

Her katman yalnızca kendi sorumluluğunu yerine getirir.

Katmanlar birbirlerinin iç detaylarını bilmez.

---

# Dependency Rules

Bağımlılıklar tek yönlüdür.

```text
Presentation
      ↓
Application
      ↓
Repository
      ↓
Storage
```

Alt katmanlar üst katmanları referans alamaz.

Katmanlar arasında döngüsel bağımlılık oluşturulamaz.

Doğrudan veri kaynağı erişimi Presentation katmanından yapılmaz.

---

# State Management Architecture

Uygulamanın state yönetimi tek bir standart üzerinden yürütülür.

Temel ilkeler:

- State merkezi olarak yönetilir.
- UI yalnızca state'i görüntüler.
- İş kuralları UI içerisinde bulunmaz.
- Gereksiz global state oluşturulmaz.
- State mümkün olduğunca feature sınırında tutulur.

State yönetiminin teknik detayları `STATE_MANAGEMENT.md` belgesinde tanımlanacaktır.

---

# Data Architecture Overview

Veri mimarisi aşağıdaki prensiplere dayanır.

- Yerel veri birincil kaynaktır.
- Offline çalışma temel varsayımdır.
- Veri erişimi Repository üzerinden yapılır.
- Veri yapıları sade tutulur.
- Gereksiz veri çoğaltılmasından kaçınılır.

Veri modeli ve saklama stratejisi `DATA_STRATEGY.md` belgesinde tanımlanacaktır.

---

# Navigation Architecture

Navigasyon merkezi bir yapı üzerinden yönetilecektir.

Temel prensipler:

- Tahmin edilebilir ekran geçişleri
- Tek sorumluluklu yönlendirme
- Doğrudan widget içi yönlendirme mantığından kaçınma
- Tutarlı geri dönüş davranışı
- Derin bağlantıya uygun genişleyebilir yapı

Navigasyon detayları ilgili belge içerisinde tanımlanacaktır.

---

# UI Architecture Principles

Arayüz geliştirme aşağıdaki prensiplere bağlıdır.

- Material Design 3 standartlarına uyum
- Küçük ve yeniden kullanılabilir widget yapısı
- Tutarlı tema kullanımı
- Responsive yerleşim
- Erişilebilirlik önceliği
- Gereksiz widget derinliğinden kaçınma

UI katmanı yalnızca sunum sorumluluğunu taşır.

---

# Offline Architecture

Offline-first yaklaşımı mimarinin temelidir.

Temel kurallar:

- İnternet bağlantısı uygulamanın çalışması için zorunlu değildir.
- Kullanıcı verileri yerel olarak saklanır.
- Veri kaybını önleyecek yapı tercih edilir.
- Ağ bağlantısı yalnızca gerekli servisler için kullanılır.
- Reklam servisleri uygulamanın temel işlevlerinden bağımsızdır.

---

# Error Handling Approach

Hata yönetimi aşağıdaki prensiplere göre yapılacaktır.

- Beklenen hatalar kontrollü şekilde ele alınır.
- Kullanıcıya teknik hata mesajı gösterilmez.
- Kritik hatalar uygulamanın çökmesine neden olmamalıdır.
- Hatalar mümkün olduğunca kullanıcı aksiyonuna dönüştürülür.
- Veri bütünlüğü korunur.

Detaylı hata yönetimi ilerleyen dokümanlarda tanımlanacaktır.

---

# Performance Considerations

Performans tasarımın başlangıcından itibaren dikkate alınacaktır.

Temel ilkeler:

- Gereksiz rebuild oluşturulmaması
- Lazy rendering kullanılması
- Disk erişiminin optimize edilmesi
- Hafif widget ağacı
- Ağır işlemlerin UI'dan ayrılması
- Gereksiz bellek kullanımından kaçınılması

Performans sonradan düzeltilecek bir konu değil, mimarinin doğal sonucudur.

---

# Security Considerations

Offline çalışan bir uygulama olmasına rağmen temel güvenlik prensipleri uygulanacaktır.

Kararlar:

- Gereksiz izin istenmeyecektir.
- Hassas kullanıcı verisi toplanmayacaktır.
- Kişisel veriler üçüncü taraflarla paylaşılmayacaktır.
- Debug kayıtlarında kişisel veri tutulmayacaktır.
- Reklam SDK'sı dışında gereksiz ağ trafiği oluşturulmayacaktır.

---

# Architecture Constraints

Architecture Freeze kapsamında aşağıdaki kararlar sabittir.

| Konu | Karar |
|------|--------|
| Platform | Android |
| Framework | Flutter Stable |
| Dil | Dart 3+ |
| UI | Material 3 |
| State | Riverpod |
| Storage | Hive |
| Navigation | GoRouter |
| Ads | Google Mobile Ads |
| Mimari | Feature-First |
| Yaklaşım | Lightweight Clean Architecture |
| Veri Yaklaşımı | Offline First |

Bu kararlar Sprint 1 sonrasında ADR olmadan değiştirilemez.

---

# Architecture Freeze

Sprint 0 sonunda mimari temel kararları dondurulmuştur.

Architecture Freeze'in amacı:

- sürekli mimari tartışmaları önlemek,
- geliştirme sürecine odaklanmak,
- tutarlı kod tabanı oluşturmak,
- bakım maliyetini azaltmaktır.

Yeni bir mimari değişiklik önerisi yalnızca aşağıdaki durumlarda değerlendirilebilir:

- Kritik performans problemi
- Güvenlik riski
- Ölçeklenebilirliği ciddi şekilde etkileyen sorun
- Flutter ekosistemindeki zorunlu değişiklikler

Her değişiklik yeni bir ADR ile kayıt altına alınmalıdır.

---

# ADR Requirements

Aşağıdaki kararlar ADR gerektirir:

- Mimari değişiklikleri
- Veri erişim stratejisi değişiklikleri
- Yeni temel bağımlılıklar
- Navigasyon yaklaşımı değişiklikleri
- State yönetimi değişiklikleri
- Offline stratejisinin değiştirilmesi

Her ADR;

- problemi,
- değerlendirilen alternatifleri,
- seçilen çözümü,
- gerekçeyi,
- etkilerini

içermelidir.

---

# Related Documents

Bu belge aşağıdaki dokümanlarla birlikte kullanılmalıdır.

- ENGINEERING_CHARTER.md
- PRD.md
- DATA_STRATEGY.md
- STATE_MANAGEMENT.md
- MONETIZATION.md
- CODING_STANDARDS.md

---

# Revision History

| Sürüm | Tarih | Açıklama |
|--------|--------|----------|
| 1.0.0 | 2026-07-14 | İlk Review sürümü oluşturuldu. |