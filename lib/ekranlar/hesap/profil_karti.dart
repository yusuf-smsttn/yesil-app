import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kullanici.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Ad, e-posta ve üç kısa sayı: sigarasız gün, bu ayki kayıt, birikim.
class ProfilKarti extends StatelessWidget {
  final Kullanici kullanici;
  const ProfilKarti({super.key, required this.kullanici});

  @override
  Widget build(BuildContext context) {
    final k = kullanici;
    final simdi = DateTime.now();
    final buAy = veri.kayitlar.where((r) => ayniAy(r.tarih, simdi)).length;
    final sigaraGun = veri.sigara?.seriGun ?? 0;
    final birikim = veri.sigara?.birikenPara ?? 0;

    return Kart(
      yariCap: 26,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Renkler.ana, Renkler.anaKoyu],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  k.ad.isEmpty
                      ? '?'
                      : buyukHarf(k.ad.substring(0, 1)),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            k.ad,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const EtiketRozeti(
                          metin: 'Aktif üye',
                          renk: Renkler.ana,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      k.eposta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: solukRenk(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 6,
            ),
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
                      deger: '$sigaraGun gün',
                      etiket: 'Sigarasız',
                      renk: Renkler.ana,
                      ortala: true,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: kenarRengi(context),
                  ),
                  Expanded(
                    child: SayiKutusu(
                      deger: '$buAy',
                      etiket: 'Aylık iyilik',
                      ortala: true,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: kenarRengi(context),
                  ),
                  Expanded(
                    child: SayiKutusu(
                      deger: paraYaz(birikim),
                      etiket: 'Birikim',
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
