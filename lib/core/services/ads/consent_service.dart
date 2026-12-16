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

  static void _log(String message) {
    if (kDebugMode) debugPrint('[Consent] $message');
  }

  /// İzin bilgisini günceller ve gerekiyorsa izin formunu gösterir.
  ///
  /// Form kapanana (veya hata olana) kadar bekler. Hata durumunda bile
  /// exception fırlatmaz; reklam gösterilip gösterilmeyeceğine
  /// [canRequestAds] karar verir.
  static Future<void> gatherConsent() async {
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
          if (!infoUpdated.isCompleted) infoUpdated.complete(true);
        },
        (FormError error) {
          _log('Bilgi güncellenemedi: ${error.errorCode} ${error.message}');
          if (!infoUpdated.isCompleted) infoUpdated.complete(false);
        },
      );

      final ok = await infoUpdated.future;
      if (!ok) return;

      final formDone = Completer<void>();
      await ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
        if (error != null) {
          _log('Form hatası: ${error.errorCode} ${error.message}');
        }
        if (!formDone.isCompleted) formDone.complete();
      });
      await formDone.future;
    } catch (e) {
      _log('Beklenmeyen hata: $e');
    }
  }

  /// Reklam isteği yapılabilir mi? (Gerekli izin adımları tamamlandı mı?)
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
  static Future<void> showPrivacyOptionsForm() async {
    try {
      final done = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((FormError? error) {
        if (error != null) {
          _log('Tercih formu hatası: ${error.errorCode} ${error.message}');
        }
        if (!done.isCompleted) done.complete();
      });
      await done.future;
    } catch (e) {
      _log('Tercih formu açılamadı: $e');
    }
  }
}
