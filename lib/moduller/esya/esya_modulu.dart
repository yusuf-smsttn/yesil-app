import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/basit_modul_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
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
  @override
  Widget duzenlemeFormu(Kayit kayit) => EsyaFormu(duzenlenen: kayit);

  /// Bir günde en fazla bu kadar eşya puan kazandırır. Sınır olmazsa tek
  /// kayda 100 adet yazıp ormanın yarısı geçilebilirdi.
  static const gunlukSinir = 5;

  /// Bağışlanan her eşya 3 puan. O günün diğer kayıtlarının aldığı puan
  /// günlük sınırdan düşülür: önce 4, sonra 3 eşya girildiyse ikinci kayıtta
  /// 1 eşya sayılır. Adet yerine puan toplandığı için eski bir kayıt
  /// düzenlenince günün toplam puanı değişmez.
  @override
  int puan(Kayit kayit, VeriDeposu v) {
    final alinan = VeriDeposu.puanToplami(v.ayniGunKayitlari(kayit));
    final kalan = 3 * gunlukSinir - alinan;
    if (kalan <= 0) return 0;
    return min(kalan, 3 * kayit.miktar.toInt());
  }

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
      '${kayit.miktar.toInt()} adet ${kucukHarf(turBul(esyaTurleri, kayit.tur).ad)}';
}

class EsyaFormu extends StatefulWidget {
  final Kayit? duzenlenen;
  const EsyaFormu({super.key, this.duzenlenen});

  @override
  State<EsyaFormu> createState() => _EsyaFormuState();
}

class _EsyaFormuState extends State<EsyaFormu> {
  final _adet = TextEditingController(text: '1');
  final _nereye = TextEditingController();
  String _tur = esyaTurleri.first.id;
  DateTime _tarih = DateTime.now();
  String? _hata;

  @override
  void initState() {
    super.initState();
    final eski = widget.duzenlenen;
    if (eski == null) return;
    _adet.text = '${eski.miktar.toInt()}';
    _nereye.text = eski.not;
    _tur = eski.tur;
    _tarih = eski.tarih;
  }

  @override
  void dispose() {
    _adet.dispose();
    _nereye.dispose();
    super.dispose();
  }

  void _kaydet() {
    final adet = int.tryParse(_adet.text.trim());
    if (adet == null || adet <= 0 || adet > 200) {
      setState(() => _hata = 'Adet 1 ile 200 arasında bir tam sayı olmalı.');
      return;
    }
    const modul = EsyaModulu();
    final kayit = Kayit(
      id: widget.duzenlenen?.id,
      modul: modul.id,
      tarih: _tarih,
      tur: _tur,
      miktar: adet.toDouble(),
      birim: 'adet',
      not: _nereye.text.trim(),
    );
    final puanli = kayit.puanIle(modul.puan(kayit, veri));
    if (widget.duzenlenen == null) {
      veri.kayitEkle(puanli);
    } else {
      veri.kayitYaz(puanli);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.duzenlenen == null ? 'Eşya bağışı' : 'Kaydı düzenle',
        ),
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
            const SizedBox(height: 8),
            TarihSatiri(
              tarih: _tarih,
              onSecildi: (gun) => setState(() => _tarih = gun),
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 8),
            Text(
              'Bir günde en fazla ${EsyaModulu.gunlukSinir} eşya puan '
              'kazandırır. Fazlası da kaydedilir.',
              style: TextStyle(fontSize: 12, color: solukRenk(context)),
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
