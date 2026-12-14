/// kullanicilar/{uid}/gunluk/{yyyy-aa-gg}: Sağlıklı Yaşam modülünün günlük değerleri.
class Gunluk {
  final int adim;

  /// Adım sensörünün günün başındaki değeri. Sensör telefon açıldığından
  /// beri toplam adımı verdiği için günlük adım = sensör - bu değer.
  final int? adimBaslangic;

  /// O gün Firestore'a yazılan son sensör değeri. Ertesi gün uygulama ilk
  /// açıldığında başlangıç olarak bu kullanılır. Böylece uygulamayı açmadan
  /// önce atılan adımlar da sayılır.
  final int? adimSonSensor;
  final int suMl;
  final double yuruyusKm;
  final double bisikletKm;
  final double toplutasimaKm;

  /// Aynı gün içinde uygulama kapatılıp tekrar açılınca hedef bildirimi
  /// yeniden gitmesin diye Firestore'da saklanır.
  final bool adimHedefBildirildi;
  final bool suHedefBildirildi;

  const Gunluk({
    this.adim = 0,
    this.adimBaslangic,
    this.adimSonSensor,
    this.suMl = 0,
    this.yuruyusKm = 0,
    this.bisikletKm = 0,
    this.toplutasimaKm = 0,
    this.adimHedefBildirildi = false,
    this.suHedefBildirildi = false,
  });

  factory Gunluk.haritadan(Map<String, dynamic> d) {
    return Gunluk(
      adim: (d['adim'] as num?)?.toInt() ?? 0,
      adimBaslangic: (d['adimBaslangic'] as num?)?.toInt(),
      adimSonSensor: (d['adimSonSensor'] as num?)?.toInt(),
      suMl: (d['suMl'] as num?)?.toInt() ?? 0,
      yuruyusKm: (d['yuruyusKm'] as num?)?.toDouble() ?? 0,
      bisikletKm: (d['bisikletKm'] as num?)?.toDouble() ?? 0,
      toplutasimaKm: (d['toplutasimaKm'] as num?)?.toDouble() ?? 0,
      adimHedefBildirildi: d['adimHedefBildirildi'] as bool? ?? false,
      suHedefBildirildi: d['suHedefBildirildi'] as bool? ?? false,
    );
  }

  /// Sensörden gelen adımların km karşılığı ile elle girilen yürüyüş toplamı.
  double yuruyusToplamKm(double adimUzunlugu) =>
      yuruyusKm + adim * adimUzunlugu / 1000;
}
