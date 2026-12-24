import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/yardimci.dart';

/// Uygulamadaki hesapların dayandığı sabit değerler ve kaynakları.

/// Hesabım > Hakkında'da görünen sürüm. pubspec.yaml ile aynı olmalı.
const uygulamaSurumu = '1.1.1';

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

  /// Tek bir boş içecek ambalajı: adı, hacmi ve ağırlığı (g). Yalnız adetle
  /// sayılabilen türlerde dolu (alüminyum kutu, PET şişe, cam şişe).
  /// Ağırlıklar Ball/Sphera yaşam döngüsü raporu, Tablo 5'ten.
  final String adetBirimi;
  final String adetHacmi;
  final double adetGram;

  const AtikTuru({
    required this.id,
    required this.ad,
    required this.birim,
    required this.ikon,
    this.co2Katsayisi = 0,
    this.suLitre = 0,
    this.kaynak = '',
    this.adetBirimi = '',
    this.adetHacmi = '',
    this.adetGram = 0,
  });

  double get adetKg => adetGram / 1000;
  bool get adetleSayilir => adetGram > 0;

  /// Formda ve listede gösterilen etki cümlesi.
  String etkiMetni(double miktar) {
    if (co2Katsayisi > 0) {
      return '${co2Yaz(miktar * co2Katsayisi)} CO2e önlendi';
    }
    if (suLitre > 0) {
      return '${sayiYaz(miktar * suLitre)} litre suyun kirlenmesi önlendi';
    }
    return '${kisaSayi(miktar)} $birim teslim edildi';
  }
}

const atikTurleri = <AtikTuru>[
  AtikTuru(
    id: 'metal',
    ad: 'Metal ambalaj (alüminyum)',
    birim: 'kg',
    ikon: Icons.inventory_2,
    co2Katsayisi: 10.06,
    kaynak: 'EPA WARM v16',
    adetBirimi: 'kutu',
    adetHacmi: '0,33 L',
    adetGram: 9.43,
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
    adetBirimi: 'şişe',
    adetHacmi: '0,5 L',
    adetGram: 20,
  ),
  AtikTuru(
    id: 'cam',
    ad: 'Cam şişe',
    birim: 'kg',
    ikon: Icons.wine_bar,
    co2Katsayisi: 0.31,
    kaynak: 'EPA WARM v16',
    adetBirimi: 'şişe',
    adetHacmi: '0,25 L',
    adetGram: 170,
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
// Depozito iadesi (DOA). 1 Temmuz 2026'dan beri depozito işaretli boş pet, cam
// ve alüminyum içecek ambalajı iade noktasına verilince ambalaj başına
// 1 TL geri alınıyor.
// ---------------------------------------------------------------------------

const depozitoTutari = 1.0;

/// Gerçek iade noktalarının haritalı listesi. Uygulamadan bu sayfa açılır.
const iadeNoktasiAdresi = 'https://doa.gov.tr/ambalaj-iadesi-nereye-yapilir';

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

// Düğmelerden de açılan kaynakların kendi adı var. Listedeki sırası değişse
// bile düğme doğru sayfayı açar.
const kaynakWho = Kaynak(
  'Sigara bırakma sonrası iyileşme çizelgesi',
  'WHO, Health benefits of smoking cessation',
  'https://www.who.int/news-room/q-a-detail/health-benefits-of-smoking-cessation',
);

const kaynakHse = Kaynak(
  'İçme isteğinin süresi (3-5 dakika) ve baş etme yolları',
  'HSE İrlanda, Cravings and withdrawal',
  'https://www.hse.ie/living-well/quit-smoking/get-help-to-quit/cravings-withdrawal/',
);

const kaynakKizilay = Kaynak(
  'Bağışlar arası süre (erkek 90 gün / yılda 4, kadın 120 gün / yılda 3)',
  'Türk Kızılay, kanver.org',
  'https://www.kanver.org/',
);

const kaynakUlasim = Kaynak(
  'Ulaşım CO2 katsayıları (DESNZ 2026)',
  'greencalculus, Carbon footprint of transport',
  'https://greencalculus.com/guides/carbon-footprint-of-transport/',
);

const kaynakDoa = Kaynak(
  'Depozitolu ambalajlar ve iade noktaları',
  'DOA, Ambalaj iadesi nereye yapılır?',
  iadeNoktasiAdresi,
);

const kaynaklar = <Kaynak>[
  kaynakWho,
  kaynakHse,
  Kaynak(
    'ALO 171 Sigara Bırakma Danışma Hattı',
    'Habertürk, ALO 171 haberi',
    'https://yerel-haberler.haberturk.com/ankara-haberleri/alo-171-sigarayi-birakmak-isteyenleri-bir-yil-boyunca-yakindan-takip-ediyor-40517772',
  ),
  kaynakKizilay,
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
    'Boş kutu ve şişe ağırlıkları (Tablo 5)',
    'Sphera, Ball için içecek ambalajı yaşam döngüsü raporu',
    'https://www.ball.com/getattachment/bfddd3a9-4afd-4d84-85b8-caec0b7fc5fd/EU-Regional-report-excerpt-of-Ball-Comparative-LCA-report.pdf',
  ),
  Kaynak(
    '0,5 litrelik PET şişenin ağırlığı (13,3-26 g)',
    'NIH NEMS, PET Water Bottle Impact',
    'https://nems.nih.gov/sustain/Pages/PETWaterBottleImpact.aspx',
  ),
  kaynakDoa,
  Kaynak(
    'Depozito tutarı (ambalaj başına 1 TL)',
    'NTV, 1 şişe 1 TL bugün devreye girdi',
    'https://www.ntv.com.tr/ntvpara/1-sise-1-tl-bugun-devreye-girdi-1730890',
  ),
  kaynakUlasim,
];
