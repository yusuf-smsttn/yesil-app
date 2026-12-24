import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/ana/tum_kayitlar.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/saglik/saglik_sayfasi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/modul_karti.dart';
import 'package:yesil_app/widgetlar/orman_sahnesi.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Ana sayfa: selamlama + tema geçişi, bu ayın katkı özeti, özelleştirilebilir
/// odak kartı, iki küçük modül kartı ve son kayıtlar.
class AnaSayfa extends StatelessWidget {
  /// Orman kartına dokununca Kazanımlar sekmesine geçirir.
  final VoidCallback onOrman;
  const AnaSayfa({super.key, required this.onOrman});

  void _temaGecis(BuildContext context) {
    final yeni = koyuMu(context) ? 'acik' : 'koyu';
    veri.kullaniciGuncelle({'tema': yeni});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final k = veri.kullanici;
        final odak = modulBul(k?.odakModul ?? 'sigara');
        final digerleri =
            tumModuller.where((m) => m.id != odak.id).take(2).toList();
        final koyu = koyuMu(context);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: okunurRenk(context, Renkler.ana),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (k?.ad ?? '').isEmpty
                              ? 'Merhaba'
                              : 'Merhaba, ${k!.ad}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Kart(
                    yariCap: 16,
                    padding: const EdgeInsets.all(10),
                    onTap: () => _temaGecis(context),
                    child: Icon(
                      koyu ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                      size: 20,
                      color: koyu ? const Color(0xFFFBBF24) : Renkler.ana,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ---------------------------------------- aylık katkı özeti
              _AyOzetiKarti(kayitlar: veri.kayitlar),
              const SizedBox(height: 14),

              // ------------------------------------------- küçük orman kartı
              _OrmanOzeti(puan: toplamPuan(veri), onTap: onOrman),
              const SizedBox(height: 14),

              // ------------------------------------------------ odak kartı
              ListenableBuilder(
                listenable: veri.adimDinleyici,
                builder: (context, _) => _OdakKarti(modul: odak),
              ),
              const SizedBox(height: 12),

              // -------------------------------------------- hızlı su takibi
              _HizliSuCubugu(
                suMl: veri.bugun.suMl,
                hedefMl: k?.suHedefiMl ?? 2000,
              ),
              const SizedBox(height: 12),

              // -------------------------------------------- iki küçük kart
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < digerleri.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: ModulKarti(modul: digerleri[i])),
                  ],
                ],
              ),

              // ----------------------------------------------- son kayıtlar
              BolumBasligi(
                'Son iyilik kayıtların',
                sag: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TumKayitlarEkrani(),
                    ),
                  ),
                  child: const Text(
                    'Tümünü gör',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (veri.kayitlar.isEmpty)
                const Kart(
                  child: BosDurum(
                    ikon: Icons.add_circle_outline,
                    metin: 'Henüz kayıt yok. Ortadaki + düğmesiyle '
                        'ilk kaydını ekle.',
                  ),
                )
              else
                Column(
                  children: [
                    for (final kayit in veri.kayitlar.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Kart(
                          yariCap: 20,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: KayitSatiri(kayit: kayit),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Ormanın küçük resmi, seviyesi ve sonraki seviyeye kalan puan.
class _OrmanOzeti extends StatelessWidget {
  final int puan;
  final VoidCallback onTap;

  const _OrmanOzeti({required this.puan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final seviye = seviyeBul(puan);
    final vurgu = okunurRenk(context, Renkler.ana);

    return Kart(
      yariCap: 22,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 128,
            child: OrmanSahnesi(
              seviye: seviye.no,
              tamamlanan: tamamlananOrman(puan),
              hareketli: false,
              yariCap: 14,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yaşam Ormanın · Seviye ${seviye.no}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: vurgu,
                  ),
                ),
                Text(
                  seviye.ad,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                IlerlemeCubugu(
                  deger: seviyeIlerlemesi(puan),
                  renk: vurgu,
                  yukseklik: 6,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sonraki seviyeye ${kalanPuan(puan)} puan',
                  style: TextStyle(fontSize: 12, color: solukRenk(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bu ay girilen kayıt sayısı: orman yeşili geçişli özet kartı.
/// Dokununca üç değere göre dağılımı açılır.
class _AyOzetiKarti extends StatefulWidget {
  final List<Kayit> kayitlar;
  const _AyOzetiKarti({required this.kayitlar});

  @override
  State<_AyOzetiKarti> createState() => _AyOzetiKartiState();
}

class _AyOzetiKartiState extends State<_AyOzetiKarti> {
  // Karta dokununca dağılım açılıp kapanır: setState ile _acik tersine döner.
  bool _acik = false;

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    final buAy =
        widget.kayitlar.where((k) => ayniAy(k.tarih, simdi)).toList();
    int degerSayisi(Deger d) =>
        buAy.where((k) => modulBul(k.modul).deger == d).length;

    return Kart(
      renk: Renkler.ana,
      gecis: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Renkler.ana, Renkler.anaKoyu],
      ),
      yariCap: 26,
      padding: const EdgeInsets.all(20),
      onTap: () => setState(() => _acik = !_acik),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${ayVeYil(simdi)} özeti',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Renkler.adacayiPastel.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${buAy.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'kayıt',
                            style: TextStyle(
                              color: Renkler.adacayiPastel,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dağılımı görmek için dokun.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _acik ? Icons.expand_less_rounded : Icons.eco_rounded,
                  color: Renkler.adacayiPastel,
                  size: 26,
                ),
              ),
            ],
          ),
          if (_acik) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final d in Deger.values)
                    Expanded(
                      child: SayiKutusu(
                        deger: '${degerSayisi(d)}',
                        etiket: d.ad,
                        renk: Colors.white,
                        ortala: true,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kullanıcının seçtiği odak modül kartı: beyaz/koyu yükseltilmiş kart,
/// 3 sütunlu iç istatistik şeridi ve hedef ilerleme çubuğu.
class _OdakKarti extends StatelessWidget {
  final Modul modul;
  const _OdakKarti({required this.modul});

  void _degistir(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: kartRengi(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (pencere) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8, left: 4),
              child: Text(
                'Ana sayfada hangi modülü görmek istersin?',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            for (final m in tumModuller)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: IkonDairesi(ikon: m.ikon, renk: m.renk, boyut: 38),
                title: Text(
                  m.baslik,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: m.id == modul.id
                    ? Icon(Icons.check_circle_rounded,
                        color: okunurRenk(pencere, Renkler.ana))
                    : null,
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
    final ilerleme = modul.hedefIlerleme(veri);
    final yuzde = (ilerleme * 100).round();
    final vurgu = okunurRenk(context, modul.renk);

    return Kart(
      yariCap: 26,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => modul.sayfa()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IkonDairesi(ikon: modul.ikon, renk: modul.renk, boyut: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modul.baslik,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      modul.aciklama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: solukRenk(context)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _degistir(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: icKutuRengi(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kenarRengi(context)),
                  ),
                  child: const Text(
                    'Değiştir',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: solukRenk(context)),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: icKutuRengi(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < ozetler.length; i++) ...[
                    if (i > 0)
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: kenarRengi(context),
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SayiKutusu(
                          deger: ozetler[i].deger,
                          etiket: ozetler[i].etiket,
                          renk: i == 0 ? modul.renk : null,
                          ortala: true,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (hedefMetni.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hedefMetni,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: solukRenk(context),
                    ),
                  ),
                ),
                Text(
                  '%$yuzde',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: vurgu,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            IlerlemeCubugu(deger: ilerleme, renk: vurgu),
          ],
        ],
      ),
    );
  }
}

/// Ana sayfadan tek dokunuşla +250 ml su ekleme çubuğu.
class _HizliSuCubugu extends StatelessWidget {
  final int suMl;
  final int hedefMl;

  const _HizliSuCubugu({required this.suMl, required this.hedefMl});

  void _suEkle(BuildContext context) {
    veri.gunlukGuncelle(DateTime.now(), {'suMl': FieldValue.increment(250)});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('+250 ml su eklendi.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final oran = hedefMl <= 0 ? 0.0 : (suMl / hedefMl).clamp(0.0, 1.0);
    final suRengi = okunurRenk(context, Renkler.geriDonusum);

    return Kart(
      yariCap: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SaglikSayfasi()),
      ),
      child: Row(
        children: [
          const IkonDairesi(
            ikon: Icons.water_drop_rounded,
            renk: Renkler.geriDonusum,
            boyut: 38,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Günlük su',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: suRengi,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${sayiYaz(suMl)} / ${sayiYaz(hedefMl)} ml',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                IlerlemeCubugu(deger: oran, renk: suRengi, yukseklik: 6),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Renkler.geriDonusum,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _suEkle(context),
            child: const Text(
              '+250 ml',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
