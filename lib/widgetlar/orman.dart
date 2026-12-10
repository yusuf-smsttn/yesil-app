import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Yaşam Ormanı: puan arttıkça büyüyen ağaç, seviye adı ve ilerleme çubuğu.
/// Kullanıcıya puan gösterilmez, ağacın büyüdüğü ve seviyesi gösterilir.
class OrmanKarti extends StatelessWidget {
  final int puan;

  const OrmanKarti({super.key, required this.puan});

  @override
  Widget build(BuildContext context) {
    final seviye = seviyeBul(puan);
    final sonraki = sonrakiSeviye(seviye);

    return Kart(
      renk: Renkler.ana,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          AgacCizimi(seviye: seviye.no),
          const SizedBox(height: 12),
          Text(
            'Seviye ${seviye.no}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Text(
            seviye.ad,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          IlerlemeCubugu(deger: seviyeIlerlemesi(puan), renk: Renkler.adacayi),
          const SizedBox(height: 6),
          Text(
            sonraki == null
                ? 'En üst seviyedesin'
                : 'Sonraki seviye: ${sonraki.ad}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Seviyeye göre ağaç çizimi. Her iki seviye bir çizimi paylaşır.
class AgacCizimi extends StatelessWidget {
  final int seviye;
  final Color? zeminRengi;
  final Color? ikonRengi;

  const AgacCizimi({
    super.key,
    required this.seviye,
    this.zeminRengi,
    this.ikonRengi,
  });

  @override
  Widget build(BuildContext context) {
    final IconData ikon;
    var adet = 1;
    if (seviye <= 2) {
      ikon = Icons.spa;
    } else if (seviye <= 4) {
      ikon = Icons.eco;
    } else if (seviye <= 6) {
      ikon = Icons.park;
    } else if (seviye <= 8) {
      ikon = Icons.park;
      adet = 2;
    } else {
      ikon = Icons.forest;
    }
    final boyut = 48.0 + seviye * 7;

    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: zeminRengi ?? Colors.white.withValues(alpha: 0.1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < adet; i++)
            Icon(
              ikon,
              size: adet == 2 ? boyut * 0.7 : boyut,
              color: ikonRengi ?? Renkler.adacayi,
            ),
        ],
      ),
    );
  }
}
