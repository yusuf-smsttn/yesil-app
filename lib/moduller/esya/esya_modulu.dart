import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/basit_modul_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

const esyaTurleri = <TurBilgisi>[
  TurBilgisi('kitap', 'Kitap', Icons.menu_book),
  TurBilgisi('kiyafet', 'Kıyafet', Icons.checkroom),
  TurBilgisi('ev', 'Ev eşyası ve oyuncak', Icons.chair),
  TurBilgisi('diger', 'Diğer', Icons.category),
];

/// Basit modül: kayıt formu, liste ve sayaç.
class EsyaModulu extends Modul {
  const EsyaModulu();

  @override
  String get id => 'esya';
  @override
  String get baslik => 'Eşya Bağışı';
  @override
  String get aciklama => 'Kitap, kıyafet ve ev eşyası bağışları';
  @override
  Deger get deger => Deger.dogaya;
  @override
  IconData get ikon => Icons.checkroom;
  @override
  Color get renk => Renkler.esya;

  @override
  Widget sayfa() => BasitModulSayfasi(
        modul: this,
        turler: esyaTurleri,
        miktarTopla: true,
      );

  @override
  Widget kayitFormu() => const EsyaFormu();

  /// Bağışlanan her eşya 3 puan.
  @override
  int puan(Kayit kayit) => 3 * kayit.miktar.toInt();

  int toplamEsya(VeriDeposu v) {
    var toplam = 0;
    for (final k in v.modulKayitlari(id)) {
      toplam += k.miktar.toInt();
    }
    return toplam;
  }

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final liste = v.modulKayitlari(id);
    final buAy = liste.where((k) => ayniAy(k.tarih, DateTime.now())).length;
    return [
      Ozet('${toplamEsya(v)}', 'eşya paylaşıldı'),
      Ozet('${liste.length}', 'bağış'),
      Ozet('$buAy', 'bu ay'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) {
    final toplam = toplamEsya(v);
    return toplam == 0 ? 'Henüz bağış yok' : '$toplam eşya paylaşıldı';
  }

  @override
  String kayitAciklamasi(Kayit kayit) =>
      '${kayit.miktar.toInt()} adet ${turBul(esyaTurleri, kayit.tur).ad.toLowerCase()}';
}

class EsyaFormu extends StatefulWidget {
  const EsyaFormu({super.key});

  @override
  State<EsyaFormu> createState() => _EsyaFormuState();
}

class _EsyaFormuState extends State<EsyaFormu> {
  final _adet = TextEditingController(text: '1');
  final _nereye = TextEditingController();
  String _tur = esyaTurleri.first.id;
  String? _hata;

  @override
  void dispose() {
    _adet.dispose();
    _nereye.dispose();
    super.dispose();
  }

  void _kaydet() {
    final adet = int.tryParse(_adet.text.trim());
    if (adet == null || adet <= 0) {
      setState(() => _hata = 'Adet sıfırdan büyük bir tam sayı olmalı.');
      return;
    }
    const modul = EsyaModulu();
    final kayit = Kayit(
      modul: modul.id,
      tarih: DateTime.now(),
      tur: _tur,
      miktar: adet.toDouble(),
      birim: 'adet',
      not: _nereye.text.trim(),
    );
    veri.kayitEkle(kayit.puanIle(modul.puan(kayit)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eşya bağışı'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Ne bağışladın?',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in esyaTurleri)
                  ChoiceChip(
                    avatar: Icon(t.ikon, size: 18),
                    label: Text(t.ad),
                    selected: _tur == t.id,
                    onSelected: (_) => setState(() => _tur = t.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _adet,
              keyboardType: TextInputType.number,
              decoration: alanStili('Adet', Icons.numbers),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nereye,
              decoration: alanStili('Nereye bağışladın?', Icons.place),
            ),
            if (_hata != null) ...[
              const SizedBox(height: 12),
              Text(_hata!, style: const TextStyle(color: Renkler.kan)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _kaydet,
              style: buyukButon,
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
