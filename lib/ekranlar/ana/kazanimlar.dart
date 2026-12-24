import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/rapor/aylik_rapor.dart';
import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_sayfasi.dart';
import 'package:yesil_app/moduller/kan/kan_sayfasi.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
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

        // Tüm modüllerdeki birleşik çevresel etki: geri dönüşüm + ulaşım CO2,
        // atık yağ/pil ile korunan su ve yere atılmayan izmarit.
        final adimUzunlugu = veri.kullanici?.adimUzunlugu ?? 0.75;
        var ulasimCo2 = 0.0;
        for (final g in veri.gunlukler.values) {
          ulasimCo2 += gunlukOnlenenCo2(g, adimUzunlugu);
        }
        final genelCo2 = toplamCo2(veri) + ulasimCo2;
        var korunanSu = 0.0;
        for (final k in veri.modulKayitlari('geri_donusum')) {
          korunanSu += k.miktar * atikTuruBul(k.tur).suLitre;
        }
        final izmarit = veri.sigara?.icilmeyenSigara ?? 0;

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
              _CevreselEtkiKarti(
                co2Kg: genelCo2,
                korunanSuLitre: korunanSu,
                izmarit: izmarit,
              ),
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
                    deger: '$teslim teslim',
                    aciklama: 'Atık ve CO2 tasarrufu',
                    onTap: () => _ac(context, const GeriDonusumSayfasi()),
                  ),
                  _OzetKarti(
                    baslik: 'Kan Bağışı',
                    renk: Renkler.kan,
                    deger: '$bagis bağış',
                    aciklama: '${bagis * 3} hastaya kadar destek',
                    onTap: () => _ac(context, const KanSayfasi()),
                  ),
                  _OzetKarti(
                    baslik: 'Eşya Bağışı',
                    renk: Renkler.esya,
                    deger: '$esya eşya',
                    aciklama: 'Çöpe gitmeden paylaşıldı',
                    onTap: () => _ac(context, const EsyaModulu().sayfa()),
                  ),
                  _OzetKarti(
                    baslik: 'Sigarasız tasarruf',
                    renk: Renkler.sigara,
                    deger: paraYaz(para),
                    aciklama: 'Cebinde kalan birikim',
                    onTap: () => _ac(context, const SigaraSayfasi()),
                  ),
                ],
              ),
              const BolumBasligi('Yıllık ve aylık iyilik istatistiği'),
              Kart(
                yariCap: 24,
                child: AylikGrafik(kayitlar: veri.kayitlar),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CevreselEtkiKarti extends StatelessWidget {
  final double co2Kg;
  final double korunanSuLitre;
  final int izmarit;

  const _CevreselEtkiKarti({
    required this.co2Kg,
    required this.korunanSuLitre,
    required this.izmarit,
  });

  String _suMetni(double litre) {
    if (litre >= 1000000) {
      return '${sayiYaz(litre / 1000000, ondalik: 1)}M L';
    }
    if (litre >= 1000) {
      return '${sayiYaz(litre / 1000, ondalik: 0)}B L';
    }
    return '${sayiYaz(litre)} L';
  }

  @override
  Widget build(BuildContext context) {
    return Kart(
      yariCap: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IkonDairesi(
                ikon: Icons.public_rounded,
                renk: Renkler.ana,
                boyut: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Toplam Çevresel Etkin',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Geri dönüşüm, ulaşım ve sigarasız yaşamın birleşimi',
                      style: TextStyle(fontSize: 12, color: solukRenk(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: icKutuRengi(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SayiKutusu(
                      deger: co2Yaz(co2Kg),
                      etiket: 'önlenen CO2e',
                      renk: Renkler.geriDonusum,
                      ortala: true,
                    ),
                  ),
                  VerticalDivider(width: 1, color: kenarRengi(context)),
                  Expanded(
                    child: SayiKutusu(
                      deger: _suMetni(korunanSuLitre),
                      etiket: 'korunan su',
                      renk: Renkler.saglik,
                      ortala: true,
                    ),
                  ),
                  VerticalDivider(width: 1, color: kenarRengi(context)),
                  Expanded(
                    child: SayiKutusu(
                      deger: sayiYaz(izmarit),
                      etiket: 'atılmayan izmarit',
                      renk: Renkler.ana,
                      ortala: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
              fontSize: 12,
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
            style: TextStyle(fontSize: 12, color: solukRenk(context)),
          ),
        ],
      ),
    );
  }
}
