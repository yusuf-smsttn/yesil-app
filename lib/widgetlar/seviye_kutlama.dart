import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/cizim.dart';
import 'package:yesil_app/widgetlar/orman_sahnesi.dart';

/// Uygulama açıkken seviye atlanınca çıkan kutlama penceresi. Pencere
/// kapanınca Future tamamlanır.
Future<void> seviyeKutlamasiAc(BuildContext context, int puan) {
  return showDialog<void>(
    context: context,
    builder: (_) => SeviyeKutlamasi(puan: puan),
  );
}

/// Yeni seviyenin resmi, adı ve üstünden dökülen konfetiler.
class SeviyeKutlamasi extends StatefulWidget {
  final int puan;
  const SeviyeKutlamasi({super.key, required this.puan});

  @override
  State<SeviyeKutlamasi> createState() => _SeviyeKutlamasiState();
}

class _SeviyeKutlamasiState extends State<SeviyeKutlamasi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _konfeti;

  @override
  void initState() {
    super.initState();
    // forward: konfeti bir kez dökülür ve durur.
    _konfeti = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();
  }

  @override
  void dispose() {
    _konfeti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seviye = seviyeBul(widget.puan);
    final koruSayisi = tamamlananOrman(widget.puan);
    final yeniOrman = seviye.no == 1 && koruSayisi > 0;

    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  yeniOrman
                      ? '$koruSayisi. ormanın koruya dikildi'
                      : 'Seviye ${seviye.no}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: okunurRenk(context, Renkler.ana),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  seviye.ad,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                OrmanSahnesi(seviye: seviye.no, tamamlanan: koruSayisi),
                const SizedBox(height: 14),
                Text(
                  'Yeni gelen: ${seviye.yenilik}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: buyukButon,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Devam et'),
                ),
              ],
            ),
          ),
          // IgnorePointer: konfeti üstte dursa da dokunmayı engellemez.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _konfeti,
                builder: (context, _) =>
                    CustomPaint(painter: _KonfetiCizici(_konfeti.value)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yukarıdan aşağı dökülen 46 küçük kağıt. zaman 0'dan 1'e gider.
class _KonfetiCizici extends CustomPainter {
  final double zaman;
  const _KonfetiCizici(this.zaman);

  static const _renkler = [
    Color(0xFF8FB596),
    Color(0xFFF4C95D),
    Color(0xFFF08CA0),
    Color(0xFF7FB6E6),
    Color(0xFFD97706),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (zaman >= 1) return;
    for (var i = 0; i < 46; i++) {
      // Her parçanın başlama anı ve yatay yeri farklı olsun diye i kullanılır.
      final gecikme = (i % 9) * 0.05;
      final t = (zaman - gecikme) / 0.6;
      if (t <= 0 || t >= 1) continue;
      final x = (i * 37 % 100) / 100 * size.width + 14 * math.sin(t * 9 + i);
      final y = -10 + (size.height + 20) * t;
      final renk = _renkler[i % _renkler.length].withValues(alpha: 1 - t * t);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 + i);
      canvas.drawRect(const Rect.fromLTWH(-4, -2.5, 8, 5), dolgu(renk));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _KonfetiCizici oldDelegate) =>
      oldDelegate.zaman != zaman;
}
