import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Kategoriler ekranındaki ve ana sayfadaki küçük modül kartı.
class ModulKarti extends StatelessWidget {
  final Modul modul;

  const ModulKarti({super.key, required this.modul});

  @override
  Widget build(BuildContext context) {
    return Kart(
      yariCap: 24,
      padding: const EdgeInsets.all(15),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => modul.sayfa()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IkonDairesi(ikon: modul.ikon, renk: modul.renk, boyut: 38),
              const Spacer(),
              EtiketRozeti(metin: modul.deger.ad, renk: modul.renk),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            modul.baslik,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Sağlık kartındaki adım sayısı yürürken burada tek başına yenilenir.
          ListenableBuilder(
            listenable: veri.adimDinleyici,
            builder: (context, _) => Text(
              modul.kisaOzet(veri),
              style: TextStyle(fontSize: 12, color: solukRenk(context)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
