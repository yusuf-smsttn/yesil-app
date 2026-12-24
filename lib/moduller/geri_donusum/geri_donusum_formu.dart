import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Geri dönüşüm teslim formu: tür, miktar, tarih ve teslim noktası.
/// QR ile açıldıysa nokta sabitlenir ve kayıt "doğrulanmış" sayılır.
/// [depozitolu] ile açılırsa depozito iadesi seçili gelir.
/// [duzenlenen] verilirse yeni kayıt açılmaz, o kayıt değiştirilir.
class GeriDonusumFormu extends StatefulWidget {
  final String? baslangicTuru;
  final String? noktaId;
  final bool qrIle;
  final bool depozitolu;
  final Kayit? duzenlenen;

  const GeriDonusumFormu({
    super.key,
    this.baslangicTuru,
    this.noktaId,
    this.qrIle = false,
    this.depozitolu = false,
    this.duzenlenen,
  });

  @override
  State<GeriDonusumFormu> createState() => _GeriDonusumFormuState();
}

class _GeriDonusumFormuState extends State<GeriDonusumFormu> {
  final _formKey = GlobalKey<FormState>();
  final _miktar = TextEditingController(text: '1');
  final _not = TextEditingController();
  late String _tur;
  String? _noktaId;
  DateTime _tarih = DateTime.now();

  /// Kayıt QR ile mi doğrulandı? Düzenlemede eski kaydın değeri korunur.
  bool _qrIle = false;

  /// Miktar kilo yerine kutu ya da şişe adediyle mi giriliyor?
  bool _adetle = false;

  /// Depozito iadesi mi? Öyleyse miktar her zaman adettir.
  bool _depozitolu = false;

  @override
  void initState() {
    super.initState();
    final eski = widget.duzenlenen;
    if (eski != null) {
      final tur = atikTuruBul(eski.tur);
      _tur = tur.id;
      _miktar.text = kisaSayi(eski.miktar);
      _not.text = eski.not;
      _tarih = eski.tarih;
      _noktaId = noktaBul(eski.noktaId)?.id;
      _qrIle = eski.qrIle;
      _adetle = tur.adetleSayilir && eski.birim == tur.adetBirimi;
      _depozitolu = eski.depozito > 0;
      return;
    }

    _qrIle = widget.qrIle;
    _depozitolu = widget.depozitolu;
    _adetle = widget.depozitolu;
    final nokta = noktaBul(widget.noktaId);
    _noktaId = nokta?.id;
    final istenen = widget.baslangicTuru;
    if (nokta == null) {
      _tur = istenen ?? (widget.depozitolu ? 'plastik' : atikTurleri.first.id);
    } else if (istenen != null && nokta.turler.contains(istenen)) {
      _tur = istenen;
    } else {
      // QR'ı okutulan nokta bu türü kabul etmiyorsa, kabul ettiği ilk tür.
      _tur = nokta.turler.first;
    }
  }

  @override
  void dispose() {
    _miktar.dispose();
    _not.dispose();
    super.dispose();
  }

  /// Listede gösterilecek türler. QR'da yalnız o noktanın kabul ettikleri,
  /// depozitoda yalnız şişe ve kutular.
  List<AtikTuru> _secilebilirTurler() {
    final nokta = _qrIle ? noktaBul(_noktaId) : null;
    return atikTurleri.where((t) {
      if (_depozitolu && !t.adetleSayilir) return false;
      return nokta == null || nokta.turler.contains(t.id);
    }).toList();
  }

  void _turDegisti(String? id) {
    if (id == null) return;
    setState(() {
      _tur = id;
      if (!atikTuruBul(id).adetleSayilir) {
        _adetle = false;
        _depozitolu = false;
      }
    });
  }

  void _depozitoDegisti(bool acik) {
    setState(() {
      _depozitolu = acik;
      if (acik) _adetle = true;
    });
  }

  String? _miktarKontrol(String? metin) {
    final sayi = sayiOku(metin ?? '');
    if (sayi == null || sayi <= 0) return 'Sıfırdan büyük bir miktar yaz.';
    if (sayi > 500) return 'Tek kayıtta en fazla 500 girilebilir.';
    if (_adetle && sayi != sayi.roundToDouble()) {
      return 'Adet tam sayı olmalı.';
    }
    return null;
  }

