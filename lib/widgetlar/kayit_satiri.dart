import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Son kayıtlar ve geçmiş listelerindeki tek satır. Dokununca düzenleme
/// ekranı açılır. [menulu] ise sağında Düzenle ve Sil menüsü olur.
class KayitSatiri extends StatelessWidget {
  final Kayit kayit;
  final bool menulu;

  const KayitSatiri({super.key, required this.kayit, this.menulu = false});

  void _duzenle(BuildContext context) {
    final form = modulBul(kayit.modul).duzenlemeFormu(kayit);
    if (form == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => form));
  }

  /// Kaydı siler ve 6 saniyeliğine "Geri al" düğmesi gösterir.
  void _sil(BuildContext context) {
    final id = kayit.id;
    if (id == null) return;
    veri.kayitSil(id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Kayıt silindi.'),
          duration: const Duration(seconds: 6),
          // persist: false yazılmazsa düğmeli mesaj kendiliğinden kapanmıyor.
          persist: false,
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () => veri.kayitYaz(kayit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final modul = modulBul(kayit.modul);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => _duzenle(context),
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
        style: TextStyle(fontSize: 12, color: solukRenk(context)),
      ),
      trailing: menulu
          ? PopupMenuButton<String>(
              tooltip: 'Kayıt menüsü',
              onSelected: (secim) {
                if (secim == 'sil') {
                  _sil(context);
                } else {
                  _duzenle(context);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'duzenle', child: Text('Düzenle')),
                PopupMenuItem(value: 'sil', child: Text('Sil')),
              ],
            )
          : Text(
              kisaTarih(kayit.tarih),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: solukRenk(context),
              ),
            ),
    );
  }
}
