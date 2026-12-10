import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Son kayıtlar ve geçmiş listelerindeki tek satır.
class KayitSatiri extends StatelessWidget {
  final Kayit kayit;
  final bool silinebilir;

  const KayitSatiri({super.key, required this.kayit, this.silinebilir = false});

  @override
  Widget build(BuildContext context) {
    final modul = modulBul(kayit.modul);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: IkonDairesi(
        ikon: modul.ikon,
        renk: modul.renk,
        boyut: 40,
        dolu: true,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              modul.kayitAciklamasi(kayit),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          if (kayit.qrIle) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.verified_rounded,
              size: 16,
              color: okunurRenk(context, Renkler.geriDonusum),
            ),
          ],
        ],
      ),
      subtitle: Text(
        kayit.not.isEmpty
            ? tarihYaz(kayit.tarih)
            : '${tarihYaz(kayit.tarih)} · ${kayit.not}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, color: solukRenk(context)),
      ),
      trailing: silinebilir
          ? IconButton(
              tooltip: 'Sil',
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              onPressed: () async {
                final id = kayit.id;
                if (id == null) return;
                final onay = await silmeOnayi(
                  context,
                  'Bu kayıt ve kazandırdığı puan silinecek.',
                );
                if (onay) veri.kayitSil(id);
              },
            )
          : Text(
              kisaTarih(kayit.tarih),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: solukRenk(context),
              ),
            ),
    );
  }
}
