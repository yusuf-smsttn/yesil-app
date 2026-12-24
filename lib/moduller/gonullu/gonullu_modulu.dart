import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/basit_modul_sayfasi.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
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
  @override
  Widget duzenlemeFormu(Kayit kayit) => GonulluFormu(duzenlenen: kayit);

  /// Aynı güne ait kayıtlardan en fazla bu kadarı puan kazandırır.
  static const gunlukSinir = 2;

  /// Her gönüllülük kaydı 5 puan. O günün diğer kayıtları günlük sınırın
  /// puanını zaten aldıysa 0.
  @override
  int puan(Kayit kayit, VeriDeposu v) {
    final alinan = VeriDeposu.puanToplami(v.ayniGunKayitlari(kayit));
    return alinan < 5 * gunlukSinir ? 5 : 0;
  }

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
      '${kisaSayi(kayit.miktar)} saat';
}

class GonulluFormu extends StatefulWidget {
  final Kayit? duzenlenen;
  const GonulluFormu({super.key, this.duzenlenen});

  @override
  State<GonulluFormu> createState() => _GonulluFormuState();
}

class _GonulluFormuState extends State<GonulluFormu> {
  final _saat = TextEditingController(text: '2');
  final _not = TextEditingController();
  String _alan = gonulluAlanlari.first.id;
  DateTime _tarih = DateTime.now();
  String? _hata;

  @override
  void initState() {
    super.initState();
    final eski = widget.duzenlenen;
    if (eski == null) return;
    _saat.text = kisaSayi(eski.miktar);
    _not.text = eski.not;
    _alan = eski.tur;
    _tarih = eski.tarih;
  }

  @override
  void dispose() {
    _saat.dispose();
    _not.dispose();
    super.dispose();
  }

  void _kaydet() {
    final saat = sayiOku(_saat.text);
    if (saat == null || saat <= 0 || saat > 24) {
      setState(() => _hata = 'Süre 0 ile 24 saat arasında olmalı.');
      return;
    }
    const modul = GonulluModulu();
    final kayit = Kayit(
      id: widget.duzenlenen?.id,
      modul: modul.id,
      tarih: _tarih,
      tur: _alan,
      miktar: saat,
      birim: 'saat',
      not: _not.text.trim(),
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
          widget.duzenlenen == null ? 'Gönüllülük' : 'Kaydı düzenle',
        ),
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
            TarihSatiri(
              tarih: _tarih,
              onSecildi: (gun) => setState(() => _tarih = gun),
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
