import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

const kanGruplari = [
  'Bilmiyorum',
  '0 Rh+',
  '0 Rh-',
  'A Rh+',
  'A Rh-',
  'B Rh+',
  'B Rh-',
  'AB Rh+',
  'AB Rh-',
];

/// Kayıttan sonra bir kez açılır: cinsiyet, kan grubu, odak modül ve onay.
class IlkKurulumEkrani extends StatefulWidget {
  const IlkKurulumEkrani({super.key});

  @override
  State<IlkKurulumEkrani> createState() => _IlkKurulumEkraniState();
}

class _IlkKurulumEkraniState extends State<IlkKurulumEkrani> {
  String _cinsiyet = '';
  String _kanGrubu = kanGruplari.first;
  String _odak = tumModuller.first.id;
  bool _onay = false;

  void _bitir() {
    veri.kullaniciGuncelle({
      'cinsiyet': _cinsiyet,
      'kanGrubu': _kanGrubu == kanGruplari.first ? '' : _kanGrubu,
      'odakModul': _odak,
      'suHedefiMl': 2000,
      'adimHedefi': 8000,
      'adimUzunlugu': 0.75,
      'kurulumTamam': true,
      'onayTarihi': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final ad = veri.kullanici?.ad ?? '';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              ad.isEmpty ? 'Hoş geldin' : 'Hoş geldin, $ad',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Birkaç bilgiyle başlayalım. Hepsini sonra Hesabım '
              'sekmesinden değiştirebilirsin.',
            ),
            const BolumBasligi('Cinsiyet'),
            Text(
              'Kan bağışları arasındaki süre buna göre hesaplanır '
              '(erkekte 90, kadında 120 gün).',
              style: TextStyle(fontSize: 12, color: solukRenk(context)),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'kadin', label: Text('Kadın')),
                ButtonSegment(value: 'erkek', label: Text('Erkek')),
                ButtonSegment(value: '', label: Text('Belirtmeyeyim')),
              ],
              selected: {_cinsiyet},
              // Onay işareti yer kaplayıp "Belirtmeyeyim" yazısını ikiye bölüyordu.
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _cinsiyet = s.first),
            ),
            const BolumBasligi('Kan grubu'),
            DropdownButtonFormField<String>(
              initialValue: _kanGrubu,
              decoration: alanStili('Kan grubu', Icons.bloodtype),
              items: [
                for (final g in kanGruplari)
                  DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (g) {
                if (g != null) setState(() => _kanGrubu = g);
              },
            ),
            const BolumBasligi('Ana sayfada en çok neyi görmek istersin?'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in tumModuller)
                  ChoiceChip(
                    avatar: Icon(
                      m.ikon,
                      size: 18,
                      color: okunurRenk(context, m.renk),
                    ),
                    label: Text(m.baslik),
                    selected: _odak == m.id,
                    onSelected: (_) => setState(() => _odak = m.id),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _onay,
              onChanged: (d) => setState(() => _onay = d ?? false),
              title: const Text(
                'Girdiğim bilgilerin bu uygulamada, yalnızca benim '
                'erişebileceğim şekilde saklanmasını onaylıyorum.',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _onay ? _bitir : null,
              style: buyukButon,
              child: const Text('Başla'),
            ),
          ],
        ),
      ),
    );
  }
}
