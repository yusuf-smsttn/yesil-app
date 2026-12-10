import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Geri dönüşüm teslim formu: tür, miktar ve teslim noktası.
/// QR ile açıldıysa nokta sabitlenir ve kayıt "doğrulanmış" sayılır.
class GeriDonusumFormu extends StatefulWidget {
  final String? baslangicTuru;
  final String? noktaId;
  final bool qrIle;

  const GeriDonusumFormu({
    super.key,
    this.baslangicTuru,
    this.noktaId,
    this.qrIle = false,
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

  @override
  void initState() {
    super.initState();
    final nokta = noktaBul(widget.noktaId);
    _noktaId = nokta?.id;
    _tur = widget.baslangicTuru ??
        (nokta != null ? nokta.turler.first : atikTurleri.first.id);
  }

  @override
  void dispose() {
    _miktar.dispose();
    _not.dispose();
    super.dispose();
  }

  void _kaydet() {
    if (!_formKey.currentState!.validate()) return;
    final tur = atikTuruBul(_tur);
    const modul = GeriDonusumModulu();

    // QR ile doğrulanan teslim her zaman puan alır. Elle girişte günde
    // en fazla 5 teslim puan kazandırır, sonrası kaydedilir ama puansızdır.
    final puanAlir = widget.qrIle ||
        bugunElleTeslim(veri) < GeriDonusumModulu.gunlukElleSinir;

    final kayit = Kayit(
      modul: modul.id,
      tarih: DateTime.now(),
      tur: tur.id,
      miktar: sayiOku(_miktar.text)!,
      birim: tur.birim,
      noktaId: _noktaId,
      qrIle: widget.qrIle,
      not: _not.text.trim(),
    );
    veri.kayitEkle(kayit.puanIle(puanAlir ? modul.puan(kayit) : 0));

    final mesaj = puanAlir
        ? tur.etkiMetni(kayit.miktar)
        : '${tur.etkiMetni(kayit.miktar)} · Günlük 5 elle giriş puan sınırına '
            'ulaşıldı, kayıt yine de eklendi.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mesaj)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tur = atikTuruBul(_tur);
    final miktar = sayiOku(_miktar.text) ?? 0;
    final qrNoktasi = widget.qrIle ? noktaBul(widget.noktaId) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geri dönüşüm teslimi'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (qrNoktasi != null) ...[
                Container(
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
                        child: Text('QR ile doğrulandı: ${qrNoktasi.ad}'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              DropdownButtonFormField<String>(
                initialValue: _tur,
                isExpanded: true,
                decoration: alanStili('Atık türü', tur.ikon),
                items: [
                  for (final t in atikTurleri)
                    DropdownMenuItem(value: t.id, child: Text(t.ad)),
                ],
                onChanged: (deger) {
                  if (deger != null) setState(() => _tur = deger);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _miktar,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: alanStili('Miktar', Icons.scale).copyWith(
                  suffixText: tur.birim,
                ),
                onChanged: (_) => setState(() {}),
                validator: (m) {
                  final s = sayiOku(m ?? '');
                  if (s == null || s <= 0) return 'Sıfırdan büyük bir miktar yaz.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              if (qrNoktasi == null)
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _not,
                decoration: alanStili('Not (isteğe bağlı)', Icons.notes),
              ),
              const SizedBox(height: 16),
              if (miktar > 0)
                Text(
                  tur.etkiMetni(miktar),
                  style: TextStyle(
                    color: okunurRenk(context, Renkler.geriDonusum),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (tur.kaynak.isNotEmpty)
                Text(
                  'Kaynak: ${tur.kaynak}',
                  style: TextStyle(fontSize: 12, color: solukRenk(context)),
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
