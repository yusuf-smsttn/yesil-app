import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/rapor/aylik_rapor.dart';
import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_sayfasi.dart';
import 'package:yesil_app/moduller/kan/kan_sayfasi.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/sigara/sigara_sayfasi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/aylik_grafik.dart';
import 'package:yesil_app/widgetlar/orman.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Yaşam Ormanı, tıklanabilir dört özet kartı ve son dört ayın grafiği.
class KazanimlarEkrani extends StatelessWidget {
  const KazanimlarEkrani({super.key});

  void _ac(BuildContext context, Widget sayfa) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => sayfa));
  }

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
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kazanımlarım',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Her katkı kendi gerçek birimiyle ölçülür.',
                          style: TextStyle(
                            fontSize: 12,
                            color: solukRenk(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Renkler.ana,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => aylikRaporAc(context),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                    label: const Text(
                      'PDF Rapor',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OrmanKarti(puan: toplamPuan(veri)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.28,
                children: [
                  _OzetKarti(
                    baslik: 'Geri Dönüşüm',
                    renk: Renkler.geriDonusum,
                    deger: '$teslim Teslim',
                    aciklama: 'Atık ve CO2 tasarrufu',
                    onTap: () => _ac(context, const GeriDonusumSayfasi()),
                  ),
                  _OzetKarti(
                    baslik: 'Kan Bağışı',
                    renk: Renkler.kan,
                    deger: '$bagis Bağış',
                    aciklama: '${bagis * 3} hastaya kadar destek',
                    onTap: () => _ac(context, const KanSayfasi()),
                  ),
                  _OzetKarti(
                    baslik: 'Eşya Bağışı',
                    renk: Renkler.esya,
                    deger: '$esya Eşya',
                    aciklama: 'Çöpe gitmeden paylaşıldı',
                    onTap: () => _ac(context, const EsyaModulu().sayfa()),
                  ),
                  _OzetKarti(
                    baslik: 'Sigarasız Tasarruf',
                    renk: Renkler.sigara,
                    deger: paraYaz(para),
                    aciklama: 'Cebinde kalan birikim',
                    onTap: () => _ac(context, const SigaraSayfasi()),
                  ),
                ],
              ),
              const BolumBasligi('Aylık İyilik İstikrarın'),
              Kart(
                yariCap: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Son 4 ayda kaydedilen somut katkı ve geri dönüşüm işlemleri',
                      style: TextStyle(fontSize: 11, color: solukRenk(context)),
                    ),
                    const SizedBox(height: 12),
                    AylikGrafik(kayitlar: veri.kayitlar),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OzetKarti extends StatelessWidget {
  final String baslik;
  final Color renk;
  final String deger;
  final String aciklama;
  final VoidCallback onTap;

  const _OzetKarti({
    required this.baslik,
    required this.renk,
    required this.deger,
    required this.aciklama,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Kart(
      yariCap: 22,
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            baslik,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: okunurRenk(context, renk),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              deger,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          Text(
            aciklama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: solukRenk(context)),
          ),
        ],
      ),
    );
  }
}
