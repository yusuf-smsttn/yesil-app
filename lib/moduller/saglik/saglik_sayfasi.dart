import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
import 'package:yesil_app/servisler/adim_servisi.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/saglik_baglantisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/widgetlar/su_bardagi.dart';
import 'package:yesil_app/yardimci.dart';

class SaglikSayfasi extends StatefulWidget {
  const SaglikSayfasi({super.key});

  @override
  State<SaglikSayfasi> createState() => _SaglikSayfasiState();
}

class _SaglikSayfasiState extends State<SaglikSayfasi> {
  bool? _adimIzni;

  /// Health Connect telefonda var mı, izin verildi mi? İkisi de sonradan
  /// öğrenildiği için başta false.
  bool _hcVar = false;
  bool _hcIzni = false;

  @override
  void initState() {
    super.initState();
    adimServisi.izinVarMi().then((izin) {
      if (mounted) setState(() => _adimIzni = izin);
    });
    _healthConnectKontrol();
  }

  Future<void> _healthConnectKontrol() async {
    final hcVar = await saglikBaglantisi.varMi();
    final izin = await saglikBaglantisi.izinVarMi();
    if (!mounted) return;
    setState(() {
      _hcVar = hcVar;
      _hcIzni = izin;
    });
  }

  Future<void> _healthConnectBaglan() async {
    final izin = await saglikBaglantisi.izinIste();
    if (!mounted) return;
    setState(() => _hcIzni = izin);
    if (izin) {
      adimServisi.saglikBaglantisindanOku(gecmisDahil: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bağlanmadı. Adımlar sensörden sayılmaya devam eder.'),
        ),
      );
    }
  }

  Future<void> _adimSayariAc() async {
    final izin = await adimServisi.izinIsteVeBaslat();
    if (!mounted) return;
    setState(() => _adimIzni = izin);
    if (izin && (veri.kullanici?.hedefBildirim ?? true)) {
      bildirimServisi.izinIste();
    }
    if (!izin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İzin verilmedi. Yürüyüşü km olarak elle girebilirsin.'),
        ),
      );
    }
  }

  void _su(int ml) {
    final simdi = veri.bugun.suMl;
    if (ml < 0 && simdi + ml < 0) return;
    veri.gunlukGuncelle(DateTime.now(), {'suMl': FieldValue.increment(ml)});
  }

  Future<void> _kmEkle(String alan, String ad) async {
    final km = await sayiSor(
      context,
      baslik: '$ad (km)',
      birim: 'km',
      enAz: 0.1,
      enCok: 300,
    );
    if (km == null) return;
    veri.gunlukGuncelle(DateTime.now(), {alan: FieldValue.increment(km)});
  }

  @override
  Widget build(BuildContext context) {
    // merge: hem veri değişince hem de her adımda bu ekran yenilenir.
    return ListenableBuilder(
      listenable: Listenable.merge([veri, veri.adimDinleyici]),
      builder: (context, _) {
        final k = veri.kullanici;
        final b = veri.bugun;
        final adimHedefi = k?.adimHedefi ?? 8000;
        final suHedefi = k?.suHedefiMl ?? 2000;
        final adimUzunlugu = k?.adimUzunlugu ?? 0.75;
        final adimKm = b.adim * adimUzunlugu / 1000;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Sağlıklı Yaşam ve Ulaşım'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ------------------------------------------------- adım
              Kart(
                renk: Renkler.saglik,
                gecis: modulGecisi(Renkler.saglik),
                yariCap: 28,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      height: 110,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 110,
                            height: 110,
                            child: CircularProgressIndicator(
                              value: adimHedefi <= 0
                                  ? 0.0
                                  : (b.adim / adimHedefi).clamp(0.0, 1.0),
                              strokeWidth: 10,
                              color: Colors.white,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                sayiYaz(b.adim),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'adım',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hedef: ${sayiYaz(adimHedefi)} adım',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '≈ ${sayiYaz(adimKm, ondalik: 1)} km',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 8),
                          if (_adimIzni == false)
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Renkler.saglik,
                              ),
                              onPressed: _adimSayariAc,
                              child: const Text('Adım sayarı aç'),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_adimIzni == true)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: const Text(
                                      'Adım sensörü aktif',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                const Text(
                                  'Adımlar telefonun sensöründen gelir.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (_hcVar) ...[
                const SizedBox(height: 12),
                _HealthConnectKarti(
                  bagli: _hcIzni,
                  onBaglan: _healthConnectBaglan,
                ),
              ],

              // ---------------------------------------------------- su
              const BolumBasligi('Su'),
              Kart(
                child: Row(
                  children: [
                    SuBardagi(oran: suHedefi <= 0 ? 0.0 : b.suMl / suHedefi),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${sayiYaz(b.suMl)} ml',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            b.suMl >= suHedefi
                                ? 'Bugünkü hedef tamam'
                                : 'Hedefe ${sayiYaz(suHedefi - b.suMl)} ml kaldı',
                            style: TextStyle(
                              fontSize: 13,
                              color: solukRenk(context),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              FilledButton(
                                onPressed: () => _su(250),
                                child: const Text('+250 ml'),
                              ),
                              IconButton(
                                tooltip: '250 ml geri al',
                                onPressed:
                                    b.suMl > 0 ? () => _su(-250) : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ----------------------------------------------- ulaşım
              const BolumBasligi('Bugün araba yerine'),
              Kart(
                child: Column(
                  children: [
                    _UlasimSatiri(
                      ikon: Icons.directions_walk,
                      ad: 'Yürüyüş',
                      km: adimKm + b.yuruyusKm,
                      aciklama: 'Adımlardan ${sayiYaz(adimKm, ondalik: 1)} km '
                          '+ elle ${sayiYaz(b.yuruyusKm, ondalik: 1)} km',
                      onEkle: () => _kmEkle('yuruyusKm', 'Yürüyüş'),
                    ),
                    _UlasimSatiri(
                      ikon: Icons.directions_bike,
                      ad: 'Bisiklet',
                      km: b.bisikletKm,
                      onEkle: () => _kmEkle('bisikletKm', 'Bisiklet'),
                    ),
                    _UlasimSatiri(
                      ikon: Icons.directions_bus,
                      ad: 'Toplu taşıma',
                      km: b.toplutasimaKm,
                      onEkle: () => _kmEkle('toplutasimaKm', 'Toplu taşıma'),
                    ),
                  ],
                ),
              ),

              // ---------------------------------------------------- CO2
              const BolumBasligi('Önlenen CO2'),
              Kart(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SayiKutusu(
                            deger: co2Yaz(gunlukOnlenenCo2(b, adimUzunlugu)),
                            etiket: 'bugün',
                            renk: Renkler.saglik,
                          ),
                        ),
                        Expanded(
                          child: SayiKutusu(
                            deger: co2Yaz(buAyOnlenenCo2(veri)),
                            etiket: 'bu ay',
                            renk: Renkler.saglik,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Önlenen CO2 = km x (benzinli araba - seçilen yol). '
                      'Katsayılar: araba 0,16152, otobüs 0,10151 kg/km, '
                      'yürüyüş ve bisiklet 0 (DESNZ 2026). Araba değeri tek '
                      'yolcu varsaydığı için sonuç bir üst sınırdır.',
                      style: TextStyle(fontSize: 12, color: solukRenk(context)),
                    ),
                    TextButton(
                      onPressed: () => baglantiAc(kaynakUlasim.adres),
                      child: const Text('Kaynağı aç'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

/// Health Connect bağlantısı: bağlı değilse açıklama ve düğme, bağlıysa
/// kısa bir bilgi satırı.
class _HealthConnectKarti extends StatelessWidget {
  final bool bagli;
  final VoidCallback onBaglan;

  const _HealthConnectKarti({required this.bagli, required this.onBaglan});

  @override
  Widget build(BuildContext context) {
    return Kart(
      child: Row(
        children: [
          IkonDairesi(
            ikon: bagli ? Icons.check_rounded : Icons.sync_rounded,
            renk: Renkler.saglik,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bagli ? 'Health Connect bağlı' : 'Health Connect',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  bagli
                      ? 'Sensörün kaçırdığı adımlar telefonun sağlık '
                          'kaydından tamamlanıyor.'
                      : 'Uygulama kapalıyken atılan adımlar telefonun sağlık '
                          'kaydından tamamlanır. Yalnız adım sayısı okunur.',
                  style: TextStyle(fontSize: 12, color: solukRenk(context)),
                ),
              ],
            ),
          ),
          if (!bagli) ...[
            const SizedBox(width: 8),
            FilledButton(onPressed: onBaglan, child: const Text('Bağlan')),
          ],
        ],
      ),
    );
  }
}

class _UlasimSatiri extends StatelessWidget {
  final IconData ikon;
  final String ad;
  final double km;
  final String? aciklama;
  final VoidCallback onEkle;

  const _UlasimSatiri({
    required this.ikon,
    required this.ad,
    required this.km,
    required this.onEkle,
    this.aciklama,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: IkonDairesi(ikon: ikon, renk: Renkler.saglik),
      title: Text('$ad · ${sayiYaz(km, ondalik: 1)} km'),
      subtitle: aciklama == null ? null : Text(aciklama!),
      trailing: TextButton(onPressed: onEkle, child: const Text('+ km')),
    );
  }
}
