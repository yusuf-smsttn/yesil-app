import 'dart:async';

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:yesil_app/servisler/veri_servisi.dart';

/// Telefonun adım sensörünü dinler ve günün adımını Firestore'a yazar.
///
/// Sensör, telefon açıldığından beri atılan TOPLAM adımı verir. Bu yüzden
/// günün ilk okumasındaki değer "adimBaslangic" olarak saklanır ve
/// günlük adım = sensör değeri - adimBaslangic olarak hesaplanır.
/// Android'de ACTIVITY_RECOGNITION izni gerekir. Emülatörde sensör yoktur.
class AdimServisi {
  StreamSubscription<StepCount>? _abonelik;
  int _sonYazilanAdim = -1;
  DateTime _sonYazmaZamani = DateTime(2000);

  bool get calisiyor => _abonelik != null;

  Future<bool> izinVarMi() => Permission.activityRecognition.isGranted;

  /// Uygulama açılınca çağrılır. İzin daha önce verildiyse dinlemeye başlar.
  Future<void> izinVarsaBaslat() async {
    if (await izinVarMi()) baslat();
  }

  /// Sağlık ekranındaki "Adım sayarı aç" düğmesi.
  Future<bool> izinIsteVeBaslat() async {
    final durum = await Permission.activityRecognition.request();
    if (durum.isGranted) {
      baslat();
      return true;
    }
    return false;
  }

  void baslat() {
    if (_abonelik != null) return;
    _abonelik = Pedometer.stepCountStream.listen(
      _adimGeldi,
      onError: (Object hata) {},
    );
  }

  void durdur() {
    _abonelik?.cancel();
    _abonelik = null;
  }

  void _adimGeldi(StepCount olay) {
    final sensor = olay.steps;
    final bugun = veri.bugun;

    var baslangic = bugun.adimBaslangic;
    // Günün ilk okuması ya da telefon yeniden başlatılmış (sensör sıfırlanmış).
    if (baslangic == null || sensor < baslangic) {
      baslangic = sensor - bugun.adim;
    }
    final adim = sensor - baslangic;

    // Her adımda yazmamak için: 20 adımda ya da 1 dakikada bir yaz.
    final simdi = DateTime.now();
    final azDegisti = (adim - _sonYazilanAdim).abs() < 20;
    final yakinZamanda = simdi.difference(_sonYazmaZamani).inSeconds < 60;
    if (azDegisti && yakinZamanda) return;

    _sonYazilanAdim = adim;
    _sonYazmaZamani = simdi;
    veri.gunlukGuncelle(simdi, {'adim': adim, 'adimBaslangic': baslangic});
  }
}

final adimServisi = AdimServisi();
