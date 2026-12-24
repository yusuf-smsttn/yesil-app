import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/cizim.dart';

/// Günlük su hedefine göre dolan bardak. [oran] 0 boş, 1 dolu demek.
/// Su eklenince seviye yavaşça yükselir, yüzeyi hafifçe dalgalanır.
class SuBardagi extends StatefulWidget {
  final double oran;
  const SuBardagi({super.key, required this.oran});

  @override
  State<SuBardagi> createState() => _SuBardagiState();
}

class _SuBardagiState extends State<SuBardagi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dalga;

  @override
  void initState() {
    super.initState();
    _dalga = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _dalga.stop();
    } else if (!_dalga.isAnimating) {
      _dalga.repeat();
    }
  }

  @override
  void dispose() {
    _dalga.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cizgiRengi = okunurRenk(context, Renkler.geriDonusum);
    return SizedBox(
      width: 66,
      height: 88,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: widget.oran.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, dolu, _) => AnimatedBuilder(
          animation: _dalga,
          builder: (context, _) => CustomPaint(
            painter: _BardakCizici(dolu, _dalga.value, cizgiRengi),
          ),
        ),
      ),
    );
  }
}

/// Bardak çizimi. 60 x 80'lik alana göre yazıldı.
class _BardakCizici extends CustomPainter {
  final double oran;
  final double zaman;
  final Color renk;

  const _BardakCizici(this.oran, this.zaman, this.renk);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 60, size.height / 80);

    // Bardağın şekli: üstü geniş, altı dar.
    final bardak = Path();
    bardak.moveTo(4, 4);
    bardak.lineTo(10, 70);
    bardak.quadraticBezierTo(11, 76, 17, 76);
    bardak.lineTo(43, 76);
    bardak.quadraticBezierTo(49, 76, 50, 70);
    bardak.lineTo(56, 4);
    bardak.close();
    canvas.drawPath(bardak, dolgu(renk.withValues(alpha: 0.10)));

    // clipPath: bundan sonra çizilenlerin yalnız bardağın içi görünür.
    if (oran > 0) {
      canvas.save();
      canvas.clipPath(bardak);
      _su(canvas, 0.5, const Color(0x8067C5E3));
      _su(canvas, 0, const Color(0xCC3FA9D0));
      canvas.restore();
    }

    canvas.drawPath(bardak, kalem(renk, 2.4, yumusakKose: true));
    cizgi(canvas, 13, 14, 16, 48, 2, const Color(0x80FFFFFF));
    canvas.restore();
  }

  /// Üst kenarı dalgalı su. kayma, ikinci dalganın biraz geriden gelmesi için.
  void _su(Canvas canvas, double kayma, Color suRengi) {
    final yuzey = 76 - 66 * oran;
    final yol = Path();
    yol.moveTo(0, 80);
    for (var x = 0.0; x <= 60; x += 4) {
      final dalga = math.sin((x / 40 + zaman + kayma) * 2 * math.pi);
      yol.lineTo(x, yuzey + 1.8 * dalga);
    }
    yol.lineTo(60, 80);
    yol.close();
    canvas.drawPath(yol, dolgu(suRengi));
  }

  @override
  bool shouldRepaint(covariant _BardakCizici oldDelegate) =>
      oldDelegate.oran != oran ||
      oldDelegate.zaman != zaman ||
      oldDelegate.renk != renk;
}
