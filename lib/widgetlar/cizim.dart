import 'package:material_ui/material_ui.dart';

// CustomPainter çizimlerinde (ağaç, akciğer, logo) tekrar eden işlemler.
// Canvas'a her seferinde Offset, Rect ve Paint nesnesi yazmak yerine bu kısa
// fonksiyonlar çağrılıyor. Koordinatlar, her çizimin kendi küçük ölçeğinde
// yazılıyor; çizim sonra canvas.scale ile ekrandaki boyuta büyütülüyor.

/// Çizgi çizen boya ("kalem"). Uçları yuvarlak.
/// yumusakKose isteğe bağlı bir parametre: varsayılan değeri false.
/// true verilirse çizginin kırıldığı köşeler de yuvarlak olur.
Paint kalem(Color renk, double kalinlik, {bool yumusakKose = false}) {
  final boya = Paint();
  boya.color = renk;
  boya.style = PaintingStyle.stroke;
  boya.strokeWidth = kalinlik;
  boya.strokeCap = StrokeCap.round;
  if (yumusakKose) {
    boya.strokeJoin = StrokeJoin.round;
  }
  return boya;
}

/// İçi dolu daire. Merkezi (x, y).
void daire(Canvas canvas, double x, double y, double yaricap, Color renk) {
  canvas.drawCircle(Offset(x, y), yaricap, Paint()..color = renk);
}

/// (x1, y1) noktasından (x2, y2) noktasına yuvarlak uçlu düz çizgi.
void cizgi(
  Canvas canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double kalinlik,
  Color renk,
) {
  canvas.drawLine(Offset(x1, y1), Offset(x2, y2), kalem(renk, kalinlik));
}

/// İçi dolu elips (ağacın altındaki gölge). Merkezi (x, y).
void oval(
  Canvas canvas,
  double x,
  double y,
  double genislik,
  double yukseklik,
  Color renk,
) {
  final alan = Rect.fromCenter(
    center: Offset(x, y),
    width: genislik,
    height: yukseklik,
  );
  canvas.drawOval(alan, Paint()..color = renk);
}
