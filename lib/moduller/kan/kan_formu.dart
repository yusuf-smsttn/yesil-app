import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Yeni kan bağışı kaydı. Bekleme süresi dolmadan kayıt girilemez.
class KanFormu extends StatefulWidget {
  const KanFormu({super.key});

  @override
  State<KanFormu> createState() => _KanFormuState();
}

class _KanFormuState extends State<KanFormu> {
  final _yer = TextEditingController();
  DateTime _tarih = sadeceGun(DateTime.now());
  String _tur = 'Tam kan';
  String? _hata;

  @override
  void dispose() {
    _yer.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _tarih,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (secilen != null) {
      setState(() {
        _tarih = secilen;
        _hata = null;
      });
    }
  }

  /// Seçilen tarih, başka bir bağışa bekleme süresinden daha yakınsa hata döner.
  String? _aralikKontrolu() {
    final aralik = bagisAraligi(veri);
    for (final k in veri.modulKayitlari('kan')) {
      final fark = gunFarki(k.tarih, _tarih).abs();
      if (fark < aralik) {
        return '${tarihYaz(k.tarih)} tarihli bağışınla arasında en az '
            '$aralik gün olmalı.';
      }
    }
    return null;
  }

  void _kaydet() {
    final hata = _aralikKontrolu();
    if (hata != null) {
      setState(() => _hata = hata);
      return;
    }
    const modul = KanModulu();
    final kayit = Kayit(
      modul: modul.id,
      tarih: _tarih,
      tur: _tur,
      miktar: 1,
      birim: 'ünite',
      not: _yer.text.trim(),
    );
    veri.kayitEkle(kayit.puanIle(modul.puan(kayit)));
    // Hatırlatma bildirimi için izin (Android 13+). Hatırlatma ayarı
    // kapalıysa izin istenmez.
    if (veri.kullanici?.kanHatirlatma ?? true) bildirimServisi.izinIste();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni bağış'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Bağış tarihi'),
              subtitle: Text(tarihYaz(_tarih)),
              trailing: TextButton(
                onPressed: _tarihSec,
                child: const Text('Değiştir'),
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Tam kan', label: Text('Tam kan')),
                ButtonSegment(value: 'Aferez', label: Text('Aferez')),
              ],
              selected: {_tur},
              onSelectionChanged: (secim) => setState(() => _tur = secim.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _yer,
              decoration: alanStili('Nerede bağış yaptın?', Icons.place),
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
            const SizedBox(height: 16),
            Text(
              'Bağışa uygunluk kararını Kızılay hekimi verir, uygulama '
              'sadece hatırlatır.',
              style: TextStyle(color: solukRenk(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
