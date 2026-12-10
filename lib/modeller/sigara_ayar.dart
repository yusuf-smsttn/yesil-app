import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:yesil_app/yardimci.dart';

/// kullanicilar/{uid}/sigara/ayar belgesi.
/// Sayılar saklanmaz, her açılışta bırakma tarihinden hesaplanır.
class SigaraAyar {
  final DateTime birakmaGunu;

  /// Şu anki serinin başladığı an. "İçtim" denince sıfırlanır.
  final DateTime seriBaslangici;

  /// Önceki serilerde birikmiş sigarasız günler. Puan ve para silinmesin diye.
  final int oncekiSeriGunleri;
  final int gunlukAdet;
  final int paketAdedi;
  final double paketFiyati;
  final String hedefAdi;
  final double hedefTutari;
  final int atlatilanKriz;

  const SigaraAyar({
    required this.birakmaGunu,
    required this.seriBaslangici,
    this.oncekiSeriGunleri = 0,
    required this.gunlukAdet,
    this.paketAdedi = 20,
    required this.paketFiyati,
    this.hedefAdi = '',
    this.hedefTutari = 0,
    this.atlatilanKriz = 0,
  });

  Map<String, dynamic> haritaya() => {
        'birakmaGunu': Timestamp.fromDate(birakmaGunu),
        'seriBaslangici': Timestamp.fromDate(seriBaslangici),
        'oncekiSeriGunleri': oncekiSeriGunleri,
        'gunlukAdet': gunlukAdet,
        'paketAdedi': paketAdedi,
        'paketFiyati': paketFiyati,
        'hedefAdi': hedefAdi,
        'hedefTutari': hedefTutari,
        'atlatilanKriz': atlatilanKriz,
      };

  factory SigaraAyar.haritadan(Map<String, dynamic> d) {
    DateTime tarih(Object? deger) =>
        deger is Timestamp ? deger.toDate() : DateTime.now();
    return SigaraAyar(
      birakmaGunu: tarih(d['birakmaGunu']),
      seriBaslangici: tarih(d['seriBaslangici'] ?? d['birakmaGunu']),
      oncekiSeriGunleri: (d['oncekiSeriGunleri'] as num?)?.toInt() ?? 0,
      gunlukAdet: (d['gunlukAdet'] as num?)?.toInt() ?? 0,
      paketAdedi: (d['paketAdedi'] as num?)?.toInt() ?? 20,
      paketFiyati: (d['paketFiyati'] as num?)?.toDouble() ?? 0,
      hedefAdi: d['hedefAdi'] as String? ?? '',
      hedefTutari: (d['hedefTutari'] as num?)?.toDouble() ?? 0,
      atlatilanKriz: (d['atlatilanKriz'] as num?)?.toInt() ?? 0,
    );
  }

  // Aşağıdakiler getter: alan gibi okunur (ayar.birikenPara) ama her
  // okunuşta yeniden hesaplanır. Bu yüzden gün geçtikçe sayılar kendiliğinden
  // güncel kalır, Firestore'a ayrıca yazmaya gerek yok.

  /// Gün = bugün - serinin başladığı gün
  int get seriGun => max(0, gunFarki(seriBaslangici, DateTime.now()));

  int get toplamSigarasizGun => oncekiSeriGunleri + seriGun;

  /// İçilmeyen sigara = gün x günlük adet
  int get icilmeyenSigara => toplamSigarasizGun * gunlukAdet;

  /// Biriken para = içilmeyen sigara / paketteki adet x paket fiyatı
  double get birikenPara =>
      paketAdedi == 0 ? 0 : icilmeyenSigara / paketAdedi * paketFiyati;

  double get hedefIlerleme =>
      hedefTutari <= 0 ? 0 : (birikenPara / hedefTutari).clamp(0.0, 1.0);

  /// WHO çizelgesi için son sigaradan beri geçen süre.
  Duration get gecenSure {
    final fark = DateTime.now().difference(seriBaslangici);
    return fark.isNegative ? Duration.zero : fark;
  }
}
