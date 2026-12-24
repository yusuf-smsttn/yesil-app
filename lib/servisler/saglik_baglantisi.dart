import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// Health Connect bağlantısı. Health Connect, Android'in telefondaki sağlık
/// verilerini uygulamalar arasında paylaştıran bölümü. Telefonun kendisi ve
/// Samsung Health gibi uygulamalar adımları oraya yazar.
///
/// Buradan yalnız adım okunur, hiçbir şey yazılmaz. Telefonda Health Connect
/// yoksa ya da izin verilmediyse uygulama eskisi gibi sensörle sayar.
class SaglikBaglantisi {
  final _saglik = Health();
  bool _hazir = false;

  static const _turler = [HealthDataType.STEPS];
  static const _izinler = [HealthDataAccess.READ];

  Future<void> _hazirla() async {
    if (_hazir) return;
    await _saglik.configure();
    _hazir = true;
  }

  /// Bu telefonda Health Connect kullanılabiliyor mu?
  Future<bool> varMi() async {
    try {
      await _hazirla();
      return await _saglik.isHealthConnectAvailable();
    } catch (hata) {
      debugPrint('Health Connect kontrol edilemedi: $hata');
      return false;
    }
  }

  Future<bool> izinVarMi() async {
    if (!await varMi()) return false;
    try {
      final izin =
          await _saglik.hasPermissions(_turler, permissions: _izinler);
      return izin ?? false;
    } catch (hata) {
      debugPrint('Health Connect izni okunamadı: $hata');
      return false;
    }
  }

  /// Android'in izin penceresini açar. Kullanıcı izin verirse true döner.
  Future<bool> izinIste() async {
    if (!await varMi()) return false;
    try {
      return await _saglik.requestAuthorization(_turler,
          permissions: _izinler);
    } catch (hata) {
      debugPrint('Health Connect izni istenemedi: $hata');
      return false;
    }
  }

  /// İki zaman arasındaki toplam adım. Okunamazsa 0 döner.
  Future<int> adimToplami(DateTime bas, DateTime son) async {
    try {
      await _hazirla();
      return await _saglik.getTotalStepsInInterval(bas, son);
    } catch (hata) {
      debugPrint('Health Connect adımı okunamadı: $hata');
      return 0;
    }
  }
}

final saglikBaglantisi = SaglikBaglantisi();
