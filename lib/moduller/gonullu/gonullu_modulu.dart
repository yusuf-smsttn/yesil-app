import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/basit_modul_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

const gonulluAlanlari = <TurBilgisi>[
  TurBilgisi('candostu', 'Can dostları', Icons.pets),
  TurBilgisi('cevre', 'Çevre temizliği', Icons.cleaning_services),
  TurBilgisi('gida', 'Gıda dayanışması', Icons.restaurant),
  TurBilgisi('egitim', 'Eğitim', Icons.school),
];

/// Basit modül: kayıt formu, liste ve sayaç.
class GonulluModulu extends Modul {
  const GonulluModulu();

  @override
  String get id => 'gonullu';
  @override
  String get baslik => 'Gönüllülük';
  @override
  String get aciklama => 'Gönüllü çalışmalar ve süreleri';
  @override
  Deger get deger => Deger.topluma;
  @override
  IconData get ikon => Icons.volunteer_activism;
  @override
  Color get renk => Renkler.gonullu;

  @override
  Widget sayfa() => BasitModulSayfasi(modul: this, turler: gonulluAlanlari);

  @override
  Widget kayitFormu() => const GonulluFormu();

  /// Her gönüllülük kaydı 5 puan.
  @override
  int puan(Kayit kayit) => 5;

  double toplamSaat(VeriDeposu v) {
    var toplam = 0.0;
    for (final k in v.modulKayitlari(id)) {
      toplam += k.miktar;
    }
    return toplam;
  }

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final liste = v.modulKayitlari(id);
    final buAy = liste.where((k) => ayniAy(k.tarih, DateTime.now())).length;
    return [
      Ozet('${liste.length}', 'çalışma'),
      Ozet(sayiYaz(toplamSaat(v), ondalik: 1), 'saat'),
      Ozet('$buAy', 'bu ay'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) {
    final saat = toplamSaat(v);
    return saat == 0
        ? 'Henüz kayıt yok'
        : '${sayiYaz(saat, ondalik: 1)} saat gönüllülük';
  }

  @override
  String kayitAciklamasi(Kayit kayit) =>
      '${turBul(gonulluAlanlari, kayit.tur).ad} · '
      '${sayiYaz(kayit.miktar, ondalik: 1)} saat';
}

class GonulluFormu extends StatefulWidget {
  const GonulluFormu({super.key});

  @override
  State<GonulluFormu> createState() => _GonulluFormuState();
}

class _GonulluFormuState extends State<GonulluFormu> {
  final _saat = TextEditingController(text: '2');
  final _not = TextEditingController();
  String _alan = gonulluAlanlari.first.id;
  DateTime _tarih = sadeceGun(DateTime.now());
  String? _hata;

  @override
  void dispose() {
    _saat.dispose();
    _not.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _tarih,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (secilen != null) setState(() => _tarih = secilen);
  }

  void _kaydet() {
    final saat = sayiOku(_saat.text);
    if (saat == null || saat <= 0) {
      setState(() => _hata = 'Süre sıfırdan büyük olmalı.');
      return;
    }
    const modul = GonulluModulu();
    final kayit = Kayit(
      modul: modul.id,
      tarih: _tarih,
      tur: _alan,
      miktar: saat,
      birim: 'saat',
      not: _not.text.trim(),
    );
    veri.kayitEkle(kayit.puanIle(modul.puan(kayit)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gönüllülük'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Hangi alanda?',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in gonulluAlanlari)
                  ChoiceChip(
                    avatar: Icon(a.ikon, size: 18),
                    label: Text(a.ad),
                    selected: _alan == a.id,
                    onSelected: (_) => setState(() => _alan = a.id),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Tarih'),
              subtitle: Text(tarihYaz(_tarih)),
              trailing: TextButton(
                onPressed: _tarihSec,
                child: const Text('Değiştir'),
              ),
            ),
            TextField(
              controller: _saat,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: alanStili('Süre', Icons.timer).copyWith(
                suffixText: 'saat',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _not,
              decoration: alanStili('Not (isteğe bağlı)', Icons.notes),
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
