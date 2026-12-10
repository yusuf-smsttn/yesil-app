import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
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
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Kategoriler',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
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
                    onSelected: (_) => setState(() => _filtre = d),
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
              childAspectRatio: 0.85,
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
