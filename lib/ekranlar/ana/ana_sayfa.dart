import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/ana/tum_kayitlar.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/modul_karti.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/widgetlar/orman.dart';
import 'package:yesil_app/yardimci.dart';

/// Ana sayfa: selamlama, bu ayın özeti, odak kartı, iki küçük kart ve son kayıtlar.
class AnaSayfa extends StatelessWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final k = veri.kullanici;
        final odak = modulBul(k?.odakModul ?? 'sigara');
        final digerleri =
            tumModuller.where((m) => m.id != odak.id).take(2).toList();
        final puan = toplamPuan(veri);
        final seviye = seviyeBul(puan);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ------------------------------------------------ selamlama
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gunVeTarih(DateTime.now()),
                          style: TextStyle(color: solukRenk(context)),
                        ),
                        Text(
                          (k?.ad ?? '').isEmpty
                              ? 'Merhaba'
                              : 'Merhaba, ${k!.ad}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: 'Seviye ${seviye.no} · ${seviye.ad}',
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: FittedBox(
                        child: AgacCizimi(
                          seviye: seviye.no,
                          zeminRengi: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.12),
                          ikonRengi: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _AyOzetiKarti(kayitlar: veri.kayitlar),
              const SizedBox(height: 12),
              _OdakKarti(modul: odak),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < digerleri.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: ModulKarti(modul: digerleri[i])),
                  ],
                ],
              ),
              BolumBasligi(
                'Son kayıtlar',
                sag: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TumKayitlarEkrani(),
                    ),
                  ),
                  child: const Text('Tümünü gör'),
                ),
              ),
              Kart(
                child: veri.kayitlar.isEmpty
                    ? const BosDurum(
                        ikon: Icons.add_circle_outline,
                        metin: 'Henüz kayıt yok. Alttaki + düğmesiyle '
                            'ilk kaydını ekle.',
                      )
                    : Column(
                        children: [
                          for (final kayit in veri.kayitlar.take(3))
                            KayitSatiri(kayit: kayit),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bu ay girilen kayıt sayısı. Dokununca üç değere göre dağılımı açılır.
class _AyOzetiKarti extends StatefulWidget {
  final List<Kayit> kayitlar;
  const _AyOzetiKarti({required this.kayitlar});

  @override
  State<_AyOzetiKarti> createState() => _AyOzetiKartiState();
}

class _AyOzetiKartiState extends State<_AyOzetiKarti> {
  bool _acik = false;

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    final buAy =
        widget.kayitlar.where((k) => ayniAy(k.tarih, simdi)).toList();
    int degerSayisi(Deger d) =>
        buAy.where((k) => modulBul(k.modul).deger == d).length;

    return Kart(
      onTap: () => setState(() => _acik = !_acik),
      child: Column(
        children: [
          Row(
            children: [
              const IkonDairesi(ikon: Icons.calendar_month, renk: Renkler.ana),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Bu ay ${buAy.length} katkı kaydettin',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Icon(_acik ? Icons.expand_less : Icons.expand_more),
            ],
          ),
          if (_acik) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (final d in Deger.values)
                  Expanded(
                    child: SayiKutusu(
                      deger: '${degerSayisi(d)}',
                      etiket: d.ad,
                      renk: Renkler.ana,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Kullanıcının seçtiği modülün üç özet sayısı ve hedef çubuğu.
class _OdakKarti extends StatelessWidget {
  final Modul modul;
  const _OdakKarti({required this.modul});

  void _degistir(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (pencere) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final m in tumModuller)
              ListTile(
                leading: IkonDairesi(ikon: m.ikon, renk: m.renk),
                title: Text(m.baslik),
                trailing: m.id == modul.id ? const Icon(Icons.check) : null,
                onTap: () {
                  veri.kullaniciGuncelle({'odakModul': m.id});
                  Navigator.of(pencere).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ozetler = modul.ozet(veri);
    final hedefMetni = modul.hedefMetni(veri);

    return Kart(
      renk: modul.renk,
      padding: const EdgeInsets.all(20),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => modul.sayfa()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(modul.ikon, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  modul.baslik,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => _degistir(context),
                child: const Text('Değiştir'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final o in ozetler)
                Expanded(
                  child: SayiKutusu(
                    deger: o.deger,
                    etiket: o.etiket,
                    renk: Colors.white,
                  ),
                ),
            ],
          ),
          if (hedefMetni.isNotEmpty) ...[
            const SizedBox(height: 14),
            IlerlemeCubugu(
              deger: modul.hedefIlerleme(veri),
              renk: Colors.white,
            ),
            const SizedBox(height: 6),
            Text(hedefMetni, style: const TextStyle(color: Colors.white70)),
          ],
        ],
      ),
    );
  }
}
