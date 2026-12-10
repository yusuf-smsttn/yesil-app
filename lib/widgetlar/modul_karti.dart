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
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => modul.sayfa()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IkonDairesi(ikon: modul.ikon, renk: modul.renk),
              const Spacer(),
              Text(
                modul.deger.ad,
                style: TextStyle(
                  fontSize: 11,
                  color: okunurRenk(context, modul.renk),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            modul.baslik,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            modul.kisaOzet(veri),
            style: TextStyle(fontSize: 12, color: solukRenk(context)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
