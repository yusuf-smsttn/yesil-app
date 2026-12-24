import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Hesabım > Kaynaklarımız: hesapların ve bilgilerin dayandığı sayfalar.
class KaynaklarEkrani extends StatelessWidget {
  const KaynaklarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kaynaklarımız'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Uygulamadaki her sayı ve sağlık bilgisi aşağıdaki kaynaklara '
            'dayanır. Bağlantıya dokununca kaynak açılır.',
            style: TextStyle(color: solukRenk(context), fontSize: 13),
          ),
          const SizedBox(height: 12),
          for (final kaynak in kaynaklar)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Kart(
                yariCap: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                onTap: () => baglantiAc(kaynak.adres),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    kaynak.konu,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    kaynak.ad,
                    style: TextStyle(fontSize: 12, color: solukRenk(context)),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
