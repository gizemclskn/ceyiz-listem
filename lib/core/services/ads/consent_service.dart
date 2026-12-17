import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Reklam izni akışını (Google UMP) yöneten servis.
///
/// * AB/İngiltere/İsviçre gibi bölgelerde GDPR iletişim formunu gösterir.
/// * iOS'ta AdMob panelinde "IDFA açıklama mesajı" yayınlandıysa, Apple'ın
///   ATT izin penceresi de bu akışın içinde otomatik gösterilir.
/// * Reklam isteği YALNIZCA [canRequestAds] true döndüğünde yapılmalıdır
///   (bkz. [AdService]).
class ConsentService {
  const ConsentService._();

  /// Debug build'de AB bölgesini simüle ederek GDPR formunu test etmek için:
  ///
  ///     flutter run --dart-define=SIMULATE_EEA=true
  ///
  /// Gerçek cihazda ayrıca test cihazı kimliği gerekir (konsol günlüğünde
  /// "Use new ConsentDebugSettings.Builder().addTestDeviceHashedId(...)"
  /// satırında görünür):
  ///
  ///     flutter run --dart-define=SIMULATE_EEA=true --dart-define=CONSENT_TEST_DEVICE=<kimlik>
  ///
  /// Release build'de bu bayrakların HİÇBİR etkisi yoktur.
  static const bool _simulateEeaInDebug = bool.fromEnvironment('SIMULATE_EEA');
  static const String _debugTestDevice = String.fromEnvironment(
    'CONSENT_TEST_DEVICE',
  );

  /// İzin bilgisi güncellemesi için en uzun bekleme süresi. Bağlantı yoksa
  /// veya istek yanıtsız kalırsa açılış sonsuza dek asılı kalmasın diye.
  /// (İzin FORMU için süre sınırı yoktur; kullanıcı formu bitirene kadar
  /// beklenir.)
  static const Duration _infoUpdateTimeout = Duration(seconds: 15);

  static void _log(String message) {
    if (kDebugMode) debugPrint('[Consent] $message');
  }

  /// "Reklam tercihleri" girişi gerekli mi? Arayüz bunu dinler; değer UMP
  /// bilgi güncellemesi ve formlar tamamlandıkça yenilenir.
  static final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(
    false,
  );

  /// [privacyOptionsRequired] değerini UMP'den yeniden okur.
  static Future<void> refreshPrivacyOptionsRequirement() async {
    privacyOptionsRequired.value = await isPrivacyOptionsRequired();
  }

  /// İzin bilgisini günceller ve gerekiyorsa izin formunu gösterir.
  ///
  /// Google'ın önerdiği akış:
  /// 1. Her açılışta `requestConsentInfoUpdate` çağrılır.
  /// 2. Güncelleme BAŞARILI olursa `loadAndShowConsentFormIfRequired` ile
  ///    gerekiyorsa form gösterilir.
  /// 3. Güncelleme BAŞARISIZ olursa (ör. internet yok) form gösterilmez ve
  ///    hiçbir izin varsayımı yapılmaz; reklam isteği yapılıp yapılmayacağına
  ///    yalnızca [canRequestAds] karar verir. UMP, önceki oturumlarda
  ///    toplanmış rıza durumunu saklar; daha önce rıza alınmışsa (veya hiç
  ///    rıza gerekmiyorsa) `true`, durum hiç öğrenilememişse `false` döner.
  ///
  /// Hiçbir durumda exception fırlatmaz. Dönüş değeri yalnızca bilgilendirme
  /// amaçlıdır: izin bilgisi bu çağrıda başarıyla güncellendiyse `true`.
  static Future<bool> gatherConsent() async {
    try {
      final params = ConsentRequestParameters(
        tagForUnderAgeOfConsent: false,
        consentDebugSettings: (kDebugMode && _simulateEeaInDebug)
            ? ConsentDebugSettings(
                debugGeography: DebugGeography.debugGeographyEea,
                testIdentifiers: _debugTestDevice.isEmpty
                    ? null
                    : <String>[_debugTestDevice],
              )
            : null,
      );

      final infoUpdated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () {
          unawaited(refreshPrivacyOptionsRequirement());
          if (!infoUpdated.isCompleted) infoUpdated.complete(true);
        },
        (FormError error) {
          _log('Bilgi güncellenemedi: ${error.errorCode} ${error.message}');
          unawaited(refreshPrivacyOptionsRequirement());
          if (!infoUpdated.isCompleted) infoUpdated.complete(false);
        },
      );

      final ok = await infoUpdated.future.timeout(
        _infoUpdateTimeout,
        onTimeout: () {
          _log('Bilgi güncellemesi $_infoUpdateTimeout içinde yanıtlanmadı.');
          return false;
        },
      );
      if (!ok) {
        _log(
          'Form gösterilmedi; önceki oturumdan kalan rıza durumu '
          '(canRequestAds) kullanılacak, izin varsayılmayacak.',
        );
        return false;
      }

      final formDone = Completer<void>();
      await ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
        if (error != null) {
          _log('Form hatası: ${error.errorCode} ${error.message}');
        }
        if (!formDone.isCompleted) formDone.complete();
      });
      await formDone.future;
      return true;
    } catch (e) {
      _log('Beklenmeyen hata: $e');
      return false;
    } finally {
      await refreshPrivacyOptionsRequirement();
    }
  }

  /// Reklam isteği yapılabilir mi? (Gerekli izin adımları tamamlandı mı?)
  ///
  /// Hata durumunda güvenli tarafta kalır ve `false` döner.
  static Future<bool> canRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (e) {
      _log('canRequestAds hatası: $e');
      return false;
    }
  }

  /// Kullanıcıya "Reklam tercihleri" girişi gösterilmesi gerekiyor mu?
  /// (AB/İngiltere gibi bölgelerde zorunludur.)
  static Future<bool> isPrivacyOptionsRequired() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (e) {
      _log('Gizlilik seçenekleri durumu alınamadı: $e');
      return false;
    }
  }

  /// Kullanıcının izin tercihlerini değiştirebileceği formu açar.
  ///
  /// Form açılamazsa veya hata dönerse `false` döner.
  static Future<bool> showPrivacyOptionsForm() async {
    try {
      final done = Completer<bool>();
      await ConsentForm.showPrivacyOptionsForm((FormError? error) {
        if (error != null) {
          _log('Tercih formu hatası: ${error.errorCode} ${error.message}');
        }
        if (!done.isCompleted) done.complete(error == null);
      });
      return await done.future;
    } catch (e) {
      _log('Tercih formu açılamadı: $e');
      return false;
    } finally {
      await refreshPrivacyOptionsRequirement();
    }
  }
}
