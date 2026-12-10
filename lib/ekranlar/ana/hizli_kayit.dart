import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Ortadaki + düğmesi: önce modül seçilir, sonra o modülün formu açılır.
void hizliKayitAc(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (pencere) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Ne kaydetmek istersin?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          for (final m in tumModuller)
            ListTile(
              leading: IkonDairesi(ikon: m.ikon, renk: m.renk),
              title: Text(m.baslik),
              subtitle: Text(m.aciklama),
              onTap: () {
                Navigator.of(pencere).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => m.kayitFormu()),
                );
              },
            ),
        ],
      ),
    ),
  );
}
