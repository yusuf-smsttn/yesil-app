import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/sigara_ayar.dart';
import 'package:yesil_app/moduller/sigara/kriz_ekrani.dart';
import 'package:yesil_app/moduller/sigara/sigara_formu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// WHO'nun sigarayı bıraktıktan sonraki iyileşme çizelgesi.
class IyilesmeAsamasi {
  final Duration sure;
  final String zaman;
  final String aciklama;
  const IyilesmeAsamasi(this.sure, this.zaman, this.aciklama);
}

const iyilesmeAsamalari = <IyilesmeAsamasi>[
  IyilesmeAsamasi(
      Duration(minutes: 20), '20 dakika', 'Kalp atışı ve tansiyon düşer'),
  IyilesmeAsamasi(Duration(hours: 12), '12 saat',
      'Kandaki karbonmonoksit normale iner'),
  IyilesmeAsamasi(Duration(days: 14), '2–12 hafta',
      'Dolaşım iyileşir, akciğer fonksiyonu artar'),
  IyilesmeAsamasi(
      Duration(days: 30), '1–9 ay', 'Öksürük ve nefes darlığı azalır'),
  IyilesmeAsamasi(Duration(days: 365), '1 yıl',
      'Koroner kalp hastalığı riski içen birinin yaklaşık yarısına iner'),
  IyilesmeAsamasi(Duration(days: 365 * 5), '5 yıl',
      'İnme riski, 5–15 yıl içinde hiç içmeyenlerinkine iner'),
  IyilesmeAsamasi(Duration(days: 365 * 10), '10 yıl',
      'Akciğer kanseri riski içen birinin yaklaşık yarısına iner'),
  IyilesmeAsamasi(Duration(days: 365 * 15), '15 yıl',
      'Koroner kalp hastalığı riski hiç içmeyenlerinkiyle aynı olur'),
];

class SigaraSayfasi extends StatelessWidget {
  const SigaraSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final s = veri.sigara;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Sigarasız Yaşam'),
            actions: [
              if (s != null)
                IconButton(
                  tooltip: 'Bilgileri düzenle',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _ac(context, const SigaraFormu()),
                ),
            ],
          ),
          body: s == null ? _Baslangic() : _Icerik(s: s),
        );
      },
    );
  }
}

void _ac(BuildContext context, Widget ekran) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ekran));
}

class _Baslangic extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const BosDurum(
          ikon: Icons.smoke_free,
          metin: 'Bırakma tarihini, günde kaç sigara içtiğini ve paket fiyatını '
              'gir. Sigarasız günlerin, içilmeyen sigaralar ve biriken para '
              'buradan takip edilir.',
        ),
        FilledButton(
          onPressed: () => _ac(context, const SigaraFormu()),
          style: buyukButon,
          child: const Text('Başla'),
        ),
      ],
    );
  }
}

class _Icerik extends StatelessWidget {
  final SigaraAyar s;
  const _Icerik({required this.s});

  @override
  Widget build(BuildContext context) {
    final gecen = s.gecenSure;
    IyilesmeAsamasi? siradaki;
    for (final a in iyilesmeAsamalari) {
      if (gecen < a.sure) {
        siradaki = a;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ----------------------------------------------------- üst kart
        Kart(
          renk: Renkler.sigara,
          gecis: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Renkler.ana, Renkler.anaKoyu],
          ),
          yariCap: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${s.seriGun}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'gündür sigarasızsın',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SayiKutusu(
                      deger: sayiYaz(s.icilmeyenSigara),
                      etiket: 'içilmeyen sigara',
                      renk: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: SayiKutusu(
                      deger: paraYaz(s.birikenPara),
                      etiket: 'biriken para',
                      renk: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: SayiKutusu(
                      deger: '${s.atlatilanKriz}',
                      etiket: 'atlatılan kriz',
                      renk: Colors.white,
                    ),
                  ),
                ],
              ),
              if (s.hedefTutari > 0) ...[
                const SizedBox(height: 16),
                Text(
                  '${s.hedefAdi.isEmpty ? 'Hedef' : s.hedefAdi}: '
                  '${paraYaz(s.birikenPara)} / ${paraYaz(s.hedefTutari)}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 6),
                IlerlemeCubugu(deger: s.hedefIlerleme, renk: Renkler.adacayi),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Kart(
          child: Row(
            children: [
              const IkonDairesi(ikon: Icons.eco, renk: Renkler.ana),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Yere atılmayan ${sayiYaz(s.icilmeyenSigara)} izmarit. '
                  'İzmaritler doğada en sık rastlanan atıklardan.',
                ),
              ),
            ],
          ),
        ),

        // ------------------------------------------------------ düğmeler
        const SizedBox(height: 16),
        Kart(
          renk: Renkler.esya,
          gecis: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD97706), Color(0xFFB45309)],
          ),
          yariCap: 22,
          padding: const EdgeInsets.all(16),
          onTap: () => _ac(context, const KrizEkrani()),
          child: Row(
            children: [
              const Icon(Icons.air_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Şu an içme isteğim var',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Akciğer nefesi ve 3 dakikalık destek rehberi',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Destek al',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => telefonAc('171'),
                icon: const Icon(Icons.phone),
                label: const Text('ALO 171'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _ictim(context),
                child: const Text('İçtim'),
              ),
            ),
          ],
        ),

        // ------------------------------------------- iyileşme çizelgesi
        BolumBasligi(
          'Vücudundaki iyileşme',
          sag: TextButton(
            onPressed: () => baglantiAc(kaynakWho.adres),
            child: const Text('Kaynak: WHO'),
          ),
        ),
        Kart(
          child: Column(
            children: [
              for (final a in iyilesmeAsamalari)
                _AsamaSatiri(
                  asama: a,
                  tamam: gecen >= a.sure,
                  siradaki: identical(a, siradaki),
                  kalan: a.sure - gecen,
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _ictim(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Sayaç yeniden başlasın mı?'),
        content: const Text(
          'Sigarasız gün sayacın bugünden yeniden başlar. '
          'Geçmiş günlerin, biriken paran ve ağacın silinmez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Yeniden başlat'),
          ),
        ],
      ),
    );
    if (onay != true) return;

    veri.sigaraGuncelle({
      'oncekiSeriGunleri': s.oncekiSeriGunleri + s.seriGun,
      'seriBaslangici': Timestamp.now(),
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Olur böyle şeyler. Sayaç yeniden başladı, emeğin yerinde duruyor.',
        ),
      ),
    );
  }
}

class _AsamaSatiri extends StatelessWidget {
  final IyilesmeAsamasi asama;
  final bool tamam;
  final bool siradaki;
  final Duration kalan;

  const _AsamaSatiri({
    required this.asama,
    required this.tamam,
    required this.siradaki,
    required this.kalan,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final renk = tamam ? cs.primary : cs.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            tamam ? Icons.check_circle : Icons.radio_button_unchecked,
            color: siradaki ? Renkler.esya : renk,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asama.zaman,
                  style: TextStyle(fontWeight: FontWeight.bold, color: renk),
                ),
                Text(
                  asama.aciklama,
                  style: TextStyle(
                    color: tamam ? cs.onSurface : cs.outline,
                  ),
                ),
                if (siradaki)
                  Text(
                    'Bu aşamaya ${sureYaz(kalan)} kaldı',
                    style: const TextStyle(
                      color: Renkler.esya,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
