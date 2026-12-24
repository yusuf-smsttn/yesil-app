import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/kan/kan_formu.dart';
import 'package:yesil_app/moduller/kan/kan_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Kan Bağışı modülü. Modul soyut sınıfından kalıtım alır (extends).
/// @override yazan her satır, Modul'deki bir özelliği bu modüle göre
/// dolduruyor. Diğer beş modül de aynı kalıpla yazıldı.
class KanModulu extends Modul {
  const KanModulu();

  @override
  String get id => 'kan';
  @override
  String get baslik => 'Kan Bağışı';
  @override
  String get aciklama => 'Bağış geçmişi, bekleme süresi ve bağış sonrası bilgiler';
  @override
  Deger get deger => Deger.topluma;
  @override
  IconData get ikon => Icons.bloodtype;
  @override
  Color get renk => Renkler.kan;

  @override
  Widget sayfa() => const KanSayfasi();
  @override
  Widget kayitFormu() => const KanFormu();
  @override
  Widget duzenlemeFormu(Kayit kayit) => KanFormu(duzenlenen: kayit);

  @override
  int puan(Kayit kayit, VeriDeposu v) => 10;

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final sayi = v.modulKayitlari(id).length;
    return [
      Ozet('$sayi', 'bağış'),
      Ozet('${sayi * 3}', 'hastaya kadar'),
      Ozet(sayi == 0 ? '–' : '${kalanGun(v)} gün', 'sonraki bağışa'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) {
    if (v.modulKayitlari(id).isEmpty) return 'Henüz bağış kaydı yok';
    final kalan = kalanGun(v);
    return kalan > 0 ? 'Kan bağışına $kalan gün' : 'Bağış yapabilirsin';
  }

  @override
  double hedefIlerleme(VeriDeposu v) => beklemeDolanKisim(v);

  @override
  String hedefMetni(VeriDeposu v) {
    final sonraki = sonrakiUygunTarih(v);
    return sonraki == null ? '' : 'Sonraki uygun tarih: ${tarihYaz(sonraki)}';
  }

  @override
  String kayitAciklamasi(Kayit kayit) => 'Kan bağışı · ${kayit.tur}';
}

// ---------------------------------------------------------------------------
// Kan bağışı hesapları
// ---------------------------------------------------------------------------

/// Kayıtlar tarihe göre yeniden eskiye sıralı geldiği için ilki en son bağış.
DateTime? sonBagisTarihi(VeriDeposu v) {
  final liste = v.modulKayitlari('kan');
  return liste.isEmpty ? null : liste.first.tarih;
}

int bagisAraligi(VeriDeposu v) => v.kullanici?.kanAraligiGun ?? 120;

/// Sonraki uygun tarih = son bağış + 90 (erkek) ya da 120 (kadın) gün
DateTime? sonrakiUygunTarih(VeriDeposu v) {
  final son = sonBagisTarihi(v);
  if (son == null) return null;
  return sadeceGun(son).add(Duration(days: bagisAraligi(v)));
}

int kalanGun(VeriDeposu v) {
  final sonraki = sonrakiUygunTarih(v);
  if (sonraki == null) return 0;
  return max(0, gunFarki(DateTime.now(), sonraki));
}

/// Bekleme halkası = geçen gün / aralık
double beklemeDolanKisim(VeriDeposu v) {
  final son = sonBagisTarihi(v);
  if (son == null) return 1;
  return (gunFarki(son, DateTime.now()) / bagisAraligi(v)).clamp(0.0, 1.0);
}

/// Son 12 aydaki bağış sayısı (yıllık sınır uyarısı için).
int sonBirYildakiBagis(VeriDeposu v) {
  final siniri = DateTime.now().subtract(const Duration(days: 365));
  return v.modulKayitlari('kan').where((k) => k.tarih.isAfter(siniri)).length;
}
