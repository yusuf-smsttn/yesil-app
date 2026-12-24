import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_formu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/qr_okuyucu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

class GeriDonusumSayfasi extends StatelessWidget {
  const GeriDonusumSayfasi({super.key});

  void _formAc(
    BuildContext context, {
    String? tur,
    String? noktaId,
    bool qrIle = false,
    bool depozitolu = false,
  }) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GeriDonusumFormu(
        baslangicTuru: tur,
        noktaId: noktaId,
        qrIle: qrIle,
        depozitolu: depozitolu,
      ),
    ));
  }

  Future<void> _qrOkut(BuildContext context) async {
    final metin = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const QrOkuyucu()),
    );
    if (metin == null || !context.mounted) return;

    final nokta = qrdanNokta(metin);
    if (nokta == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu QR bir teslim noktasına ait değil.')),
      );
      return;
    }
    _formAc(context, noktaId: nokta.id, qrIle: true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final teslimler = veri.modulKayitlari('geri_donusum');

        return Scaffold(
          appBar: AppBar(
            title: const Text('Geri Dönüşüm'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Kart(
                renk: Renkler.geriDonusum,
                gecis: modulGecisi(Renkler.geriDonusum),
                yariCap: 28,
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SayiKutusu(
                        deger: '${teslimler.length}',
                        etiket: 'toplam teslim',
                        renk: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: SayiKutusu(
                        deger: co2Yaz(buAyinCo2(veri)),
                        etiket: 'bu ay önlenen CO2',
                        renk: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: SayiKutusu(
                        deger: co2Yaz(toplamCo2(veri)),
                        etiket: 'toplam CO2',
                        renk: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _qrOkut(context),
                style: FilledButton.styleFrom(
                  backgroundColor: Renkler.geriDonusum,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Teslim noktasında QR okut'),
              ),
              const SizedBox(height: 12),
              _DepozitoKarti(
                kazanilan: toplamDepozito(veri),
                onKaydet: () => _formAc(context, depozitolu: true),
              ),
              const BolumBasligi('Ne teslim ettin?'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  for (final t in atikTurleri)
                    Kart(
                      padding: const EdgeInsets.all(12),
                      onTap: () => _formAc(context, tur: t.id),
                      child: Row(
                        children: [
                          IkonDairesi(
                            ikon: t.ikon,
                            renk: Renkler.geriDonusum,
                            boyut: 34,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t.ad,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const BolumBasligi('Teslim noktaları'),
              Kart(
                child: Column(
                  children: [
                    for (final n in teslimNoktalari)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const IkonDairesi(
                          ikon: Icons.place,
                          renk: Renkler.geriDonusum,
                        ),
                        title: Text(n.ad),
                        subtitle: Text(
                          n.turler.map((id) => atikTuruBul(id).ad).join(', '),
                        ),
                        trailing: const Chip(label: Text('örnek veri')),
                        onTap: () => _formAc(context, noktaId: n.id),
                      ),
                  ],
                ),
              ),
              const BolumBasligi('Son teslimler'),
              Kart(
                child: teslimler.isEmpty
                    ? const BosDurum(
                        ikon: Icons.recycling,
                        metin: 'Henüz teslim kaydın yok.',
                      )
                    : Column(
                        children: [
                          for (final k in teslimler.take(10))
                            KayitSatiri(kayit: k, menulu: true),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                'CO2 katsayıları EPA WARM\'dan, su kirliliği bilgileri Çevre ve '
                'Şehircilik Bakanlığı\'ndan alındı. Elle girilen teslimlerde '
                'günde en fazla 5 teslim ormanını büyütür.',
                style: TextStyle(color: solukRenk(context), fontSize: 12),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

/// Depozitolu şişe ve kutu iadesi (DOA): geri alınan para, kayıt düğmesi ve
/// resmi iade noktası haritasının bağlantısı.
class _DepozitoKarti extends StatelessWidget {
  final double kazanilan;
  final VoidCallback onKaydet;

  const _DepozitoKarti({required this.kazanilan, required this.onKaydet});

  @override
  Widget build(BuildContext context) {
    return Kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IkonDairesi(
                ikon: Icons.savings_rounded,
                renk: Renkler.esya,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Depozito iadesi',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              Text(
                paraYaz(kazanilan),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: okunurRenk(context, Renkler.esya),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Depozito işaretli boş şişe ve kutuyu ezmeden, barkodu okunur '
            'halde iade noktasına ver, tanesi için 1 TL geri al. Depozitoyu '
            'DOA yürütüyor, uygulama yalnız kaydını tutar.',
            style: TextStyle(fontSize: 13, color: solukRenk(context)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onKaydet,
                  child: const Text('İade kaydet'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => baglantiAc(iadeNoktasiAdresi),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Nokta bul'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
