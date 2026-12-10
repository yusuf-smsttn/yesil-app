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
    // Firestore'dan bugünkü değer gelmeden hesap yapılmaz. Yoksa bugün hiç
    // adım yokmuş gibi 0'dan başlanır ve kayıtlı adımın üzerine yazılır.
    if (!veri.gunlukYuklendi) return;

    final sensor = olay.steps;
    final simdi = DateTime.now();
    final bugun = veri.bugun;

    var baslangic = bugun.adimBaslangic;
    if (baslangic == null) {
      // Günün ilk okuması. Dün uygulama açıldıysa dünün son sensör değerinden
      // başlanır, böylece bugün uygulamayı açmadan önce atılan adımlar da
      // sayılır.
      final dun = simdi.subtract(const Duration(days: 1));
      final dunSon = veri.gunluk(dun).adimSonSensor;
      if (dunSon == null) {
        baslangic = sensor; // dünden bilgi yok: şu andan itibaren sayılır
      } else if (sensor >= dunSon) {
        baslangic = dunSon;
      } else {
        baslangic = 0; // gece telefon yeniden başlamış, sensör 0'dan saymış
      }
    } else if (sensor < baslangic) {
      // Gün içinde telefon yeniden başlatılmış (sensör sıfırlanmış).
      baslangic = sensor - bugun.adim;
    }
    final adim = sensor - baslangic;

    // Ekrandaki sayı her adımda güncellenir.
    veri.canliAdimGuncelle(adim);

    // Firestore'a her adımda yazmamak için: 20 adımda ya da 1 dakikada bir.
    final azDegisti = (adim - _sonYazilanAdim).abs() < 20;
    final yakinZamanda = simdi.difference(_sonYazmaZamani).inSeconds < 60;
    if (azDegisti && yakinZamanda) return;

    _sonYazilanAdim = adim;
    _sonYazmaZamani = simdi;
    veri.gunlukGuncelle(simdi, {
      'adim': adim,
      'adimBaslangic': baslangic,
      'adimSonSensor': sensor,
    });
  }
}

final adimServisi = AdimServisi();
