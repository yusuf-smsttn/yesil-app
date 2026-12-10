import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/yardimci.dart';

/// Uygulamadaki hesapların dayandığı sabit değerler ve kaynakları.

// ---------------------------------------------------------------------------
// Geri dönüşüm türleri (EPA WARM ve Çevre ve Şehircilik Bakanlığı)
// ---------------------------------------------------------------------------

class AtikTuru {
  final String id;
  final String ad;
  final String birim;
  final IconData ikon;

  /// 1 birim teslimde önlenen kg CO2e. Katsayısı olmayan türlerde 0.
  final double co2Katsayisi;

  /// 1 birimin kirletebileceği su (litre). Yağ ve pil için.
  final double suLitre;
  final String kaynak;

  const AtikTuru({
    required this.id,
    required this.ad,
    required this.birim,
    required this.ikon,
    this.co2Katsayisi = 0,
    this.suLitre = 0,
    this.kaynak = '',
  });

  /// Formda ve listede gösterilen etki cümlesi.
  String etkiMetni(double miktar) {
    if (co2Katsayisi > 0) {
      return '${sayiYaz(miktar * co2Katsayisi, ondalik: 1)} kg CO2e önlendi';
    }
    if (suLitre > 0) {
      return '${sayiYaz(miktar * suLitre)} litre suyun kirlenmesi önlendi';
    }
    return '${sayiYaz(miktar, ondalik: 1)} $birim teslim edildi';
  }
}

/// 0,5 litrelik bir PET şişenin ağırlığı (kg). NIH NEMS, 500 mL PET şişe
/// için 13,3-26 g aralığı veriyor. Burada aralığın ortası, yaklaşık 20 g
/// kullanılıyor. Formda "şişe" seçilince adet bu değerle kiloya çevrilir.
const petSisesiKg = 0.020;

const atikTurleri = <AtikTuru>[
  AtikTuru(
    id: 'metal',
    ad: 'Metal ambalaj (alüminyum)',
    birim: 'kg',
    ikon: Icons.inventory_2,
    co2Katsayisi: 10.06,
    kaynak: 'EPA WARM v16',
  ),
  AtikTuru(
    id: 'kagit',
    ad: 'Kağıt ve karton',
    birim: 'kg',
    ikon: Icons.description,
    co2Katsayisi: 3.91,
    kaynak: 'EPA WARM v16, ÇŞB (1 ton kağıt = 17 ağaç)',
  ),
  AtikTuru(
    id: 'plastik',
    ad: 'Plastik ambalaj (PET)',
    birim: 'kg',
    ikon: Icons.local_drink,
    co2Katsayisi: 1.25,
    kaynak: 'EPA WARM v13',
  ),
  AtikTuru(
    id: 'cam',
    ad: 'Cam şişe',
    birim: 'kg',
    ikon: Icons.wine_bar,
    co2Katsayisi: 0.31,
    kaynak: 'EPA WARM v16',
  ),
  AtikTuru(
    id: 'yag',
    ad: 'Bitkisel atık yağ',
    birim: 'litre',
    ikon: Icons.oil_barrel,
    suLitre: 1000000,
    kaynak: 'ÇŞB: 1 litre atık yağ 1 milyon litre suyu kirletebilir',
  ),
  AtikTuru(
    id: 'pil',
    ad: 'Atık pil',
    birim: 'adet',
    ikon: Icons.battery_alert,
    suLitre: 600000,
    kaynak: 'ÇŞB: 1 pil 600 bin litre suyu kirletebilir',
  ),
  AtikTuru(
    id: 'eatik',
    ad: 'Elektronik atık',
    birim: 'adet',
    ikon: Icons.devices,
  ),
];

AtikTuru atikTuruBul(String id) =>
    atikTurleri.firstWhere((t) => t.id == id, orElse: () => atikTurleri.first);

// ---------------------------------------------------------------------------
// Teslim noktaları. Gerçek bir liste bulunana kadar örnek veri.
// QR içeriği: yesilyasam:nokta:NOKTA-01
// ---------------------------------------------------------------------------

class TeslimNoktasi {
  final String id;
  final String ad;
  final String konum;
  final List<String> turler;

  const TeslimNoktasi({
    required this.id,
    required this.ad,
    required this.konum,
    required this.turler,
  });

  String get qrIcerigi => 'yesilyasam:nokta:$id';
}

