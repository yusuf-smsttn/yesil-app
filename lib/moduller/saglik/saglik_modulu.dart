import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/gunluk.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/saglik/saglik_sayfasi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

class SaglikModulu extends Modul {
  const SaglikModulu();

  @override
  String get id => 'saglik';
  @override
  String get baslik => 'Sağlıklı Yaşam ve Ulaşım';
  @override
  String get aciklama =>
      'Adım, su ve araba yerine yürüyüş, bisiklet ya da toplu taşıma';
  @override
  Deger get deger => Deger.kendine;
  @override
  IconData get ikon => Icons.directions_walk;
  @override
  Color get renk => Renkler.saglik;

  @override
  Widget sayfa() => const SaglikSayfasi();
  @override
  Widget kayitFormu() => const SaglikSayfasi();

  /// Su: hedefe kadar her 500 ml için 1 puan.
  /// Yürüyüş ve bisiklet: her km için 1 puan.
  @override
  int ekPuan(VeriDeposu v) {
    final k = v.kullanici;
    final hedef = k?.suHedefiMl ?? 2000;
    final adimUzunlugu = k?.adimUzunlugu ?? 0.75;
    var puan = 0;
    for (final g in v.gunlukler.values) {
      final su = g.suMl < hedef ? g.suMl : hedef;
      puan += su ~/ 500;
      puan += (g.yuruyusToplamKm(adimUzunlugu) + g.bisikletKm).floor();
    }
    return puan;
  }

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final b = v.bugun;
    return [
      Ozet(sayiYaz(b.adim), 'adım bugün'),
      Ozet('${sayiYaz(b.suMl / 1000, ondalik: 1)} L', 'su bugün'),
      Ozet('${sayiYaz(buAyOnlenenCo2(v), ondalik: 1)} kg', 'bu ay önlenen CO2'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) =>
      'Bugün ${sayiYaz(v.bugun.adim)} adım, ${v.bugun.suMl} ml su';

  @override
  double hedefIlerleme(VeriDeposu v) {
    final hedef = v.kullanici?.adimHedefi ?? 8000;
    if (hedef <= 0) return 0;
    return (v.bugun.adim / hedef).clamp(0.0, 1.0);
  }

  @override
  String hedefMetni(VeriDeposu v) =>
      'Adım hedefi: ${sayiYaz(v.bugun.adim)} / '
      '${sayiYaz(v.kullanici?.adimHedefi ?? 8000)}';
}

/// Önlenen CO2 = km x (benzinli araba - seçilen yol)
/// Yürüyüş ve bisikletin katsayısı 0, toplu taşımada otobüs katsayısı kullanılır.
double gunlukOnlenenCo2(Gunluk g, double adimUzunlugu) {
  final aktifKm = g.yuruyusToplamKm(adimUzunlugu) + g.bisikletKm;
  return aktifKm * arabaKatsayisi +
      g.toplutasimaKm * (arabaKatsayisi - otobusKatsayisi);
}

double buAyOnlenenCo2(VeriDeposu v) {
  final buAy = ayAnahtari(DateTime.now());
  final adimUzunlugu = v.kullanici?.adimUzunlugu ?? 0.75;
  var toplam = 0.0;
  v.gunlukler.forEach((gun, g) {
    if (gun.startsWith(buAy)) toplam += gunlukOnlenenCo2(g, adimUzunlugu);
  });
  return toplam;
}
