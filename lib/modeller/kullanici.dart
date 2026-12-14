/// kullanicilar/{uid} belgesindeki profil ve hedefler.
class Kullanici {
  final String ad;
  final String eposta;

  /// 'kadin', 'erkek' ya da boş
  final String cinsiyet;
  final String kanGrubu;
  final String odakModul;
  final int suHedefiMl;
  final int adimHedefi;

  /// Metre cinsinden. Ölçülmezse 0,75 m varsayılır.
  final double adimUzunlugu;
  final bool kurulumTamam;

  /// Görünüm: 'sistem' (telefona göre), 'acik' ya da 'koyu'
  final String tema;

  /// Kan bağışı bekleme süresi dolunca bildirim gelsin mi
  final bool kanHatirlatma;

  /// Günlük adım, su ve Yaşam Ormanı seviye bildirimleri gelsin mi
  final bool hedefBildirim;

  /// Her akşam 20.00'da su ve iyilik kaydı hatırlatması gelsin mi
  final bool gunlukHatirlatma;

  const Kullanici({
    this.ad = '',
    this.eposta = '',
    this.cinsiyet = '',
    this.kanGrubu = '',
    this.odakModul = 'sigara',
    this.suHedefiMl = 2000,
    this.adimHedefi = 8000,
    this.adimUzunlugu = 0.75,
    this.kurulumTamam = false,
    this.tema = 'sistem',
    this.kanHatirlatma = true,
    this.hedefBildirim = true,
    this.gunlukHatirlatma = false,
  });

  factory Kullanici.haritadan(Map<String, dynamic> d) {
    return Kullanici(
      ad: d['ad'] as String? ?? '',
      eposta: d['eposta'] as String? ?? '',
      cinsiyet: d['cinsiyet'] as String? ?? '',
      kanGrubu: d['kanGrubu'] as String? ?? '',
      odakModul: d['odakModul'] as String? ?? 'sigara',
      suHedefiMl: (d['suHedefiMl'] as num?)?.toInt() ?? 2000,
      adimHedefi: (d['adimHedefi'] as num?)?.toInt() ?? 8000,
      adimUzunlugu: (d['adimUzunlugu'] as num?)?.toDouble() ?? 0.75,
      kurulumTamam: d['kurulumTamam'] as bool? ?? false,
      tema: d['tema'] as String? ?? 'sistem',
      kanHatirlatma: d['kanHatirlatma'] as bool? ?? true,
      hedefBildirim: d['hedefBildirim'] as bool? ?? true,
      gunlukHatirlatma: d['gunlukHatirlatma'] as bool? ?? false,
    );
  }

  /// Bağışlar arası en az süre: erkekte 90, kadında 120 gün (Acıbadem).
  /// Cinsiyet girilmemişse güvenli tarafta kalınır.
  int get kanAraligiGun => cinsiyet == 'erkek' ? 90 : 120;

  /// Yıllık bağış sınırı: erkekte 4, kadında 3 (Hacettepe).
  int get yillikKanSiniri => cinsiyet == 'erkek' ? 4 : 3;

  /// Hesabım'da gösterilen görünüm adı.
  String get temaAdi {
    switch (tema) {
      case 'acik':
        return 'Açık';
      case 'koyu':
        return 'Koyu';
      default:
        return 'Telefona göre';
    }
  }

  /// Hesabım'da gösterilen cinsiyet. Firestore'da 'kadin', 'erkek' ya da
  /// boş metin olarak duruyor.
  String get cinsiyetAdi {
    switch (cinsiyet) {
      case 'kadin':
        return 'Kadın';
      case 'erkek':
        return 'Erkek';
      default:
        return 'Belirtilmedi';
    }
  }
}
