import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Bütün kayıtların aranabilir ve modüle göre filtrelenebilir listesi.
/// Yanlış girilen kayıtlar buradan düzeltilebilir ya da silinebilir.
class TumKayitlarEkrani extends StatefulWidget {
  const TumKayitlarEkrani({super.key});

  @override
  State<TumKayitlarEkrani> createState() => _TumKayitlarEkraniState();
}

class _TumKayitlarEkraniState extends State<TumKayitlarEkrani> {
  final _arama = TextEditingController();
  String? _modulFiltre;

  /// Kayıt koleksiyonuna yazan modüller.
  static const _kayitModulleri = ['geri_donusum', 'kan', 'esya', 'gonullu'];

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aranan = kucukHarf(_arama.text.trim());

    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final filtrelenen = veri.kayitlar.where((k) {
          if (_modulFiltre != null && k.modul != _modulFiltre) return false;
          if (aranan.isEmpty) return true;
          final m = modulBul(k.modul);
          final metin =
              kucukHarf('${m.baslik} ${m.kayitAciklamasi(k)} ${k.not}');
          return metin.contains(aranan);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('Bütün kayıtlar (${filtrelenen.length})'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _arama,
                  onChanged: (_) => setState(() {}),
                  decoration: alanStili('Kayıt veya not ara...', Icons.search)
                      .copyWith(
                    suffixIcon: aranan.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _arama.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FiltreHapi(
                      etiket: 'Tümü',
                      secili: _modulFiltre == null,
                      onTap: () => setState(() => _modulFiltre = null),
                    ),
                    for (final id in _kayitModulleri) ...[
                      const SizedBox(width: 8),
                      _FiltreHapi(
                        etiket: modulBul(id).baslik,
                        secili: _modulFiltre == id,
                        onTap: () => setState(() => _modulFiltre = id),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtrelenen.isEmpty
                    ? Center(
                        child: BosDurum(
                          ikon: Icons.list_alt_rounded,
                          metin: veri.kayitlar.isEmpty
                              ? 'Henüz kayıt yok.'
                              : 'Aramana uyan kayıt bulunamadı.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: filtrelenen.length,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Kart(
                            yariCap: 20,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: KayitSatiri(
                              kayit: filtrelenen[i],
                              menulu: true,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FiltreHapi extends StatelessWidget {
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  const _FiltreHapi({
    required this.etiket,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: secili ? Renkler.ana : kartRengi(context),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: secili ? Renkler.ana : kenarRengi(context),
          ),
        ),
        child: Text(
          etiket,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: secili ? Colors.white : null,
          ),
        ),
      ),
    );
  }
}
