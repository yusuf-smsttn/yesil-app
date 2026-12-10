import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/cizim.dart';
import 'package:yesil_app/widgetlar/ortak.dart';

/// Yaşam Ormanı: katkı arttıkça büyüyen vektör ağaç çizimi, aşama önizleme
/// okları ve yatay kaydırmalı 10 aşamalı büyüme yolculuğu.
class OrmanKarti extends StatefulWidget {
  final int puan;

  const OrmanKarti({super.key, required this.puan});

  @override
  State<OrmanKarti> createState() => _OrmanKartiState();
}

class _OrmanKartiState extends State<OrmanKarti> {
  /// Null ise kullanıcının gerçek seviyesi gösterilir; doluysa önizlenen seviye.
  int? _onizlemeNo;

  static const _asamaIkonlari = <IconData>[
    Icons.spa_rounded,
    Icons.eco_rounded,
    Icons.nature_rounded,
    Icons.park_rounded,
    Icons.forest_rounded,
    Icons.local_florist_rounded,
    Icons.park_rounded,
    Icons.landscape_rounded,
    Icons.terrain_rounded,
    Icons.auto_awesome_rounded,
  ];

  void _onizle(int hedefNo, int gercekNo) {
    final sinirli = hedefNo.clamp(1, seviyeler.length);
    setState(() => _onizlemeNo = sinirli == gercekNo ? null : sinirli);
  }

