import 'dart:async';

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:yesil_app/servisler/saglik_baglantisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/yardimci.dart';

/// Adım sensöründen gelen ham veriyi bugünkü adım sayısına çeviren saf hesap.
/// Test edilebilmesi ve okunurluğu için sınıftan ayrı tutuldu.
({int adim, int baslangic, bool baslangicDegisti}) gunlukAdimHesapla({
  required int sensor,
  required int bugunKayitliAdim,
  required int? bugunBaslangic,
  required int? bugunSonSensor,
  required int? dunSonSensor,
}) {
  var baslangic = bugunBaslangic;
  var baslangicDegisti = false;

  if (baslangic == null) {
    // Günün ilk okuması. Dün uygulama açıldıysa dünün son sensör değerinden
    // başlanır, böylece bugün uygulamayı açmadan önce atılan adımlar da
    // sayılır.
    baslangicDegisti = true;
    if (dunSonSensor == null) {
      baslangic = sensor; // dünden bilgi yok: şu andan itibaren sayılır
    } else if (sensor >= dunSonSensor) {
      baslangic = dunSonSensor;
    } else {
      baslangic = 0; // gece telefon yeniden başlamış, sensör 0'dan saymış
    }
  } else if (sensor < (bugunSonSensor ?? baslangic)) {
    // Sensör en son kaydedilen değerin altına düştü: gün içinde telefon
    // yeniden başlamış, sensör 0'dan saymış. Bugünkü kayıtlı adım korunur,
    // yeni sensör adımları üzerine eklenir.
    baslangicDegisti = true;
    baslangic = -bugunKayitliAdim;
  }

  // Sayı gün içinde geriye gitmez. Health Connect'ten daha yüksek bir toplam
  // geldiyse başlangıç ona göre kaydırılır, yeni adımlar üstüne eklenir.
  if (sensor - baslangic < bugunKayitliAdim) {
    baslangic = sensor - bugunKayitliAdim;
    baslangicDegisti = true;
  }

  final adim = sensor - baslangic;
  return (
    adim: adim < 0 ? 0 : adim,
    baslangic: baslangic,
    baslangicDegisti: baslangicDegisti,
  );
}

/// Telefonun adım sensörünü dinler ve günün adımını Firestore'a yazar.
///
/// Sensör, telefon açıldığından beri atılan TOPLAM adımı verir. Uygulama
/// kapalıyken bile donanım sayacı saymaya devam eder; uygulama tekrar
/// açıldığında [yenile] ile abonelik tazelenir ve güncel adım ekrana yansır.
/// Android'de ACTIVITY_RECOGNITION izni gerekir. Emülatörde sensör yoktur.
class AdimServisi {
  StreamSubscription<StepCount>? _abonelik;
  int _sonYazilanAdim = -1;
  DateTime _sonYazmaZamani = DateTime(2000);
  String? _sonGun;

  /// Arka plana geçerken bekleyen son okumayı kaybetmemek için saklanır.
  int? _sonOkunanAdim;
  int? _sonBaslangic;
  int? _sonSensor;

