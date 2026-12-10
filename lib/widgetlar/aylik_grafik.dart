import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/yardimci.dart';

/// Son dört ayın kayıt sayısını çubuklarla gösterir.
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
    final ana = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 170,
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 32,
                    height: 4 + 110 * sayilar[i] / enBuyuk,
                    decoration: BoxDecoration(
                      color: i == aylar.length - 1
                          ? ana
                          : ana.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(ayKisaAdi(aylar[i])),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
