import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/modul_karti.dart';

/// Üç değer filtresi (Kendine, Doğaya, Topluma) ve 6 modül kartı.
class KategorilerEkrani extends StatefulWidget {
  const KategorilerEkrani({super.key});

  @override
  State<KategorilerEkrani> createState() => _KategorilerEkraniState();
}

class _KategorilerEkraniState extends State<KategorilerEkrani> {
  Deger? _filtre;

  @override
  Widget build(BuildContext context) {
    final moduller = _filtre == null
        ? tumModuller
        : tumModuller.where((m) => m.deger == _filtre).toList();

    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Text(
              'Kategoriler',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Kendine, doğaya ve topluma katkını tek yerden yönet.',
              style: TextStyle(fontSize: 12, color: solukRenk(context)),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: _filtre == null,
                  onSelected: (_) => setState(() => _filtre = null),
                ),
                for (final d in Deger.values)
                  ChoiceChip(
                    label: Text('${d.ad} katkı'),
                    selected: _filtre == d,
                    onSelected: (_) => setState(
                      () => _filtre = _filtre == d ? null : d,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                for (final m in moduller) ModulKarti(modul: m),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
