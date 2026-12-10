/// kullanicilar/{uid}/gunluk/{yyyy-aa-gg}: Sağlıklı Yaşam modülünün günlük değerleri.
class Gunluk {
  final int adim;

  /// Adım sensörünün günün başındaki değeri. Sensör telefon açıldığından
  /// beri toplam adımı verdiği için günlük adım = sensör - bu değer.
  final int? adimBaslangic;
  final int suMl;
  final double yuruyusKm;
  final double bisikletKm;
  final double toplutasimaKm;

  const Gunluk({
    this.adim = 0,
    this.adimBaslangic,
    this.suMl = 0,
    this.yuruyusKm = 0,
    this.bisikletKm = 0,
    this.toplutasimaKm = 0,
  });

  factory Gunluk.haritadan(Map<String, dynamic> d) {
    return Gunluk(
      adim: (d['adim'] as num?)?.toInt() ?? 0,
      adimBaslangic: (d['adimBaslangic'] as num?)?.toInt(),
      suMl: (d['suMl'] as num?)?.toInt() ?? 0,
      yuruyusKm: (d['yuruyusKm'] as num?)?.toDouble() ?? 0,
      bisikletKm: (d['bisikletKm'] as num?)?.toDouble() ?? 0,
      toplutasimaKm: (d['toplutasimaKm'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Sensörden gelen adımların km karşılığı ile elle girilen yürüyüş toplamı.
  double yuruyusToplamKm(double adimUzunlugu) =>
      yuruyusKm + adim * adimUzunlugu / 1000;
}
