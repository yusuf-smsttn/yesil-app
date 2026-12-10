import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Son dört ayın kayıt sayısını yuvarlak uçlu çubuklarla gösterir.
class AylikGrafik extends StatelessWidget {
  final List<Kayit> kayitlar;

  const AylikGrafik({super.key, required this.kayitlar});

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    final aylar = [
      for (var i = 3; i >= 0; i--) DateTime(simdi.year, simdi.month - i),
    ];
    final sayilar = [
      for (final ay in aylar) kayitlar.where((k) => ayniAy(k.tarih, ay)).length,
    ];
    final enBuyuk = sayilar.fold<int>(1, (a, b) => b > a ? b : a);
    final ana = okunurRenk(context, Renkler.ana);

    return SizedBox(
      height: 154,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < aylar.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${sayilar[i]}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: i == aylar.length - 1 ? ana : solukRenk(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 30,
                    height: 8 + 92 * sayilar[i] / enBuyuk,
                    decoration: BoxDecoration(
                      color: i == aylar.length - 1
                          ? ana
                          : ana.withValues(alpha: 0.25 + i * 0.18),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                        bottom: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ayKisaAdi(aylar[i]),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: i == aylar.length - 1
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: i == aylar.length - 1 ? ana : solukRenk(context),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
