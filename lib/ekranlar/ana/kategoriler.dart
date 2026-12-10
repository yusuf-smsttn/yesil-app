import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Üç değer filtresi (Kendine, Doğaya, Topluma) ve tek sütunlu 6 modül kartı.
class KategorilerEkrani extends StatefulWidget {
  const KategorilerEkrani({super.key});

  @override
  State<KategorilerEkrani> createState() => _KategorilerEkraniState();
}

class _KategorilerEkraniState extends State<KategorilerEkrani> {
  // Seçili filtre. null ise "Tümü" seçili. Filtre düğmesine basılınca
  // setState(() => _filtre = f) çağrılır ve build yeniden çalışır.
  Deger? _filtre;

  /// Filtre düğmelerindeki yazı. d null ise "Tümü" seçilidir.
  String _filtreEtiketi(Deger? d) {
    if (d == Deger.dogaya) return 'Doğaya katkı';
    if (d == Deger.kendine) return 'Kendine iyi bak';
    if (d == Deger.topluma) return 'Topluma fayda';
    return 'Tümü';
  }

  @override
  Widget build(BuildContext context) {
    final moduller = _filtre == null
        ? tumModuller
        : tumModuller.where((m) => m.deger == _filtre).toList();

    final filtreler = <Deger?>[
      null,
      Deger.dogaya,
      Deger.kendine,
      Deger.topluma,
    ];

    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Text(
              'İyilik ve yaşam modülleri',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Değer alanına göre filtrele ve ilgili takip modülünü aç',
              style: TextStyle(fontSize: 12, color: solukRenk(context)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filtreler.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = filtreler[i];
                  final secili = _filtre == f;
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() => _filtre = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: secili ? Renkler.ana : kartRengi(context),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: secili ? Renkler.ana : kenarRengi(context),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (secili) ...[
                            const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            _filtreEtiketi(f),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: secili ? Colors.white : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            for (final m in moduller)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Kart(
                  yariCap: 24,
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => m.sayfa()),
                  ),
                  child: Row(
                    children: [
                      IkonDairesi(
                        ikon: m.ikon,
                        renk: m.renk,
                        boyut: 46,
                        dolu: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _filtreEtiketi(m.deger),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: okunurRenk(context, m.renk),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              m.baslik,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              m.aciklama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: solukRenk(context),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            EtiketRozeti(
                              metin: m.kisaOzet(veri),
                              renk: m.renk,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: solukRenk(context),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