  @override
  Widget build(BuildContext context) {
    final gercek = seviyeBul(widget.puan);
    final gosterilen = _onizlemeNo == null
        ? gercek
        : seviyeler[_onizlemeNo! - 1];
    final onizlemede = _onizlemeNo != null;
    final sonraki = sonrakiSeviye(gercek);
    final ilerleme = seviyeIlerlemesi(widget.puan);
    final yuzde = (ilerleme * 100).round();
    final koyu = koyuMu(context);

    return Kart(
      yariCap: 28,
      padding: const EdgeInsets.all(18),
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      onizlemede
                          ? 'AŞAMA ÖNİZLEME · SEVİYE ${gosterilen.no}/${seviyeler.length}'
                          : 'YAŞAM ORMANIN · SEVİYE ${gercek.no}/${seviyeler.length}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: okunurRenk(context, Renkler.ana),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      gosterilen.ad,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                decoration: BoxDecoration(
                  color: icKutuRengi(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kenarRengi(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _OkDugmesi(
                      ikon: Icons.chevron_left_rounded,
                      aktif: gosterilen.no > 1,
                      onTap: () => _onizle(gosterilen.no - 1, gercek.no),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Aşama',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: solukRenk(context),
                        ),
                      ),
                    ),
                    _OkDugmesi(
                      ikon: Icons.chevron_right_rounded,
                      aktif: gosterilen.no < seviyeler.length,
                      onTap: () => _onizle(gosterilen.no + 1, gercek.no),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: AgacCizimi(
                key: ValueKey(gosterilen.no),
                seviye: gosterilen.no,
              ),
            ),
          ),
          if (onizlemede) ...[
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => setState(() => _onizlemeNo = null),
                icon: const Icon(Icons.replay_rounded, size: 15),
                label: Text(
                  'Kendi seviyene dön (Seviye ${gercek.no})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ] else
            const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: koyu
                  ? const Color(0xFF121814)
                  : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kenarRengi(context)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sonraki == null
                            ? 'Ormanın zirveye ulaştı!'
                            : 'Sonraki aşama: ${sonraki.ad}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: solukRenk(context),
                        ),
                      ),
                    ),
                    Text(
                      sonraki == null ? 'Tamamlandı' : '%$yuzde',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: okunurRenk(context, Renkler.ana),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                IlerlemeCubugu(
                  deger: ilerleme,
                  renk: okunurRenk(context, Renkler.ana),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'BÜYÜME YOLCULUĞU',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: solukRenk(context),
                ),
              ),
              const Spacer(),
              Text(
                'Dokun ve önizle →',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: okunurRenk(context, Renkler.ana),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: seviyeler.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final s = seviyeler[i];
                final secili = s.no == gosterilen.no;
                final ulasildi = s.no <= gercek.no;
                final zemin = secili
                    ? Renkler.ana
                    : ulasildi
                        ? (koyu
                            ? Renkler.ana.withValues(alpha: 0.3)
                            : Renkler.adacayiPastel)
                        : icKutuRengi(context);
                final metinRengi = secili
                    ? Colors.white
                    : ulasildi
                        ? Theme.of(context).colorScheme.onSurface
                        : solukRenk(context);

                return GestureDetector(
                  onTap: () => _onizle(s.no, gercek.no),
                  child: Opacity(
                    opacity: secili || ulasildi ? 1 : 0.7,
                    child: Container(
                      width: 82,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: zemin,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: secili
                              ? Renkler.ana
                              : ulasildi
                                  ? Renkler.ana.withValues(alpha: 0.3)
                                  : kenarRengi(context),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _asamaIkonlari[i],
                            size: 18,
                            color: secili
                                ? Colors.white
                                : okunurRenk(context, Renkler.ana),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Seviye ${s.no}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: metinRengi,
                            ),
                          ),
                          Text(
                            s.ad.split(' ').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              color: metinRengi.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OkDugmesi extends StatelessWidget {
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  const _OkDugmesi({
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: aktif ? onTap : null,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: kartRengi(context),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          ikon,
          size: 16,
          color: aktif
              ? Theme.of(context).colorScheme.onSurface
              : solukRenk(context).withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

/// Seviyeye göre büyüyen vektör ağaç / orman illüstrasyonu.
class AgacCizimi extends StatelessWidget {
  final int seviye;
  final double genislik;
  final double yukseklik;

  const AgacCizimi({
    super.key,
    required this.seviye,
    this.genislik = 200,
    this.yukseklik = 136,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: genislik,
      height: yukseklik,
      child: CustomPaint(painter: _AgacCizici(seviye: seviye)),
    );
  }
}

/// Ağacı çizen sınıf. CustomPainter'dan kalıtım alır (extends) ve paint
/// metodunu ezer (override). Çizim 200 x 136'lık bir alana göre yazıldı,
/// canvas.scale ile ekrandaki boyuta büyütülür.
/// Her aşamada sırayla gölge, gövde ve dallar, sonra yaprak kümeleri çizilir.
/// Sonradan çizilen önde görünür.
class _AgacCizici extends CustomPainter {
  final int seviye;
  const _AgacCizici({required this.seviye});

  static const _kahve = Color(0xFF5C4033); // gövde ve dallar
  static const _yaprak = Color(0xFF528F6B); // orta tonda yeşil
  static final _golge = Renkler.adacayi.withValues(alpha: 0.38);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 136);

    // 10 seviye 4 çizimle gösteriliyor.
    if (seviye <= 2) {
      _filiz(canvas);
    } else if (seviye <= 4) {
      _fidan(canvas);
    } else if (seviye <= 7) {
      _agac(canvas);
    } else {
      _koru(canvas);
    }

    canvas.restore();
  }

  /// Seviye 1-2: iki yapraklı filiz.
  void _filiz(Canvas canvas) {
    oval(canvas, 100, 114, 100, 18, _golge);
    cizgi(canvas, 100, 112, 100, 74, 5.5, Renkler.ana);
    final solYaprak = Path()
      ..moveTo(100, 86)
      ..cubicTo(82, 86, 72, 74, 72, 60)
      ..cubicTo(86, 60, 100, 72, 100, 86)
      ..close();
    final sagYaprak = Path()
      ..moveTo(100, 78)
      ..cubicTo(118, 78, 128, 66, 128, 52)
      ..cubicTo(114, 52, 100, 64, 100, 78)
      ..close();
    canvas.drawPath(solYaprak, Paint()..color = Renkler.anaAcik);
    canvas.drawPath(sagYaprak, Paint()..color = Renkler.ana);
  }

  /// Seviye 3-4: gövde, iki dal ve üç yaprak kümesi.
  void _fidan(Canvas canvas) {
    oval(canvas, 100, 116, 112, 18, _golge);
    cizgi(canvas, 100, 114, 100, 62, 6.5, _kahve);
    cizgi(canvas, 100, 84, 82, 68, 4, _kahve);
    cizgi(canvas, 100, 76, 118, 60, 4, _kahve);
    daire(canvas, 100, 52, 25, Renkler.anaAcik);
    daire(canvas, 80, 64, 17, Renkler.ana);
    daire(canvas, 120, 60, 17, _yaprak);
  }

  /// Seviye 5-7: solunda küçük bir fidan olan büyük ağaç.
  void _agac(Canvas canvas) {
    oval(canvas, 100, 118, 136, 20, _golge);
    // soldaki küçük fidan
    cizgi(canvas, 46, 115, 46, 94, 3.5, Renkler.ana);
    daire(canvas, 46, 88, 11, _yaprak);
    // büyük ağaç
    cizgi(canvas, 104, 116, 104, 54, 8.5, _kahve);
    cizgi(canvas, 104, 82, 82, 64, 4.5, _kahve);
    cizgi(canvas, 104, 74, 126, 56, 4.5, _kahve);
    daire(canvas, 104, 44, 29, Renkler.ana);
    daire(canvas, 78, 58, 22, Renkler.anaAcik);
    daire(canvas, 130, 56, 22, Renkler.anaAcik);
    daire(canvas, 104, 28, 19, _yaprak);
  }

  /// Seviye 8-10: üç ağaçlı koru, çiçekler ve iki kuş.
  void _koru(Canvas canvas) {
    oval(canvas, 100, 120, 156, 22, _golge);
    // soldaki ağaç
    cizgi(canvas, 42, 118, 42, 88, 4.5, _kahve);
    daire(canvas, 42, 80, 15, Renkler.anaAcik);
    daire(canvas, 33, 86, 10, _yaprak);
    // sağdaki ağaç
    cizgi(canvas, 158, 118, 158, 90, 4.5, _kahve);
    daire(canvas, 158, 82, 14, Renkler.ana);
    // ortadaki büyük ağaç
    cizgi(canvas, 100, 118, 100, 54, 9.5, _kahve);
    cizgi(canvas, 100, 84, 76, 64, 5, _kahve);
    cizgi(canvas, 100, 76, 124, 58, 5, _kahve);
    daire(canvas, 100, 44, 31, Renkler.anaKoyu);
    daire(canvas, 72, 58, 23, Renkler.ana);
    daire(canvas, 128, 56, 23, Renkler.ana);
    daire(canvas, 100, 28, 20, Renkler.anaAcik);
    daire(canvas, 82, 40, 15, _yaprak);
    // çiçekler: sarı ve pembe küçük noktalar
    const sari = Color(0xFFFDE68A);
    const pembe = Color(0xFFFCA5A5);
    daire(canvas, 76, 52, 3.2, sari);
    daire(canvas, 116, 44, 3.2, sari);
    daire(canvas, 98, 24, 3.2, pembe);
    daire(canvas, 126, 60, 3.0, pembe);
    // iki kuş: her biri iki küçük kavisten oluşan bir "m" harfi
    final kuslar = Path()
      ..moveTo(54, 26)
      ..quadraticBezierTo(59, 21, 63, 26)
      ..quadraticBezierTo(67, 21, 72, 26)
      ..moveTo(134, 20)
      ..quadraticBezierTo(138, 16, 141, 20)
      ..quadraticBezierTo(144, 16, 148, 20);
    canvas.drawPath(kuslar, kalem(Renkler.ana, 2));
  }

  /// Seviye değişmediyse yeniden çizmeye gerek yok.
  @override
  bool shouldRepaint(covariant _AgacCizici oldDelegate) =>
      oldDelegate.seviye != seviye;
}