  void _kaydet() {
    if (!_formKey.currentState!.validate()) return;
    final tur = atikTuruBul(_tur);
    final miktar = sayiOku(_miktar.text)!;
    const modul = GeriDonusumModulu();

    final kayit = Kayit(
      id: widget.duzenlenen?.id,
      modul: modul.id,
      tarih: _tarih,
      tur: tur.id,
      miktar: miktar,
      birim: _adetle ? tur.adetBirimi : tur.birim,
      noktaId: _noktaId,
      qrIle: _qrIle,
      not: _not.text.trim(),
      depozito: _depozitolu ? miktar * depozitoTutari : 0,
    );
    final puan = modul.puan(kayit, veri);
    if (widget.duzenlenen == null) {
      veri.kayitEkle(kayit.puanIle(puan));
    } else {
      veri.kayitYaz(kayit.puanIle(puan));
    }

    var mesaj = tur.etkiMetni(_adetle ? miktar * tur.adetKg : miktar);
    if (_depozitolu) mesaj += ' · ${paraYaz(kayit.depozito)} geri aldın';
    if (puan == 0) {
      mesaj += ' · O gün elle girilen 5 teslimin puanı doldu, kayıt puansız '
          'eklendi.';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mesaj)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tur = atikTuruBul(_tur);
    final miktar = sayiOku(_miktar.text) ?? 0;
    final qrNoktasi = _qrIle ? noktaBul(_noktaId) : null;
    final secilebilir = _secilebilirTurler();
    final aciklama = TextStyle(fontSize: 12, color: solukRenk(context));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.duzenlenen == null ? 'Geri dönüşüm teslimi' : 'Kaydı düzenle',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (qrNoktasi != null) ...[
                _qrBilgisi(qrNoktasi, secilebilir),
                const SizedBox(height: 16),
              ],
              DropdownButtonFormField<String>(
                // Tür listesi değişince kutu yeniden kurulsun diye key veriliyor.
                key: ValueKey('tur-$_depozitolu'),
                initialValue: _tur,
                isExpanded: true,
                decoration: alanStili('Atık türü', tur.ikon),
                items: [
                  for (final t in secilebilir)
                    DropdownMenuItem(value: t.id, child: Text(t.ad)),
                ],
                onChanged: _turDegisti,
              ),
              if (tur.adetleSayilir) ...[
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Depozito iadesi'),
                  subtitle: const Text(
                    'Depozito işaretli ambalaj, tanesi 1 TL',
                  ),
                  value: _depozitolu,
                  onChanged: _depozitoDegisti,
                ),
                if (!_depozitolu)
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(tur.birim)),
                      ButtonSegment(
                        value: true,
                        label: Text('${tur.adetBirimi} (${tur.adetHacmi})'),
                      ),
                    ],
                    selected: {_adetle},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setState(() => _adetle = s.first),
                  ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _miktar,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: alanStili('Miktar', Icons.scale).copyWith(
                  suffixText: _adetle ? tur.adetBirimi : tur.birim,
                ),
                onChanged: (_) => setState(() {}),
                validator: _miktarKontrol,
              ),
              const SizedBox(height: 4),
              // QR ile doğrulanan teslimin günü değiştirilemez.
              if (!_qrIle)
                TarihSatiri(
                  tarih: _tarih,
                  onSecildi: (gun) => setState(() => _tarih = gun),
                ),
              if (!_qrIle && !_depozitolu) ...[
                const SizedBox(height: 4),
                DropdownButtonFormField<String?>(
                  initialValue: _noktaId,
                  isExpanded: true,
                  decoration: alanStili('Teslim noktası', Icons.place),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Belirtmek istemiyorum'),
                    ),
                    for (final n in teslimNoktalari)
                      DropdownMenuItem<String?>(
                        value: n.id,
                        child: Text(n.ad),
                      ),
                  ],
                  onChanged: (deger) => setState(() => _noktaId = deger),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _not,
                decoration: alanStili('Not (isteğe bağlı)', Icons.notes),
              ),
              const SizedBox(height: 16),
              if (miktar > 0)
                Text(
                  tur.etkiMetni(_adetle ? miktar * tur.adetKg : miktar),
                  style: TextStyle(
                    color: okunurRenk(context, Renkler.geriDonusum),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (tur.kaynak.isNotEmpty)
                Text('Kaynak: ${tur.kaynak}', style: aciklama),
              if (_adetle)
                Text(
                  '1 ${tur.adetBirimi} (${tur.adetHacmi}) '
                  '${kisaSayi(tur.adetGram)} g sayılır.',
                  style: aciklama,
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

  Widget _qrBilgisi(TeslimNoktasi nokta, List<AtikTuru> turler) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Renkler.geriDonusum.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, color: Renkler.geriDonusum),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'QR ile doğrulandı: ${nokta.ad}. Kabul edilenler: '
              '${turler.map((t) => t.ad).join(', ')}.',
            ),
          ),
        ],
      ),
    );
  }
}