const teslimNoktalari = <TeslimNoktasi>[
  TeslimNoktasi(
    id: 'NOKTA-01',
    ad: 'Örnek nokta 1: Kampüs girişi',
    konum: 'Örnek veri',
    turler: ['kagit', 'plastik', 'metal', 'cam'],
  ),
  TeslimNoktasi(
    id: 'NOKTA-02',
    ad: 'Örnek nokta 2: Belediye kumbarası',
    konum: 'Örnek veri',
    turler: ['yag', 'pil', 'eatik'],
  ),
  TeslimNoktasi(
    id: 'NOKTA-03',
    ad: 'Örnek nokta 3: Market önü',
    konum: 'Örnek veri',
    turler: ['plastik', 'metal', 'pil'],
  ),
];

TeslimNoktasi? noktaBul(String? id) {
  for (final n in teslimNoktalari) {
    if (n.id == id) return n;
  }
  return null;
}

/// QR'dan okunan metni noktaya çevirir. Bizim QR'ımız değilse null döner.
TeslimNoktasi? qrdanNokta(String metin) {
  const onEk = 'yesilyasam:nokta:';
  if (!metin.startsWith(onEk)) return null;
  return noktaBul(metin.substring(onEk.length));
}

// ---------------------------------------------------------------------------
// Ulaşım katsayıları (kg CO2e / km, DESNZ 2026)
// ---------------------------------------------------------------------------

const arabaKatsayisi = 0.16152; // benzinli araba, tek kişi
const otobusKatsayisi = 0.10151; // şehir içi otobüs, yolcu başına
const trenKatsayisi = 0.03092; // tren, yolcu başına

// ---------------------------------------------------------------------------
// Kaynaklar (Hesabım > Kaynaklarımız)
// ---------------------------------------------------------------------------

class Kaynak {
  final String konu;
  final String ad;
  final String adres;
  const Kaynak(this.konu, this.ad, this.adres);
}

const kaynaklar = <Kaynak>[
  Kaynak(
    'Sigara bırakma sonrası iyileşme çizelgesi',
    'WHO, Health benefits of smoking cessation',
    'https://www.who.int/news-room/q-a-detail/health-benefits-of-smoking-cessation',
  ),
  Kaynak(
    'ALO 171 Sigara Bırakma Danışma Hattı',
    'Habertürk, ALO 171 haberi',
    'https://yerel-haberler.haberturk.com/ankara-haberleri/alo-171-sigarayi-birakmak-isteyenleri-bir-yil-boyunca-yakindan-takip-ediyor-40517772',
  ),
  Kaynak(
    'Bağışlar arası süre (90 / 120 gün)',
    'Acıbadem, kan bağışı rehberi',
    'https://www.acibadem.com.tr/hayat/kan-bagisi-yapmadan-bu-rehberi-okuyun/',
  ),
  Kaynak(
    'Yıllık sınır ve bağış sonrası dikkat edilecekler',
    'Hacettepe Halk Sağlığı, kan bağışı broşürü',
    'https://halksagligi.hacettepe.edu.tr/duyurular/halkayonelik/kanbagis2020.pdf',
  ),
  Kaynak(
    '1 ünite kanın 3 hastaya ulaşması',
    'TÜBİTAK, Bir Ünite Kan Verin 3 Can Kurtarın',
    'https://tubitak.gov.tr/tr/haber/bir-unite-kan-verin-3-can-kurtarin',
  ),
  Kaynak(
    'Plazma ve alyuvarların yenilenme süresi',
    'Stanford Blood Center',
    'https://stanfordbloodcenter.org/pulse-spring23-what-really-happens-to-your-body-after-you-donate-blood-effects-risks-and-recovery/',
  ),
  Kaynak(
    'Alüminyum, kağıt ve cam CO2 katsayıları',
    'EPA WARM v16',
    'https://www.epa.gov/system/files/documents/2023-12/warm_containers_packaging_and_non-durable_goods_materials_v16_dec.pdf',
  ),
  Kaynak(
    'PET CO2 katsayısı',
    'EPA WARM v13, Plastics',
    'https://archive.epa.gov/epawaste/conserve/tools/warm/pdfs/Plastics.pdf',
  ),
  Kaynak(
    'Kağıt ve ağaç eşdeğerliği, pil ve atık yağın su kirliliği',
    'Çevre ve Şehircilik Bakanlığı, Sıfır Atık',
    'https://webdosya.csb.gov.tr/db/malatya/haberler/sifir-atik--8230-17759-20190207160318.pdf',
  ),
  Kaynak(
    'Ulaşım CO2 katsayıları (DESNZ 2026)',
    'greencalculus, Carbon footprint of transport',
    'https://greencalculus.com/guides/carbon-footprint-of-transport/',
  ),
  Kaynak(
    '0,5 litrelik PET şişenin ağırlığı (13,3-26 g)',
    'NIH NEMS, PET Water Bottle Impact',
    'https://nems.nih.gov/sustain/Pages/PETWaterBottleImpact.aspx',
  ),
];
