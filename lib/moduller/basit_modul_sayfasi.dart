import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Basit bir modülün türlerinden biri (kitap, kıyafet, can dostları...).
class TurBilgisi {
  final String id;
  final String ad;
  final IconData ikon;
  const TurBilgisi(this.id, this.ad, this.ikon);
}

TurBilgisi turBul(List<TurBilgisi> turler, String id) =>
    turler.firstWhere((t) => t.id == id, orElse: () => turler.last);

/// Eşya Bağışı ve Gönüllülük modüllerinin ortak ekranı:
/// özet kartı, türlere göre 4'lü sayaç ve kayıt listesi.
class BasitModulSayfasi extends StatelessWidget {
  final Modul modul;
  final List<TurBilgisi> turler;

  /// true ise sayaç miktarları toplar (eşya adedi), false ise kayıt sayar.
  final bool miktarTopla;

  const BasitModulSayfasi({
    super.key,
    required this.modul,
    required this.turler,
    this.miktarTopla = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final kayitlar = veri.modulKayitlari(modul.id);
        final ozetler = modul.ozet(veri);

        return Scaffold(
          appBar: AppBar(
            title: Text(modul.baslik),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: modul.renk,
            foregroundColor: Colors.white,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => modul.kayitFormu()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Yeni kayıt'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Kart(
                renk: modul.renk,
                gecis: modulGecisi(modul.renk),
                yariCap: 28,
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final o in ozetler)
                      Expanded(
                        child: SayiKutusu(
                          deger: o.deger,
                          etiket: o.etiket,
                          renk: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  for (final t in turler)
                    Kart(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          IkonDairesi(ikon: t.ikon, renk: modul.renk, boyut: 34),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  sayiYaz(_sayac(kayitlar, t.id)),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Text(
                                  t.ad,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const BolumBasligi('Kayıtlar'),
              Kart(
                child: kayitlar.isEmpty
                    ? BosDurum(ikon: modul.ikon, metin: 'Henüz kayıt yok.')
                    : Column(
                        children: [
                          for (final k in kayitlar)
                            KayitSatiri(kayit: k, menulu: true),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  num _sayac(List<Kayit> kayitlar, String turId) {
    num toplam = 0;
    for (final k in kayitlar) {
      if (k.tur == turId) toplam += miktarTopla ? k.miktar : 1;
    }
    return toplam;
  }
}
