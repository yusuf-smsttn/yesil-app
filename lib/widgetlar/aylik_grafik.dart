import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Seçilen yılın 12 ayını (Oca–Ara) gösteren, yıllar arası gezilebilen
/// ve aya dokununca detay gösteren etkileşimli çubuk grafik.
class AylikGrafik extends StatefulWidget {
  final List<Kayit> kayitlar;

  const AylikGrafik({super.key, required this.kayitlar});

  @override
  State<AylikGrafik> createState() => _AylikGrafikState();
}

class _AylikGrafikState extends State<AylikGrafik> {
  late int _seciliYil;
  late int _seciliAy;

  static const _kisaAylar = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  @override
  void initState() {
    super.initState();
    final simdi = DateTime.now();
    _seciliYil = simdi.year;
    _seciliAy = simdi.month;
  }

  @override
  Widget build(BuildContext context) {
    final buYil = DateTime.now().year;
    final sayilar = List<int>.filled(12, 0);
    for (final k in widget.kayitlar) {
      if (k.tarih.year == _seciliYil) {
        sayilar[k.tarih.month - 1]++;
      }
    }
    // En yüksek ay çubuğun tam boyunu belirler. 1'den başlıyor ki hiç kayıt
    // yokken 0'a bölme olmasın.
    var enBuyuk = 1;
    var yilToplami = 0;
    for (final sayi in sayilar) {
      if (sayi > enBuyuk) enBuyuk = sayi;
      yilToplami += sayi;
    }
    final seciliSayi = sayilar[_seciliAy - 1];
    final ana = okunurRenk(context, Renkler.ana);
    final koyu = koyuMu(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '12 ayın tamamını incele, aya dokun ya da yıl değiştir',
                style: TextStyle(fontSize: 12, color: solukRenk(context)),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              decoration: BoxDecoration(
                color: icKutuRengi(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kenarRengi(context)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _YilOku(
                    ikon: Icons.chevron_left_rounded,
                    aktif: _seciliYil > buYil - 4,
                    onTap: () => setState(() => _seciliYil--),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '$_seciliYil',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ana,
                      ),
                    ),
                  ),
                  _YilOku(
                    ikon: Icons.chevron_right_rounded,
                    aktif: _seciliYil < buYil,
                    onTap: () => setState(() => _seciliYil++),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: koyu
                ? Renkler.ana.withValues(alpha: 0.25)
                : Renkler.adacayiPastel,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${ayVeYil(DateTime(_seciliYil, _seciliAy))}: $seciliSayi kayıt',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Yıl toplamı: $yilToplami',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: ana,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 132,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 12; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _seciliAy = i + 1),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${sayilar[i]}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _seciliAy == i + 1
                                ? ana
                                : solukRenk(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 14,
                          height: sayilar[i] == 0
                              ? 6
                              : 12 + 72 * sayilar[i] / enBuyuk,
                          decoration: BoxDecoration(
                            color: _seciliAy == i + 1
                                ? ana
                                : sayilar[i] > 0
                                    ? ana.withValues(alpha: 0.45)
                                    : kenarRengi(context),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                              bottom: Radius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _kisaAylar[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: _seciliAy == i + 1
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: _seciliAy == i + 1
                                ? ana
                                : solukRenk(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _YilOku extends StatelessWidget {
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  const _YilOku({
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: aktif ? onTap : null,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: kartRengi(context),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(
          ikon,
          size: 16,
          color: aktif
              ? Theme.of(context).colorScheme.onSurface
              : solukRenk(context).withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
