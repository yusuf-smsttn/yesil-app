import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Bütün kayıtların listesi. Yanlış girilen kayıt buradan silinebilir.
class TumKayitlarEkrani extends StatelessWidget {
  const TumKayitlarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Bütün kayıtlar'),
        ),
        body: veri.kayitlar.isEmpty
            ? const Center(
                child: BosDurum(
                  ikon: Icons.list_alt,
                  metin: 'Henüz kayıt yok.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final k in veri.kayitlar)
                    KayitSatiri(kayit: k, silinebilir: true),
                ],
              ),
      ),
    );
  }
}
