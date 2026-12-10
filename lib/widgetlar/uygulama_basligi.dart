import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/cizim.dart';

/// Yeşil Yaşam'ın vektör marka logosu: orman yeşili geçişli zemin,
/// arkada saydam kalp silueti ve ortada iki yapraklı filiz.
class MarkaLogosu extends StatelessWidget {
  final double boyut;

  const MarkaLogosu({super.key, this.boyut = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: boyut,
      height: boyut,
      child: CustomPaint(painter: _MarkaLogosuCizici()),
    );
  }
}

/// Logoyu çizen sınıf. 80 x 80'lik alana göre yazıldı.
/// Sırayla: yeşil geçişli kare zemin, arkada soluk bir kalp, önde beyaz filiz.
class _MarkaLogosuCizici extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final olcek = size.width / 80;
    canvas.save();
    canvas.scale(olcek, olcek);

    // Köşeleri yuvarlatılmış kare zemin, yeşilden koyu yeşile geçişli
    const alan = Rect.fromLTWH(2, 2, 76, 76);
    const gecis = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF356849), Color(0xFF1E422C)],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(alan, const Radius.circular(22)),
      Paint()..shader = gecis.createShader(alan),
    );

    // Arkadaki yarı saydam kalp
    final kalp = Path()
      ..moveTo(40, 61)
      ..cubicTo(40, 61, 20, 47.5, 20, 33)
      ..cubicTo(20, 26.2, 25.2, 21.5, 31.4, 21.5)
      ..cubicTo(35.4, 21.5, 38.5, 23.6, 40, 26.2)
      ..cubicTo(41.5, 23.6, 44.6, 21.5, 48.6, 21.5)
      ..cubicTo(54.8, 21.5, 60, 26.2, 60, 33)
      ..cubicTo(60, 47.5, 40, 61, 40, 61)
      ..close();
    final soluk = Paint()..color = Colors.white.withValues(alpha: 0.13);
    canvas.drawPath(kalp, soluk);

    // Beyaz filiz: gövde ve iki yaprak (yaprakların yalnız kenarı çizilir)
    final beyazKalem = kalem(Colors.white, 4.2, yumusakKose: true);
    canvas.drawLine(const Offset(40, 55), const Offset(40, 35.5), beyazKalem);
    final solYaprak = Path()
      ..moveTo(40, 36)
      ..cubicTo(31.5, 36, 25.5, 30.5, 25.5, 22.5)
      ..cubicTo(33.5, 22.5, 40, 28, 40, 36)
      ..close();
    final sagYaprak = Path()
      ..moveTo(40, 36)
      ..cubicTo(48.5, 36, 54.5, 30.5, 54.5, 22.5)
      ..cubicTo(46.5, 22.5, 40, 28, 40, 36)
      ..close();
    canvas.drawPath(solYaprak, beyazKalem);
    canvas.drawPath(sagYaprak, beyazKalem);

    canvas.restore();
  }

  /// Logo hiç değişmediği için bir kez çizmek yeterli.
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Giriş ve kayıt ekranlarının üstündeki logo, ad ve slogan.
class UygulamaBasligi extends StatelessWidget {
  const UygulamaBasligi({super.key});

  @override
  Widget build(BuildContext context) {
    final yazilar = Theme.of(context).textTheme;

    return Column(
      children: [
        const MarkaLogosu(boyut: 84),
        const SizedBox(height: 16),
        Text(
          'Yeşil Yaşam',
          style: yazilar.headlineMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Kendine, doğaya ve topluma katkını takip et',
          textAlign: TextAlign.center,
          style: yazilar.bodyMedium?.copyWith(color: solukRenk(context)),
        ),
      ],
    );
  }
}
