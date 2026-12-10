import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/sigara_ayar.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Bırakma tarihi, günlük adet, paket fiyatı ve para hedefi formu.
class SigaraFormu extends StatefulWidget {
  const SigaraFormu({super.key});

  @override
  State<SigaraFormu> createState() => _SigaraFormuState();
}

class _SigaraFormuState extends State<SigaraFormu> {
  final _formKey = GlobalKey<FormState>();
  final _gunlukAdet = TextEditingController();
  final _paketFiyati = TextEditingController();
  final _paketAdedi = TextEditingController(text: '20');
  final _hedefAdi = TextEditingController();
  final _hedefTutari = TextEditingController();
  late DateTime _birakmaGunu;
  SigaraAyar? _mevcut;

  @override
  void initState() {
    super.initState();
    _mevcut = veri.sigara;
    final m = _mevcut;
    _birakmaGunu = m?.birakmaGunu ?? sadeceGun(DateTime.now());
    if (m != null) {
      _gunlukAdet.text = '${m.gunlukAdet}';
      _paketFiyati.text = m.paketFiyati.toStringAsFixed(0);
      _paketAdedi.text = '${m.paketAdedi}';
      _hedefAdi.text = m.hedefAdi;
      _hedefTutari.text =
          m.hedefTutari > 0 ? m.hedefTutari.toStringAsFixed(0) : '';
    }
  }

  @override
  void dispose() {
    _gunlukAdet.dispose();
    _paketFiyati.dispose();
    _paketAdedi.dispose();
    _hedefAdi.dispose();
    _hedefTutari.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _birakmaGunu,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (secilen != null) setState(() => _birakmaGunu = secilen);
  }

  String? _pozitifSayi(String? metin) {
    final s = sayiOku(metin ?? '');
    if (s == null || s <= 0) return 'Sıfırdan büyük bir sayı yaz.';
    return null;
  }

  void _kaydet() {
    if (!_formKey.currentState!.validate()) return;
    final m = _mevcut;

    // Daha önce "İçtim" denmediyse seri, bırakma gününden başlar.
    final seriBaslangici = (m == null || m.oncekiSeriGunleri == 0)
        ? _birakmaGunu
        : m.seriBaslangici;

    veri.sigaraKaydet(SigaraAyar(
      birakmaGunu: _birakmaGunu,
      seriBaslangici: seriBaslangici,
      oncekiSeriGunleri: m?.oncekiSeriGunleri ?? 0,
      gunlukAdet: sayiOku(_gunlukAdet.text)!.round(),
      paketFiyati: sayiOku(_paketFiyati.text)!,
      paketAdedi: sayiOku(_paketAdedi.text)!.round(),
      hedefAdi: _hedefAdi.text.trim(),
      hedefTutari: sayiOku(_hedefTutari.text) ?? 0,
      atlatilanKriz: m?.atlatilanKriz ?? 0,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sigarasız Yaşam'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Sayılar her gün bırakma tarihinden yeniden hesaplanır, '
                'senin bir şey girmen gerekmez.',
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: const Text('Bırakma günü'),
                subtitle: Text(tarihYaz(_birakmaGunu)),
                trailing: TextButton(
                  onPressed: _tarihSec,
                  child: const Text('Değiştir'),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _gunlukAdet,
                keyboardType: TextInputType.number,
                decoration: alanStili('Günde kaç sigara içiyordun?',
                    Icons.smoking_rooms),
                validator: _pozitifSayi,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paketFiyati,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: alanStili('Paket fiyatı (TL)', Icons.payments),
                validator: _pozitifSayi,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paketAdedi,
                keyboardType: TextInputType.number,
                decoration: alanStili('Paketteki adet', Icons.inventory),
                validator: _pozitifSayi,
              ),
              const SizedBox(height: 24),
              const Text(
                'Biriken parayla ne almak istersin? (isteğe bağlı)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hedefAdi,
                decoration: alanStili('Hedefin adı', Icons.flag_outlined),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hedefTutari,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: alanStili('Hedefin tutarı (TL)', Icons.savings),
                validator: (metin) {
                  final yazi = metin?.trim() ?? '';
                  if (yazi.isEmpty) return null;
                  final s = sayiOku(yazi);
                  if (s == null || s <= 0) {
                    return 'Sıfırdan büyük bir tutar yaz ya da boş bırak.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _kaydet,
                style: buyukButon,
                child: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