  /// Firestore'daki bugünkü veri gelmeden okunan son sensör değeri.
  /// Veri gelince _veriDegisti() bu değerle hesap yapar.
  int? _bekleyenSensor;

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
    // VeriDeposu bir ChangeNotifier: veri her değiştiğinde _veriDegisti
    // çağrılır. Bekletilen sensör değeri böyle işlenir.
    veri.addListener(_veriDegisti);
    _aboneligiAc();
  }

  void _aboneligiAc() {
    _abonelik?.cancel();
    _abonelik = Pedometer.stepCountStream.listen(
      _adimGeldi,
      onError: (Object hata) {},
    );
  }

  /// Uygulama arka plandan öne gelince çağrılır. Sensör aboneliğini tazeler,
  /// böylece kapalıyken atılan adımlar hemen okunup ekrana yansır.
  Future<void> yenile() async {
    if (!await izinVarMi()) return;
    if (_abonelik == null) {
      baslat();
    } else {
      _aboneligiAc();
    }
  }

  /// Health Connect'teki toplamı okur. Uygulamanın saydığından fazlaysa
  /// (örneğin uygulama kapalıyken atılan adımlar kaçtıysa) o toplam yazılır.
  /// [gecmisDahil] true ise son 7 günün eksik adımları da tamamlanır.
  Future<void> saglikBaglantisindanOku({bool gecmisDahil = false}) async {
    if (!veri.gunlukYuklendi || !await saglikBaglantisi.izinVarMi()) return;

    final simdi = DateTime.now();
    final bugun = sadeceGun(simdi);
    final toplam = await saglikBaglantisi.adimToplami(bugun, simdi);
    if (toplam > veri.bugun.adim) {
      veri.canliAdimGuncelle(toplam);
      veri.gunlukGuncelle(simdi, {'adim': toplam});
      // Eldeki son okuma artık eski: hemenKaydet() onu yazıp sayıyı geri
      // düşürmesin. Sıradaki sensör okuması yeni toplamın üstünden devam eder.
      _sonOkunanAdim = null;
    }
    if (!gecmisDahil) return;

    for (var i = 1; i <= 7; i++) {
      final gun = DateTime(bugun.year, bugun.month, bugun.day - i);
      final ertesi = DateTime(gun.year, gun.month, gun.day + 1);
      final adim = await saglikBaglantisi.adimToplami(gun, ertesi);
      if (adim > veri.gunluk(gun).adim) {
        veri.gunlukGuncelle(gun, {'adim': adim});
      }
    }
  }

  /// Uygulama arka plana geçerken çağrılır. 20 adım filtresine takılıp henüz
  /// yazılmamış son okumayı hemen Firestore'a kaydeder.
  void hemenKaydet() {
    final adim = _sonOkunanAdim;
    final baslangic = _sonBaslangic;
    final sensor = _sonSensor;
    if (adim == null || baslangic == null || sensor == null) return;
    if (adim == _sonYazilanAdim) return;

    final simdi = DateTime.now();
    _sonYazilanAdim = adim;
    _sonYazmaZamani = simdi;
    _sonGun = gunAnahtari(simdi);
    veri.gunlukGuncelle(simdi, {
      'adim': adim,
      'adimBaslangic': baslangic,
      'adimSonSensor': sensor,
    });
  }

  void durdur() {
    hemenKaydet();
    veri.removeListener(_veriDegisti);
    _abonelik?.cancel();
    _abonelik = null;
    _bekleyenSensor = null;
    _sonYazilanAdim = -1;
    _sonYazmaZamani = DateTime(2000);
    _sonGun = null;
    _sonOkunanAdim = null;
    _sonBaslangic = null;
    _sonSensor = null;
  }

  /// Firestore'dan bugünkü veri gelince bekletilen sensör değerini işler.
  void _veriDegisti() {
    final sensor = _bekleyenSensor;
    if (sensor == null || !veri.gunlukYuklendi) return;
    _bekleyenSensor = null;
    _hesapla(sensor);
  }

  void _adimGeldi(StepCount olay) {
    // Firestore'dan bugünkü değer gelmeden hesap yapılmaz. Yoksa bugün hiç
    // adım yokmuş gibi 0'dan başlanır ve kayıtlı adımın üzerine yazılır.
    // Değer atılmaz, bekletilir: uygulama açılınca sensör o anki değeri bir
    // kez gönderir, sonrakini ancak yeni bir adım atılınca gönderir.
    if (!veri.gunlukYuklendi) {
      _bekleyenSensor = olay.steps;
      return;
    }
    _hesapla(olay.steps);
  }

  void _hesapla(int sensor) {
    final simdi = DateTime.now();
    final bugunAnahtar = gunAnahtari(simdi);
    final bugun = veri.gunluk(simdi);
    final dun = simdi.subtract(const Duration(days: 1));
    final dunSon = veri.gunluk(dun).adimSonSensor;

    // Gece yarısı geçildiyse yazma sayacını sıfırla.
    if (_sonGun != null && _sonGun != bugunAnahtar) {
      _sonYazilanAdim = -1;
      _sonYazmaZamani = DateTime(2000);
    }

    final sonuc = gunlukAdimHesapla(
      sensor: sensor,
      bugunKayitliAdim: veri.bugun.adim,
      bugunBaslangic: bugun.adimBaslangic,
      bugunSonSensor: bugun.adimSonSensor,
      dunSonSensor: dunSon,
    );

    _sonOkunanAdim = sonuc.adim;
    _sonBaslangic = sonuc.baslangic;
    _sonSensor = sensor;

    // Ekrandaki sayı her adımda güncellenir.
    veri.canliAdimGuncelle(sonuc.adim);

    // Günün ilk okuması ya da telefon yeniden başlaması hemen yazılır;
    // aksi halde bir sonraki adımda eski başlangıç okunup hesap şaşar.
    // Normal adımlarda Firestore'a 20 adımda ya da 1 dakikada bir yazılır.
    final azDegisti = (sonuc.adim - _sonYazilanAdim).abs() < 20;
    final yakinZamanda = simdi.difference(_sonYazmaZamani).inSeconds < 60;
    if (!sonuc.baslangicDegisti && azDegisti && yakinZamanda) return;

    _sonYazilanAdim = sonuc.adim;
    _sonYazmaZamani = simdi;
    _sonGun = bugunAnahtar;
    veri.gunlukGuncelle(simdi, {
      'adim': sonuc.adim,
      'adimBaslangic': sonuc.baslangic,
      'adimSonSensor': sensor,
    });
  }
}

final adimServisi = AdimServisi();
