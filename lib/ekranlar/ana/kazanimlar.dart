import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/rapor/aylik_rapor.dart';
import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/aylik_grafik.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/widgetlar/orman.dart';
import 'package:yesil_app/yardimci.dart';

/// Yaşam Ormanı, dört özet kartı ve son dört ayın grafiği.
class KazanimlarEkrani extends StatelessWidget {
  const KazanimlarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final teslim = veri.modulKayitlari('geri_donusum').length;
        final bagis = veri.modulKayitlari('kan').length;
        final esya = const EsyaModulu().toplamEsya(veri);
        final para = veri.sigara?.birikenPara ?? 0;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kazanımlar',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => aylikRaporAc(context),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Aylık rapor'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OrmanKarti(puan: toplamPuan(veri)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _OzetKarti(
                    ikon: Icons.recycling,
                    renk: Renkler.geriDonusum,
                    deger: '$teslim',
                    etiket: 'geri dönüşüm teslimi',
                  ),
                  _OzetKarti(
                    ikon: Icons.bloodtype,
                    renk: Renkler.kan,
                    deger: '$bagis',
                    etiket: 'kan bağışı',
                  ),
                  _OzetKarti(
                    ikon: Icons.checkroom,
                    renk: Renkler.esya,
                    deger: '$esya',
                    etiket: 'paylaşılan eşya',
                  ),
                  _OzetKarti(
                    ikon: Icons.savings,
                    renk: Renkler.sigara,
                    deger: paraYaz(para),
                    etiket: 'sigaradan biriken',
                  ),
                ],
              ),
              const BolumBasligi('Son 4 ayın kayıtları'),
              Kart(child: AylikGrafik(kayitlar: veri.kayitlar)),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _OzetKarti extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final String deger;
  final String etiket;

  const _OzetKarti({
    required this.ikon,
    required this.renk,
    required this.deger,
    required this.etiket,
  });

  @override
  Widget build(BuildContext context) {
    return Kart(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IkonDairesi(ikon: ikon, renk: renk, boyut: 32),
          SayiKutusu(deger: deger, etiket: etiket, renk: renk),
        ],
      ),
    );
  }
}
