import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/orman_sahnesi.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Kazanımlar ekranındaki Yaşam Ormanı kartı: hareketli orman resmi, sonraki
/// seviyeye kalan puan ve 20 seviyenin küçük resimleri. Oklarla ya da küçük
/// resimlere dokunarak diğer seviyeler önizlenebilir.
class OrmanKarti extends StatefulWidget {
  final int puan;

  const OrmanKarti({super.key, required this.puan});

  @override
  State<OrmanKarti> createState() => _OrmanKartiState();
}

class _OrmanKartiState extends State<OrmanKarti> {
  /// null ise kullanıcının gerçek seviyesi gösterilir, doluysa önizlenen.
  int? _onizlemeNo;

  void _onizle(int hedefNo, int gercekNo) {
    if (hedefNo < 1 || hedefNo > seviyeler.length) return;
    setState(() => _onizlemeNo = hedefNo == gercekNo ? null : hedefNo);
  }

  @override
  Widget build(BuildContext context) {
    final gercek = seviyeBul(widget.puan);
    final onizlemede = _onizlemeNo != null;
    final gosterilen = onizlemede ? seviyeler[_onizlemeNo! - 1] : gercek;
    final koruSayisi = tamamlananOrman(widget.puan);
    final koyu = koyuMu(context);
    final vurgu = okunurRenk(context, Renkler.ana);

    return Kart(
      yariCap: 28,
      padding: const EdgeInsets.all(16),
      gecis: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: koyu
            ? [const Color(0xFF18281E), Renkler.koyuKart]
            : [Renkler.adacayiPastel, const Color(0xFFF6FAF6), Colors.white],
      ),
      kenarlik: koyu
          ? const Color(0xFF2B3E32)
          : Renkler.adacayi.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _baslik(context, gosterilen, gercek, onizlemede),
          const SizedBox(height: 12),

          // AnimatedSwitcher: seviye değişince eski resim solup kaybolur,
          // yenisi belirir. ValueKey, resmin değiştiğini anlamasını sağlar.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: OrmanSahnesi(
              key: ValueKey(gosterilen.no),
              seviye: gosterilen.no,
              tamamlanan: koruSayisi,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: vurgu),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Yeni gelen: ${gosterilen.yenilik}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (onizlemede)
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _onizlemeNo = null),
                icon: const Icon(Icons.replay_rounded, size: 16),
                label: Text('Kendi seviyene dön (${gercek.no})'),
              ),
            ),
          const SizedBox(height: 10),
          _IlerlemeKutusu(puan: widget.puan),
          if (koruSayisi > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.forest_rounded, size: 18, color: vurgu),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Korunda $koruSayisi orman var. Uzaktaki tepede duruyor.',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bütün seviyeler',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: solukRenk(context),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _puanBilgisiAc(context),
                icon: const Icon(Icons.info_outline_rounded, size: 16),
                label: const Text('Nasıl puan alırım?'),
              ),
            ],
          ),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: seviyeler.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _KucukSeviye(
                seviye: seviyeler[i],
                secili: seviyeler[i].no == gosterilen.no,
                ulasildi: seviyeler[i].no <= gercek.no,
                onTap: () => _onizle(seviyeler[i].no, gercek.no),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _baslik(
    BuildContext context,
    Seviye gosterilen,
    Seviye gercek,
    bool onizlemede,
  ) {
    final simdi = DateTime.now();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${onizlemede ? 'Önizleme' : 'Yaşam Ormanın'} · '
                'Seviye ${gosterilen.no}/${seviyeler.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: okunurRenk(context, Renkler.ana),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                gosterilen.ad,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${mevsimBul(simdi).ad}, ${vakitBul(simdi).ad}',
                style: TextStyle(fontSize: 12, color: solukRenk(context)),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Önceki seviye',
          onPressed: gosterilen.no > 1
              ? () => _onizle(gosterilen.no - 1, gercek.no)
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        const SizedBox(width: 4),
        IconButton.filledTonal(
          tooltip: 'Sonraki seviye',
          onPressed: gosterilen.no < seviyeler.length
              ? () => _onizle(gosterilen.no + 1, gercek.no)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  void _puanBilgisiAc(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ormanı büyüten puanlar'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final kural in puanKurallari)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(kural, style: const TextStyle(height: 1.35)),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(c).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}

/// Sonraki seviyenin adı, kalan puan ve ilerleme çubuğu.
class _IlerlemeKutusu extends StatelessWidget {
  final int puan;
  const _IlerlemeKutusu({required this.puan});

  @override
  Widget build(BuildContext context) {
    final sonraki = sonrakiSeviye(seviyeBul(puan));
    final ilerleme = seviyeIlerlemesi(puan);
    final vurgu = okunurRenk(context, Renkler.ana);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: koyuMu(context)
            ? const Color(0xFF121814)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kenarRengi(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sonraki == null
                      ? 'Orman koruya dikilecek'
                      : 'Sıradaki: ${sonraki.ad}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: solukRenk(context),
                  ),
                ),
              ),
              Text(
                '${kalanPuan(puan)} puan kaldı',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: vurgu,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          IlerlemeCubugu(deger: ilerleme, renk: vurgu),
          const SizedBox(height: 6),
          Text(
            'Toplam ${sayiYaz(puan)} puan',
            style: TextStyle(fontSize: 12, color: solukRenk(context)),
          ),
        ],
      ),
    );
  }
}

/// Listedeki bir seviye: küçük resmi ve numarası. Henüz ulaşılmayanlar soluk
/// ve kilitli görünür, yine de dokununca önizlenir.
class _KucukSeviye extends StatelessWidget {
  final Seviye seviye;
  final bool secili;
  final bool ulasildi;
  final VoidCallback onTap;

  const _KucukSeviye({
    required this.seviye,
    required this.secili,
    required this.ulasildi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final vurgu = okunurRenk(context, Renkler.ana);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 108,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: secili ? vurgu : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Opacity(
                opacity: ulasildi || secili ? 1 : 0.45,
                child: OrmanSahnesi(
                  seviye: seviye.no,
                  hareketli: false,
                  yariCap: 11,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!ulasildi) ...[
                  Icon(Icons.lock_outline_rounded,
                      size: 12, color: solukRenk(context)),
                  const SizedBox(width: 3),
                ],
                Text(
                  'Seviye ${seviye.no}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: secili ? FontWeight.w800 : FontWeight.w600,
                    color: secili ? vurgu : solukRenk(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
