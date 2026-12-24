import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_formu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

class GeriDonusumModulu extends Modul {
  const GeriDonusumModulu();

  /// Elle girişte günde en fazla bu kadar teslim puan kazandırır.
  static const gunlukElleSinir = 5;

  /// Odak kartındaki aylık hedef.
  static const aylikHedef = 10;

  @override
  String get id => 'geri_donusum';
  @override
  String get baslik => 'Geri Dönüşüm';
  @override
  String get aciklama => 'Teslimler, önlenen CO2 ve QR ile teslim noktası';
  @override
  Deger get deger => Deger.dogaya;
  @override
  IconData get ikon => Icons.recycling;
  @override
  Color get renk => Renkler.geriDonusum;

  @override
  Widget sayfa() => const GeriDonusumSayfasi();
  @override
  Widget kayitFormu() => const GeriDonusumFormu();
  @override
  Widget duzenlemeFormu(Kayit kayit) => GeriDonusumFormu(duzenlenen: kayit);

  /// QR ile doğrulanan teslim her zaman 3 puan. Elle girilenlerin günde
  /// yalnız ilk 5'i puan alır, sonrakiler puansız kaydedilir.
  @override
  int puan(Kayit kayit, VeriDeposu v) {
    if (kayit.qrIle) return 3;
    final elle = v.ayniGunKayitlari(kayit).where((k) => !k.qrIle);
    return VeriDeposu.puanToplami(elle) < 3 * gunlukElleSinir ? 3 : 0;
  }

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final liste = v.modulKayitlari(id);
    return [
      Ozet('${liste.length}', 'teslim'),
      Ozet(co2Yaz(buAyinCo2(v)), 'bu ay önlenen CO2'),
      Ozet(co2Yaz(toplamCo2(v)), 'toplam CO2'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) {
    final buAy = buAyinTeslimleri(v).length;
    return buAy == 0 ? 'Bu ay henüz teslim yok' : 'Bu ay $buAy teslim';
  }

  @override
  double hedefIlerleme(VeriDeposu v) =>
      (buAyinTeslimleri(v).length / aylikHedef).clamp(0.0, 1.0);

  @override
  String hedefMetni(VeriDeposu v) =>
      'Aylık hedef: ${buAyinTeslimleri(v).length} / $aylikHedef teslim';

  @override
  String kayitAciklamasi(Kayit kayit) {
    final tur = atikTuruBul(kayit.tur);
    final metin = '${tur.ad} · ${kisaSayi(kayit.miktar)} ${kayit.birim}';
    if (kayit.depozito <= 0) return metin;
    return '$metin · ${paraYaz(kayit.depozito)} iade';
  }
}

// ---------------------------------------------------------------------------
// Geri dönüşüm hesapları
// ---------------------------------------------------------------------------

/// Bir teslimde önlenen CO2 (kg) = miktar x türün EPA katsayısı.
/// Katsayılar kilo başına olduğu için adetle girilen kutu ve şişeler önce
/// kiloya çevrilir (1 PET şişe = 0,02 kg).
double kayitCo2(Kayit k) {
  final tur = atikTuruBul(k.tur);
  var miktar = k.miktar;
  if (tur.adetleSayilir && k.birim == tur.adetBirimi) {
    miktar = miktar * tur.adetKg;
  }
  return miktar * tur.co2Katsayisi;
}

/// Depozitolu ambalajlardan geri alınan toplam para (TL).
double toplamDepozito(VeriDeposu v) {
  var toplam = 0.0;
  for (final k in v.modulKayitlari('geri_donusum')) {
    toplam += k.depozito;
  }
  return toplam;
}

List<Kayit> buAyinTeslimleri(VeriDeposu v) {
  final simdi = DateTime.now();
  return v
      .modulKayitlari('geri_donusum')
      .where((k) => ayniAy(k.tarih, simdi))
      .toList();
}

/// Verilen kayıtlardaki CO2 tasarrufunun toplamı (kg).
double co2Toplami(List<Kayit> kayitlar) {
  var toplam = 0.0;
  for (final k in kayitlar) {
    toplam += kayitCo2(k);
  }
  return toplam;
}

double buAyinCo2(VeriDeposu v) => co2Toplami(buAyinTeslimleri(v));

double toplamCo2(VeriDeposu v) =>
    co2Toplami(v.modulKayitlari('geri_donusum'));
