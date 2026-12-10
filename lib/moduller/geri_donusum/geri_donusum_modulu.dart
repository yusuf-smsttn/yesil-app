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
  int puan(Kayit kayit) => 3;

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final liste = v.modulKayitlari(id);
    return [
      Ozet('${liste.length}', 'teslim'),
      Ozet('${sayiYaz(buAyinCo2(v), ondalik: 1)} kg', 'bu ay önlenen CO2'),
      Ozet('${sayiYaz(toplamCo2(v), ondalik: 1)} kg', 'toplam CO2'),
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
    return '${tur.ad} · ${sayiYaz(kayit.miktar, ondalik: 1)} ${kayit.birim}';
  }
}

// ---------------------------------------------------------------------------
// Geri dönüşüm hesapları
// ---------------------------------------------------------------------------

/// Bir teslimde önlenen CO2 = miktar x türün EPA katsayısı
/// Bir teslimde önlenen CO2 (kg). Katsayılar kilo başına olduğu için PET
/// şişe adetle girildiyse önce kiloya çevrilir (1 şişe = 0,02 kg).
double kayitCo2(Kayit k) {
  var miktar = k.miktar;
  if (k.birim == 'şişe') {
    miktar = miktar * petSisesiKg;
  }
  return miktar * atikTuruBul(k.tur).co2Katsayisi;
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

/// Bugün elle (QR'sız) girilen teslim sayısı.
int bugunElleTeslim(VeriDeposu v) {
  final bugun = DateTime.now();
  return v
      .modulKayitlari('geri_donusum')
      .where((k) => !k.qrIle && gunFarki(k.tarih, bugun) == 0)
      .length;
}
