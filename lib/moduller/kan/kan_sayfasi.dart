import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/kan/kan_formu.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

class KanSayfasi extends StatelessWidget {
  const KanSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final bagislar = veri.modulKayitlari('kan');
        final kalan = kalanGun(veri);
        final sonraki = sonrakiUygunTarih(veri);
        final yillik = sonBirYildakiBagis(veri);
        final sinir = veri.kullanici?.yillikKanSiniri ?? 3;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kan Bağışı'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Renkler.kan,
            foregroundColor: Colors.white,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const KanFormu()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Yeni bağış kaydet'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              // --------------------------------------- bekleme halkası
              Kart(
                renk: Renkler.kan,
                gecis: modulGecisi(Renkler.kan),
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
                              value: beklemeDolanKisim(veri),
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
                                bagislar.isEmpty ? '–' : '$kalan',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'gün',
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
                            bagislar.isEmpty
                                ? 'İlk bağışını kaydet'
                                : kalan > 0
                                    ? 'Sonraki bağışa kalan süre'
                                    : 'Bağış yapabilirsin',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sonraki == null
                                ? 'Halka, bekleme süresinin dolan kısmını '
                                    'gösterir.'
                                : 'Uygun tarih: ${tarihYaz(sonraki)}\n'
                                    'Halka, bekleme süresinin dolan kısmı.',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // --------------------------------------- hatırlatma bildirimi
              Kart(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    const IkonDairesi(
                      ikon: Icons.notifications_active,
                      renk: Renkler.kan,
                      boyut: 36,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        !(veri.kullanici?.kanHatirlatma ?? true)
                            ? 'Hatırlatma kapalı. Hesabım sekmesinden açabilirsin.'
                            : sonraki == null || kalan == 0
                                ? 'Bekleme süresi dolunca bildirim gelir.'
                                : 'Hatırlatma: ${tarihYaz(sonraki)}, saat 10.00',
                      ),
                    ),
                    TextButton(
                      onPressed: bildirimServisi.denemeGonder,
                      child: const Text('Dene'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Kart(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SayiKutusu(
                        deger: '${bagislar.length}',
                        etiket: 'toplam bağış',
                        renk: Renkler.kan,
                      ),
                    ),
                    Expanded(
                      child: SayiKutusu(
                        deger: '${bagislar.length * 3}',
                        etiket: 'hastaya kadar ulaşmış olabilir',
                        renk: Renkler.kan,
                      ),
                    ),
                  ],
                ),
              ),
              if (yillik >= sinir - 1 && bagislar.isNotEmpty) ...[
                const SizedBox(height: 12),
                Kart(
                  renk: Renkler.kan.withValues(alpha: 0.12),
                  child: Text(
                    'Son 12 ayda $yillik bağış yaptın. Yıllık sınır '
                    '$sinir ünite (Hacettepe). Yeni bağıştan önce hekime danış.',
                  ),
                ),
              ],
              const BolumBasligi('Kanın bileşenleri'),
              const _Bilesenler(),
              const BolumBasligi('Bağış sonrası'),
              const _BagisSonrasi(),
              BolumBasligi(
                'Bağış geçmişi',
                sag: TextButton(
                  onPressed: () => baglantiAc(kaynakKizilay.adres),
                  child: const Text('Kaynak: Kızılay'),
                ),
              ),
              Kart(
                child: bagislar.isEmpty
                    ? const BosDurum(
                        ikon: Icons.bloodtype,
                        metin: 'Henüz bağış kaydın yok.',
                      )
                    : Column(
                        children: [
                          for (final k in bagislar)
                            KayitSatiri(kayit: k, menulu: true),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                'Bağışa uygunluk kararını Kızılay hekimi verir, uygulama '
                'sadece hatırlatır. 1 ünite kan 3 hastaya kadar ulaşabilir '
                '(TÜBİTAK).',
                style: TextStyle(color: solukRenk(context), fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Alyuvar, trombosit ve plazma kutuları. Dokunulanın açıklaması görünür.
class _Bilesenler extends StatefulWidget {
  const _Bilesenler();

  @override
  State<_Bilesenler> createState() => _BilesenlerState();
}

class _BilesenlerState extends State<_Bilesenler> {
  int _secili = 0;

  static const _bilesenler = [
    _Madde(Icons.bloodtype, 'Alyuvar', 'Vücuda oksijen taşır.'),
    _Madde(Icons.bloodtype, 'Trombosit', 'Kanamayı durdurur.'),
    _Madde(
      Icons.bloodtype,
      'Plazma',
      'Kanın sıvı kısmıdır, besin ve proteinleri taşır.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < _bilesenler.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(_bilesenler[i].baslik),
                      selected: _secili == i,
                      onSelected: (_) => setState(() => _secili = i),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_bilesenler[_secili].metin),
        ],
      ),
    );
  }
}

class _BagisSonrasi extends StatelessWidget {
  const _BagisSonrasi();

  static const _maddeler = [
    _Madde(Icons.local_drink, '', 'İlk 4 saat fazladan sıvı al.'),
    _Madde(
      Icons.back_hand,
      '',
      'Bağış yaptığın kolla aynı gün ağır kaldırma.',
    ),
    _Madde(Icons.fitness_center, '', '1 gün spora ara ver (Hacettepe).'),
    _Madde(
      Icons.autorenew,
      '',
      'Plazma birkaç günde, alyuvarlar 4–8 haftada yenilenir '
          '(Stanford Blood Center).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Kart(
      child: Column(
        children: [
          for (final m in _maddeler)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  IkonDairesi(ikon: m.ikon, renk: Renkler.kan, boyut: 34),
                  const SizedBox(width: 12),
                  Expanded(child: Text(m.metin)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Ekrandaki küçük bilgi maddelerinden biri: ikon, başlık ve metin.
/// Sabit (const) listelerde kullanılabilsin diye yapıcı metodu const.
class _Madde {
  final IconData ikon;
  final String baslik;
  final String metin;

  const _Madde(this.ikon, this.baslik, this.metin);
}
