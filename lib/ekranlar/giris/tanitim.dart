import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// 3 adımlı kısa uygulama rehberi. Giriş ekranından ve Hesabım sekmesinden
/// açılabilir; sağa-sola kaydırılarak gezilir.
class TanitimEkrani extends StatefulWidget {
  const TanitimEkrani({super.key});

  @override
  State<TanitimEkrani> createState() => _TanitimEkraniState();
}

class _TanitimEkraniState extends State<TanitimEkrani> {
  final _sayfa = PageController();
  int _aktif = 0;

  static const _adimlar = [
    (
      rozet: 'DOĞAYA VE KENDİNE İYİ BAK',
      baslik: 'Küçük Adımlarla Büyük İyilikler Biriktir',
      aciklama: 'Sigarasız günlerini, günlük su ve adım hedeflerini, '
          'geri dönüşüm teslimlerini tek yerde, baskı kurmayan sade bir '
          'asistanla takip et.',
      ikon: Icons.eco_rounded,
      renk: Renkler.ana,
    ),
    (
      rozet: 'TOPLUMSAL DAYANIŞMA',
      baslik: 'Kan Bağışı, Paylaşım ve Gönüllülük',
      aciklama: 'Kızılay aralığına göre sonraki kan bağışı tarihini takip et, '
          'hatırlatma al; kullanmadığın kitap ve eşyaları yeni sahipleriyle '
          'buluştur.',
      ikon: Icons.volunteer_activism_rounded,
      renk: Renkler.kan,
    ),
    (
      rozet: 'ŞEFFAF KAZANIMLAR',
      baslik: 'Somut Etkini Gör ve Raporla',
      aciklama: 'Önlediğin CO2 miktarını, 10 aşamalı Yaşam Ormanı gelişimini '
          've 12 aylık istatistiğini incele; tek dokunuşla aylık PDF raporunu '
          'paylaş.',
      ikon: Icons.forest_rounded,
      renk: Renkler.saglik,
    ),
  ];

  @override
  void dispose() {
    _sayfa.dispose();
    super.dispose();
  }

  void _ileri() {
    if (_aktif < _adimlar.length - 1) {
      _sayfa.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sonAdim = _aktif == _adimlar.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Uygulama rehberi'),
        actions: [
          if (!sonAdim)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Atla'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _sayfa,
                itemCount: _adimlar.length,
                onPageChanged: (i) => setState(() => _aktif = i),
                itemBuilder: (context, i) {
                  final a = _adimlar[i];
                  return Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            gradient: modulGecisi(a.renk),
                            borderRadius: BorderRadius.circular(34),
                            boxShadow: [
                              BoxShadow(
                                color: a.renk.withValues(alpha: 0.28),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(a.ikon, color: Colors.white, size: 54),
                        ),
                        const SizedBox(height: 28),
                        EtiketRozeti(metin: a.rozet, renk: a.renk),
                        const SizedBox(height: 14),
                        Text(
                          a.baslik,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          a.aciklama,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: solukRenk(context),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _adimlar.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _aktif == i ? 28 : 8,
                    decoration: BoxDecoration(
                      color: _aktif == i
                          ? okunurRenk(context, Renkler.ana)
                          : kenarRengi(context),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                onPressed: _ileri,
                style: buyukButon,
                child: Text(sonAdim ? 'Başla' : 'Devam et'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
