import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/widgetlar/cizim.dart';

// Yaşam Ormanı'nın çizimi. 20 seviyenin her birinde sahneye yeni bir şey
// eklenir: çimen, mantar, çiçek, kelebek, kuşlar, gölet, sincap... Ana ağaç da
// seviye arttıkça büyür. Mevsim ve günün saati telefonun saatinden bulunur.

/// Dört mevsim. ad, ekranda gösterilen yazı.
enum Mevsim {
  ilkbahar('İlkbahar'),
  yaz('Yaz'),
  sonbahar('Sonbahar'),
  kis('Kış');

  final String ad;
  const Mevsim(this.ad);
}

/// Günün dört bölümü.
enum GunVakti {
  sabah('sabah'),
  gunduz('gündüz'),
  aksam('akşam'),
  gece('gece');

  final String ad;
  const GunVakti(this.ad);
}

Mevsim mevsimBul(DateTime tarih) {
  final ay = tarih.month;
  if (ay >= 3 && ay <= 5) return Mevsim.ilkbahar;
  if (ay >= 6 && ay <= 8) return Mevsim.yaz;
  if (ay >= 9 && ay <= 11) return Mevsim.sonbahar;
  return Mevsim.kis;
}

GunVakti vakitBul(DateTime tarih) {
  final saat = tarih.hour;
  if (saat >= 6 && saat < 10) return GunVakti.sabah;
  if (saat >= 10 && saat < 17) return GunVakti.gunduz;
  if (saat >= 17 && saat < 20) return GunVakti.aksam;
  return GunVakti.gece;
}

/// Ağacın tacındaki bir yaprak kümesi. x, y ve r, tacın yarıçapına oranla
/// yazılır. seviye: kümenin ilk göründüğü seviye.
class _Kume {
  final double x;
  final double y;
  final double r;
  final int seviye;
  const _Kume(this.x, this.y, this.r, this.seviye);
}

/// Sahnede sabit duran küçük bir nokta (çiçek, yıldız, uzak ağaç).
class _Nokta {
  final double x;
  final double y;
  final double boy;
  const _Nokta(this.x, this.y, this.boy);
}

/// Bütün sahneyi çizen sınıf. CustomPainter'dan kalıtım alır ve paint
/// metodunu ezer. Koordinatlar 360 x 220'lik bir alana göre yazıldı.
///
/// [zaman] 0 ile 1 arasında sürekli dönen bir sayıdır. Hareket eden her şeyin
/// yeri bu sayıdan hesaplanır (yaprak düşmesi, kelebek, su halkası).
class OrmanCizici extends CustomPainter {
  final int seviye;
  final int tamamlanan;
  final Mevsim mevsim;
  final GunVakti vakit;
  final double zaman;

  const OrmanCizici({
    required this.seviye,
    required this.tamamlanan,
    required this.mevsim,
    required this.vakit,
    required this.zaman,
  });

  static const _govde = Color(0xFF6B4A35);
  static const _govdeKoyu = Color(0xFF4A3223);
  static const _beyaz = Color(0xFFFDFDFB);

  /// Ana ağacın yaprak kümeleri. Seviye arttıkça listedekiler sırayla açılır,
  /// bu yüzden ağacın şekli de her birkaç seviyede değişir.
  static const _kumeler = [
    _Kume(-1.15, 0.42, 0.50, 11),
    _Kume(1.15, 0.38, 0.50, 13),
    _Kume(-0.98, -0.32, 0.46, 17),
    _Kume(1.00, -0.36, 0.46, 19),
    _Kume(-0.72, 0.16, 0.70, 4),
    _Kume(0.74, 0.12, 0.70, 5),
    _Kume(0.00, 0.34, 0.72, 15),
    _Kume(0.00, -0.18, 0.95, 4),
    _Kume(-0.48, -0.60, 0.62, 8),
    _Kume(0.52, -0.64, 0.62, 9),
    _Kume(0.00, -0.95, 0.66, 6),
  ];

  static const _yildizlar = [
    _Nokta(28, 22, 1.2),
    _Nokta(66, 48, 0.9),
    _Nokta(104, 16, 1.3),
    _Nokta(148, 36, 0.8),
    _Nokta(196, 14, 1.1),
    _Nokta(232, 44, 0.9),
    _Nokta(262, 20, 1.2),
    _Nokta(338, 62, 1.0),
    _Nokta(18, 74, 0.8),
    _Nokta(210, 66, 0.8),
  ];

  static const _cicekler = [
    _Nokta(28, 200, 3.4),
    _Nokta(60, 208, 3.0),
    _Nokta(96, 201, 3.2),
    _Nokta(186, 208, 3.4),
    _Nokta(214, 199, 2.8),
    _Nokta(338, 206, 3.2),
    _Nokta(12, 188, 2.6),
    _Nokta(168, 197, 2.6),
  ];

  /// Koru: arkadaki tepede duran küçük ağaçlar. Yer sırasına göre açılır.
  static const _uzakAgaclar = [
    _Nokta(300, 137, 15),
    _Nokta(26, 134, 14),
    _Nokta(326, 135, 18),
    _Nokta(50, 131, 17),
    _Nokta(276, 138, 13),
    _Nokta(8, 136, 18),
    _Nokta(350, 132, 15),
    _Nokta(82, 131, 13),
    _Nokta(250, 138, 16),
    _Nokta(108, 133, 16),
    _Nokta(224, 138, 13),
    _Nokta(192, 138, 15),
  ];

  /// zaman ile birlikte -1 ile 1 arasında gidip gelen değer. kat tam sayı
  /// olmalı, yoksa döngü başa dönerken hareket sıçrar.
  double _salinim(int kat, double kayma) =>
      math.sin((zaman * kat + kayma) * 2 * math.pi);

  /// Seviyeye göre ana ağacın büyüklüğü: 4. seviyede 0, 20. seviyede 1.
  double get _buyume => seviye <= 4 ? 0.0 : (seviye - 4) / 16;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 220);

    // Önce arkadakiler, sonra öndekiler: sonradan çizilen üstte kalır.
    _gokyuzu(canvas);
    if (seviye >= 20 && vakit != GunVakti.gece) _gokkusagi(canvas);
    _tepeler(canvas);
    _koru(canvas);
    _zemin(canvas);
    if (seviye >= 16) _patika(canvas);
    if (seviye >= 12) _golet(canvas);
    if (seviye >= 11) _cam(canvas, 56, 176, 74);
    if (seviye >= 17) _cam(canvas, 24, 184, 56);
    if (seviye >= 17) _yanAgac(canvas, 232, 172);
    if (seviye >= 19) _geyik(canvas);

    if (seviye == 1) {
      _tohum(canvas);
    } else if (seviye == 2) {
      _filiz(canvas);
    } else if (seviye == 3) {
      _fide(canvas);
    } else {
      _anaAgac(canvas);
    }

    if (seviye >= 8) _taslar(canvas);
    if (seviye >= 3) _cimenler(canvas);
    if (seviye >= 5) _mantarlar(canvas);
    if (seviye >= 6) _cicekleriCiz(canvas);
    if (seviye >= 13) _ordek(canvas);
    if (seviye >= 16) _bank(canvas);
    if (seviye >= 9 && vakit != GunVakti.gece) _kuslar(canvas);

    // Gece sahnenin üstüne yarı saydam lacivert bir örtü serilir.
    if (vakit == GunVakti.gece) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 360, 220),
        dolgu(const Color(0x590B1B3A)),
      );
      _ayVeYildizlar(canvas);
      if (seviye >= 20) _kayanYildiz(canvas);
    }
    if (seviye >= 7) {
      if (vakit == GunVakti.gece) {
        _atesBocekleri(canvas);
      } else {
        _kelebekler(canvas);
      }
    }
    if (seviye >= 18 && vakit != GunVakti.gece) _arilar(canvas);
    _mevsimYagisi(canvas);

    canvas.restore();
  }

  // --------------------------------------------------------------- renkler

  /// Yaprakların üç tonu: koyu, orta, açık.
  List<Color> get _yapraklar {
    if (mevsim == Mevsim.ilkbahar) {
      return const [Color(0xFF4E8F5B), Color(0xFF6BAE6F), Color(0xFF9CCB86)];
    }
    if (mevsim == Mevsim.sonbahar) {
      return const [Color(0xFFB4532A), Color(0xFFD9822B), Color(0xFFEBB04A)];
    }
    if (mevsim == Mevsim.kis) {
      return const [Color(0xFF3F6B57), Color(0xFF557F6B), Color(0xFF7FA08F)];
    }
    return const [Color(0xFF2D5A3F), Color(0xFF3E7554), Color(0xFF6BA07A)];
  }

  /// Çayırın iki tonu: arka tepe ve ön zemin.
  List<Color> get _cayir {
    if (mevsim == Mevsim.sonbahar) {
      return const [Color(0xFFB9B27A), Color(0xFF9DA05F)];
    }
    if (mevsim == Mevsim.kis) {
      return const [Color(0xFFD5E2E6), Color(0xFFEDF3F4)];
    }
    if (mevsim == Mevsim.ilkbahar) {
      return const [Color(0xFFA9CF93), Color(0xFF8DC07A)];
    }
    return const [Color(0xFF9CC38B), Color(0xFF7FB071)];
  }

  // ------------------------------------------------------------- arka plan

  void _gokyuzu(Canvas canvas) {
    Color ust = const Color(0xFF9CCDEB);
    Color alt = const Color(0xFFE6F3F4);
    if (vakit == GunVakti.sabah) {
      ust = const Color(0xFFA7CFE8);
      alt = const Color(0xFFFFE9CF);
    } else if (vakit == GunVakti.aksam) {
      ust = const Color(0xFF6E7FB5);
      alt = const Color(0xFFFFC08A);
    } else if (vakit == GunVakti.gece) {
      ust = const Color(0xFF1A2A52);
      alt = const Color(0xFF5B74A0);
    }
    dikeyGecis(canvas, 0, 0, 360, 160, ust, alt);

    if (vakit == GunVakti.gece) return;

    // Güneş: sabah alçakta, gündüz yukarıda, akşam ufka yakın.
    double gx = 300;
    double gy = 40;
    Color gunes = const Color(0xFFFFE08A);
    if (vakit == GunVakti.sabah) {
      gx = 62;
      gy = 78;
    } else if (vakit == GunVakti.aksam) {
      gx = 306;
      gy = 92;
      gunes = const Color(0xFFFFB067);
    }
    daire(canvas, gx, gy, 26 + _salinim(1, 0), gunes.withValues(alpha: 0.28));
    daire(canvas, gx, gy, 16, gunes);

    _bulut(canvas, 92 + 10 * _salinim(1, 0), 34, 1.0);
    _bulut(canvas, 226 + 8 * _salinim(1, 0.4), 54, 0.72);
  }

  void _bulut(Canvas canvas, double x, double y, double olcek) {
    final renk = _beyaz.withValues(alpha: 0.78);
    oval(canvas, x, y + 5 * olcek, 58 * olcek, 13 * olcek, renk);
    daire(canvas, x - 12 * olcek, y, 9 * olcek, renk);
    daire(canvas, x + 3 * olcek, y - 4 * olcek, 12 * olcek, renk);
    daire(canvas, x + 16 * olcek, y + 1 * olcek, 8 * olcek, renk);
  }

  void _ayVeYildizlar(Canvas canvas) {
    daire(canvas, 302, 38, 22, const Color(0x33FFF6D6));
    daire(canvas, 302, 38, 14, const Color(0xFFFFF3CF));
    daire(canvas, 307, 34, 11, const Color(0xFF223360));
    for (var i = 0; i < _yildizlar.length; i++) {
      final n = _yildizlar[i];
      final parlaklik = 0.65 + 0.35 * _salinim(2, i * 0.17);
      daire(canvas, n.x, n.y, n.boy, _beyaz.withValues(alpha: parlaklik));
    }
  }

  /// Seviye 20, gece: gökkuşağının yerine ara sıra yıldız kayar.
  void _kayanYildiz(Canvas canvas) {
    final t = (zaman * 4) % 1;
    if (t > 0.25) return; // döngünün dörtte üçünde görünmez
    final x = 30 + 300 * t;
    final y = 14 + 110 * t;
    final renk = _beyaz.withValues(alpha: 1 - t * 4);
    cizgi(canvas, x - 26, y - 9.5, x, y, 1.4, renk);
    daire(canvas, x, y, 1.8, renk);
  }

  void _gokkusagi(Canvas canvas) {
    const renkler = [
      Color(0xFFE76F6F),
      Color(0xFFF2A65A),
      Color(0xFFF6DD7A),
      Color(0xFF8CCB8A),
      Color(0xFF7FB6E6),
      Color(0xFFA58BD6),
    ];
    for (var i = 0; i < renkler.length; i++) {
      final renk = renkler[i].withValues(alpha: 0.55);
      yarimHalka(canvas, 180, 150, 132 - i * 5.0, 5, renk);
    }
  }

  void _tepeler(Canvas canvas) {
    final uzak = Path();
    uzak.moveTo(0, 124);
    uzak.quadraticBezierTo(60, 92, 130, 118);
    uzak.quadraticBezierTo(210, 86, 280, 114);
    uzak.quadraticBezierTo(326, 98, 360, 112);
    uzak.lineTo(360, 170);
    uzak.lineTo(0, 170);
    uzak.close();
    final uzakRenk = mevsim == Mevsim.kis
        ? const Color(0xFFB9CCD6)
        : const Color(0xFFA5C4B4);
    canvas.drawPath(uzak, dolgu(uzakRenk));

    final yakin = Path();
    yakin.moveTo(0, 138);
    yakin.quadraticBezierTo(90, 118, 180, 140);
    yakin.quadraticBezierTo(270, 146, 360, 130);
    yakin.lineTo(360, 180);
    yakin.lineTo(0, 180);
    yakin.close();
    canvas.drawPath(yakin, dolgu(_cayir[0]));
  }

  /// Arkadaki koru. 14. seviyeden sonra her seviyede bir ağaç daha görünür.
  /// Bir orman tamamlandıysa korunun tamamı dolu gelir ve ağaçlar büyür.
  void _koru(Canvas canvas) {
    var sayi = seviye >= 14 ? seviye - 13 : 0;
    if (tamamlanan > 0) sayi = _uzakAgaclar.length;
    final buyutme = 1 + 0.12 * math.min(tamamlanan, 5);
    final renkler = _yapraklar;
    for (var i = 0; i < sayi; i++) {
      final n = _uzakAgaclar[i];
      final boy = n.boy * buyutme;
      cizgi(canvas, n.x, n.y + 6, n.x, n.y - boy * 0.4, 2, _govde);
      final renk = renkler[i % 2];
      if (i % 3 == 0) {
        // Çam: iki üst üste üçgen
        _ucgen(canvas, n.x, n.y - boy * 0.1, boy * 0.42, boy * 0.8, renk);
        _ucgen(canvas, n.x, n.y - boy * 0.5, boy * 0.32, boy * 0.7, renk);
      } else {
        daire(canvas, n.x, n.y - boy * 0.6, boy * 0.45, renk);
      }
      if (mevsim == Mevsim.kis) {
        oval(canvas, n.x, n.y - boy * 0.92, boy * 0.5, boy * 0.24, _beyaz);
      }
    }
  }

  void _zemin(Canvas canvas) {
    final on = Path();
    on.moveTo(0, 168);
    on.quadraticBezierTo(100, 146, 200, 160);
    on.quadraticBezierTo(290, 170, 360, 156);
    on.lineTo(360, 220);
    on.lineTo(0, 220);
    on.close();
    canvas.drawPath(on, dolgu(_cayir[1]));
  }

  /// Tabanı (x, y) olan, yukarı bakan üçgen.
  void _ucgen(
    Canvas canvas,
    double x,
    double y,
    double yariGenislik,
    double yukseklik,
    Color renk,
  ) {
    final yol = Path();
    yol.moveTo(x - yariGenislik, y);
    yol.lineTo(x + yariGenislik, y);
    yol.lineTo(x, y - yukseklik);
    yol.close();
    canvas.drawPath(yol, dolgu(renk));
  }

  // --------------------------------------------------- ana ağacın evreleri

  /// Seviye 1: toprak ve içindeki tohum.
  void _tohum(Canvas canvas) {
    oval(canvas, 160, 190, 62, 18, const Color(0xFF8A6246));
    oval(canvas, 160, 186, 46, 13, const Color(0xFFA0765A));
    oval(canvas, 160, 181, 11, 14, const Color(0xFFD9A86C));
    // Tohumdan çıkmak üzere olan minik uç, hafifçe kıpırdar.
    final uc = 1.2 * _salinim(4, 0);
    cizgi(canvas, 160, 176, 160 + uc, 169, 2.4, const Color(0xFF7DB46C));
  }

  /// Seviye 2: iki yapraklı filiz.
  void _filiz(Canvas canvas) {
    oval(canvas, 160, 190, 62, 18, const Color(0xFF8A6246));
    oval(canvas, 160, 187, 46, 11, const Color(0xFFA0765A));
    final s = 1.6 * _salinim(4, 0);
    cizgi(canvas, 160, 186, 160 + s, 160, 3.2, const Color(0xFF5E9E5C));
    _yaprak(canvas, 160 + s, 162, -2.5, 19, _yapraklar[1]);
    _yaprak(canvas, 160 + s, 162, -0.6, 19, _yapraklar[2]);
  }

  /// Seviye 3: dört yapraklı fide.
  void _fide(Canvas canvas) {
    oval(canvas, 160, 190, 58, 14, const Color(0xFF8A6246));
    final s = 2 * _salinim(4, 0);
    cizgi(canvas, 160, 188, 160 + s, 142, 3.8, const Color(0xFF5E8F55));
    _yaprak(canvas, 160 + s * 0.4, 168, -2.7, 21, _yapraklar[1]);
    _yaprak(canvas, 160 + s * 0.5, 164, -0.45, 21, _yapraklar[2]);
    _yaprak(canvas, 160 + s, 146, -2.2, 23, _yapraklar[2]);
    _yaprak(canvas, 160 + s, 146, -0.95, 23, _yapraklar[1]);
  }

  /// (x, y) noktasından [aci] yönünde uzanan tek yaprak. Açı radyan:
  /// 0 sağ, -pi/2 yukarı.
  void _yaprak(
    Canvas canvas,
    double x,
    double y,
    double aci,
    double boy,
    Color renk,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(aci);
    final yol = Path();
    yol.moveTo(0, 0);
    yol.quadraticBezierTo(boy * 0.5, -boy * 0.42, boy, 0);
    yol.quadraticBezierTo(boy * 0.5, boy * 0.42, 0, 0);
    yol.close();
    canvas.drawPath(yol, dolgu(renk));
    cizgi(canvas, 2, 0, boy * 0.8, 0, 0.8, const Color(0x55FFFFFF));
    canvas.restore();
  }

  /// Seviye 4 ve üstü: gövde, dallar ve seviyeye göre açılan yaprak kümeleri.
  void _anaAgac(Canvas canvas) {
    final b = _buyume;
    const x = 150.0;
    const y = 190.0;
    final r = 17 + 25 * b; // tacın yarıçapı
    final govdeBoyu = 34 + 40 * b;
    final kalinlik = 3 + 6.5 * b; // gövdenin yarı genişliği
    final tepe = y - govdeBoyu;
    final s = (0.8 + 1.6 * b) * _salinim(4, 0); // rüzgarda sallanma

    oval(canvas, x, y + 1, r * 2.6, 12, const Color(0x33203A2A));

    // Gövde: aşağıda geniş, yukarıda dar.
    final govde = Path();
    govde.moveTo(x - kalinlik * 1.5, y);
    govde.quadraticBezierTo(x - kalinlik, y - 10, x - kalinlik * 0.6, tepe);
    govde.lineTo(x + kalinlik * 0.6, tepe);
    govde.quadraticBezierTo(x + kalinlik, y - 10, x + kalinlik * 1.5, y);
    govde.close();
    canvas.drawPath(govde, dolgu(_govde));
    cizgi(canvas, x + kalinlik * 0.4, y - 4, x + kalinlik * 0.25, tepe + 6,
        kalinlik * 0.35, _govdeKoyu);

    // Yan dallar tacın içine doğru uzanır.
    final dal = 1.6 + 2.4 * b;
    cizgi(canvas, x, tepe + 10, x - r * 0.7, tepe - r * 0.35, dal, _govde);
    cizgi(canvas, x, tepe + 5, x + r * 0.72, tepe - r * 0.4, dal, _govde);

    // Yaprak kümeleri. Tacın merkezi gövdenin tepesinin biraz üstünde.
    final merkezY = tepe - r * 0.45;
    final renkler = _yapraklar;
    for (var i = 0; i < _kumeler.length; i++) {
      final k = _kumeler[i];
      if (seviye < k.seviye) continue;
      final kx = x + k.x * r + s * (1 - k.y);
      final ky = merkezY + k.y * r;
      final kr = k.r * r;
      final koyu = i < 7 ? 0 : 1; // arkadaki kümeler daha koyu
      daire(canvas, kx, ky, kr, renkler[koyu]);
      daire(canvas, kx - kr * 0.25, ky - kr * 0.28, kr * 0.6,
          renkler[koyu + 1].withValues(alpha: 0.55));
      if (mevsim == Mevsim.kis) {
        oval(canvas, kx - kr * 0.1, ky - kr * 0.78, kr * 1.25, kr * 0.42,
            _beyaz);
      }
    }

    if (mevsim == Mevsim.ilkbahar) _tomurcuklar(canvas, x + s, merkezY, r);
    if (seviye >= 14) _meyveler(canvas, x + s, merkezY, r);
    if (seviye >= 10) _yuva(canvas, x + r * 0.66, tepe - r * 0.3);
    if (seviye >= 15) _sincap(canvas, x - kalinlik * 1.3, y - govdeBoyu * 0.42);
    if (seviye >= 18) _kovan(canvas, x + r * 1.05, tepe + r * 0.28);
  }

  /// İlkbaharda tacın üstündeki pembe çiçekler.
  void _tomurcuklar(Canvas canvas, double x, double y, double r) {
    for (var i = 0; i < 9; i++) {
      final aci = i * 2.4;
      final uzaklik = r * (0.35 + 0.08 * i);
      daire(canvas, x + math.cos(aci) * uzaklik,
          y - r * 0.3 + math.sin(aci) * uzaklik * 0.8, 2.6,
          const Color(0xFFF7B9C9));
    }
  }

  /// Seviye 14: kırmızı elmalar.
  void _meyveler(Canvas canvas, double x, double y, double r) {
    const yerler = [
      _Nokta(-0.62, 0.30, 3.6),
      _Nokta(0.58, 0.34, 3.6),
      _Nokta(-0.12, 0.02, 3.4),
      _Nokta(0.36, -0.52, 3.2),
      _Nokta(-0.46, -0.58, 3.2),
      _Nokta(0.94, 0.08, 3.2),
    ];
    for (final n in yerler) {
      final mx = x + n.x * r;
      final my = y + n.y * r;
      daire(canvas, mx, my, n.boy, const Color(0xFFD64545));
      daire(canvas, mx - 1, my - 1.2, 1, const Color(0xCCFFFFFF));
    }
  }

  /// Seviye 10: dalın üstünde kuş yuvası, içinde iki yavru.
  void _yuva(Canvas canvas, double x, double y) {
    final ses = 1.2 * _salinim(12, 0).abs();
    daire(canvas, x - 3, y - 4 - ses, 2.8, const Color(0xFFF2C14E));
    daire(canvas, x + 3, y - 4 - (1.2 - ses), 2.8, const Color(0xFFF2C14E));
    daire(canvas, x - 3.6, y - 4.6 - ses, 0.6, _govdeKoyu);
    daire(canvas, x + 2.4, y - 4.6 - (1.2 - ses), 0.6, _govdeKoyu);
    oval(canvas, x, y, 17, 8, const Color(0xFF8B6B4A));
    cizgi(canvas, x - 7, y - 1, x + 7, y - 1, 1.2, const Color(0xFFB08F68));
  }

  /// Seviye 15: gövdede duran sincap. Kuyruğu sallanır.
  void _sincap(Canvas canvas, double x, double y) {
    const kurk = Color(0xFFB5652B);
    final k = 2.2 * _salinim(6, 0);
    final kuyruk = Path();
    kuyruk.moveTo(x - 3, y + 8);
    kuyruk.cubicTo(x - 16, y + 8, x - 17 + k, y - 8, x - 9 + k, y - 9);
    kuyruk.cubicTo(x - 11, y - 3, x - 7, y + 3, x - 2, y + 4);
    kuyruk.close();
    canvas.drawPath(kuyruk, dolgu(const Color(0xFFCB7F42)));
    oval(canvas, x, y + 3, 8, 13, kurk);
    daire(canvas, x + 1, y - 6, 4.2, kurk);
    daire(canvas, x - 1, y - 10, 1.5, kurk);
    daire(canvas, x + 3, y - 10, 1.5, kurk);
    daire(canvas, x + 2.4, y - 6.6, 0.8, _govdeKoyu);
    oval(canvas, x + 1.6, y + 4, 4, 8, const Color(0xFFF3D9B8));
  }

  /// Seviye 18: daldan sarkan arı kovanı.
  void _kovan(Canvas canvas, double x, double y) {
    const bal = Color(0xFFE3A72F);
    cizgi(canvas, x, y - 14, x, y - 6, 1.4, _govdeKoyu);
    oval(canvas, x, y - 4, 10, 6, bal);
    oval(canvas, x, y, 14, 7, bal);
    oval(canvas, x, y + 4, 11, 6, const Color(0xFFD0922A));
    daire(canvas, x, y + 1, 1.8, _govdeKoyu);
  }

  // ------------------------------------------------------ zemindeki şeyler

  /// Seviye 3'ten sonra çimenler. Seviye arttıkça sıklaşır.
  void _cimenler(Canvas canvas) {
    final sayi = math.min(6 + seviye * 2, 34);
    final renk = mevsim == Mevsim.kis
        ? const Color(0xFFB4C9C4)
        : mevsim == Mevsim.sonbahar
            ? const Color(0xFF868A45)
            : const Color(0xFF5E9A56);
    for (var i = 0; i < sayi; i++) {
      // 53 ve 17 ile çarpıp kalanı almak, çimenleri dağınık gösterir.
      final x = (i * 53 % 352) + 4.0;
      final y = 192.0 + (i * 17 % 22);
      // Göletin üstüne çimen çizilmesin.
      if (seviye >= 12 && x > 230 && x < 344 && y < 212) continue;
      final s = 1.2 * _salinim(4, i * 0.13);
      cizgi(canvas, x, y, x - 2.4 + s, y - 6, 1.3, renk);
      cizgi(canvas, x, y, x + s, y - 8, 1.3, renk);
      cizgi(canvas, x, y, x + 2.6 + s, y - 5.5, 1.3, renk);
    }
  }

  /// Seviye 5: mantarlar.
  void _mantarlar(Canvas canvas) {
    _mantar(canvas, 112, 196, 1.0);
    _mantar(canvas, 122, 199, 0.7);
    if (seviye >= 9) _mantar(canvas, 190, 193, 0.8);
  }

  void _mantar(Canvas canvas, double x, double y, double olcek) {
    oval(canvas, x, y - 3 * olcek, 5 * olcek, 9 * olcek,
        const Color(0xFFF3E7D3));
    final sapka = Path();
    sapka.moveTo(x - 7 * olcek, y - 6 * olcek);
    sapka.quadraticBezierTo(x, y - 18 * olcek, x + 7 * olcek, y - 6 * olcek);
    sapka.close();
    canvas.drawPath(sapka, dolgu(const Color(0xFFD1453B)));
    daire(canvas, x - 2 * olcek, y - 9 * olcek, 1.2 * olcek, _beyaz);
    daire(canvas, x + 2.4 * olcek, y - 8 * olcek, 1 * olcek, _beyaz);
  }

  /// Seviye 6: kır çiçekleri. Kışın hepsi beyaz (kardelen).
  void _cicekleriCiz(Canvas canvas) {
    const renkler = [
      Color(0xFFFDFDFB),
      Color(0xFFF08CA0),
      Color(0xFFF4C95D),
      Color(0xFFB69AE0),
    ];
    final sayi = math.min(seviye - 3, _cicekler.length);
    for (var i = 0; i < sayi; i++) {
      final n = _cicekler[i];
      final s = 1.1 * _salinim(4, i * 0.21);
      final renk = mevsim == Mevsim.kis ? _beyaz : renkler[i % 4];
      cizgi(canvas, n.x, n.y + 7, n.x + s, n.y, 1.3, const Color(0xFF4F8A4E));
      for (var j = 0; j < 5; j++) {
        final aci = j * 2 * math.pi / 5;
        daire(canvas, n.x + s + math.cos(aci) * n.boy * 0.75,
            n.y + math.sin(aci) * n.boy * 0.75, n.boy * 0.55, renk);
      }
      daire(canvas, n.x + s, n.y, n.boy * 0.42, const Color(0xFFE9A93A));
    }
  }

  /// Seviye 8: taşlar ve küçük bir çalı.
  void _taslar(Canvas canvas) {
    oval(canvas, 206, 190, 18, 11, const Color(0xFF9AA5A3));
    oval(canvas, 204, 188, 11, 5, const Color(0xFFB9C2C0));
    oval(canvas, 218, 193, 11, 7, const Color(0xFF87918F));
    final renkler = _yapraklar;
    daire(canvas, 86, 187, 8, renkler[0]);
    daire(canvas, 96, 185, 10, renkler[1]);
    daire(canvas, 105, 188, 7, renkler[0]);
    if (mevsim == Mevsim.kis) oval(canvas, 96, 177, 16, 5, _beyaz);
  }

  /// Gövdesi (x, y) noktasında duran çam ağacı.
  void _cam(Canvas canvas, double x, double y, double boy) {
    final renkler = _yapraklar;
    // Çam sonbaharda sararmaz, o yüzden yeşil kalır.
    final koyu = mevsim == Mevsim.sonbahar
        ? const Color(0xFF3B6A4C)
        : renkler[0];
    final acik = mevsim == Mevsim.sonbahar
        ? const Color(0xFF4F8361)
        : renkler[1];
    oval(canvas, x, y + 1, boy * 0.6, 7, const Color(0x33203A2A));
    cizgi(canvas, x, y, x, y - boy * 0.25, boy * 0.09, _govde);
    final s = 0.8 * _salinim(4, 0.3);
    _ucgen(canvas, x, y - boy * 0.14, boy * 0.32, boy * 0.42, koyu);
    _ucgen(canvas, x + s * 0.5, y - boy * 0.38, boy * 0.26, boy * 0.38, acik);
    _ucgen(canvas, x + s, y - boy * 0.60, boy * 0.19, boy * 0.38, koyu);
    if (mevsim == Mevsim.kis) {
      _ucgen(canvas, x + s, y - boy * 0.82, boy * 0.085, boy * 0.17, _beyaz);
      oval(canvas, x - boy * 0.13, y - boy * 0.40, boy * 0.16, 3, _beyaz);
      oval(canvas, x + boy * 0.15, y - boy * 0.17, boy * 0.18, 3, _beyaz);
    }
  }

  /// Seviye 17: sağda beyaz gövdeli huş ağacı.
  void _yanAgac(Canvas canvas, double x, double y) {
    final s = 1.2 * _salinim(4, 0.6);
    final renkler = _yapraklar;
    oval(canvas, x, y + 1, 34, 7, const Color(0x33203A2A));
    cizgi(canvas, x, y, x, y - 44, 5, const Color(0xFFE9E4DA));
    cizgi(canvas, x - 1.5, y - 12, x + 1, y - 12, 1.2, _govdeKoyu);
    cizgi(canvas, x - 1, y - 24, x + 1.5, y - 24, 1.2, _govdeKoyu);
    oval(canvas, x + s, y - 54, 34, 42, renkler[1]);
    oval(canvas, x - 4 + s, y - 60, 20, 26, renkler[2].withValues(alpha: 0.6));
    if (mevsim == Mevsim.kis) oval(canvas, x + s, y - 73, 20, 6, _beyaz);
  }

  /// Seviye 12: gölet. Yüzeyinde genişleyen iki su halkası var.
  void _golet(Canvas canvas) {
    final kisin = mevsim == Mevsim.kis;
    oval(canvas, 288, 194, 104, 28,
        kisin ? const Color(0xFFC9DCE4) : const Color(0xFF6E9E63));
    oval(canvas, 288, 194, 96, 23,
        kisin ? const Color(0xFFA9D0E2) : const Color(0xFF6FB7D6));
    oval(canvas, 276, 190, 46, 7, const Color(0x55FFFFFF));
    for (var i = 0; i < 2; i++) {
      final t = (zaman * 3 + i * 0.5) % 1;
      final alan = Rect.fromCenter(
        center: const Offset(306, 197),
        width: 8 + 34 * t,
        height: 2 + 9 * t,
      );
      final renk = _beyaz.withValues(alpha: 0.55 * (1 - t));
      canvas.drawOval(alan, kalem(renk, 1));
    }
    // Kenardaki sazlar
    const saz = Color(0xFF5C8A4C);
    for (var i = 0; i < 4; i++) {
      final x = 244.0 + i * 4;
      final uc = i.isEven ? 180.0 : 175.0; // sazın üst ucu
      final s = 1.5 * _salinim(4, i * 0.2);
      cizgi(canvas, x, 200, x + s, uc, 1.5, saz);
      cizgi(canvas, x + s, uc + 1, x + s, uc - 5, 3, const Color(0xFF7A5234));
    }
  }

  /// Seviye 13: gölette yüzen ördek.
  void _ordek(Canvas canvas) {
    final x = 290 + 20 * _salinim(1, 0);
    final y = 189 + 0.8 * _salinim(5, 0);
    // Yön: sağa giderken sağa, sola giderken sola bakar.
    final yon = math.cos(zaman * 2 * math.pi) >= 0 ? 1.0 : -1.0;
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(yon, 1);
    oval(canvas, 0, 5, 24, 4, const Color(0x44FFFFFF));
    oval(canvas, 0, 0, 20, 10, const Color(0xFFF7F3E8));
    _ucgen(canvas, -10, 1, 3, 7, const Color(0xFFF7F3E8));
    oval(canvas, -2, 0, 10, 6, const Color(0xFFDCD3BD));
    cizgi(canvas, 7, -2, 9, -8, 4, const Color(0xFF3F8F63));
    daire(canvas, 9.5, -9, 4, const Color(0xFF3F8F63));
    oval(canvas, 14.5, -8.5, 6, 2.6, const Color(0xFFF0A23B));
    daire(canvas, 10.5, -10, 0.8, _beyaz);
    canvas.restore();
  }

  /// Seviye 16: öne doğru genişleyen patika.
  void _patika(Canvas canvas) {
    final yol = Path();
    yol.moveTo(196, 160);
    yol.cubicTo(178, 176, 60, 186, 20, 220);
    yol.lineTo(86, 220);
    yol.cubicTo(104, 196, 190, 184, 203, 160);
    yol.close();
    final renk = mevsim == Mevsim.kis
        ? const Color(0xFFD8D6CF)
        : const Color(0xFFE2D2AE);
    canvas.drawPath(yol, dolgu(renk));
  }

  /// Seviye 16: patikanın yanındaki bank.
  void _bank(Canvas canvas) {
    const tahta = Color(0xFFA9713F);
    const ayak = Color(0xFF5B5F62);
    cizgi(canvas, 44, 206, 44, 192, 2, ayak);
    cizgi(canvas, 72, 206, 72, 192, 2, ayak);
    cizgi(canvas, 41, 199, 75, 199, 3.4, tahta);
    cizgi(canvas, 41, 192, 75, 192, 2.6, tahta);
    cizgi(canvas, 41, 187.5, 75, 187.5, 2.6, tahta);
  }

  /// Seviye 19: ağaçların arasından bakan geyik. Başını eğip kaldırır.
  void _geyik(Canvas canvas) {
    const kurk = Color(0xFFB07A4A);
    const x = 328.0;
    const y = 172.0;
    final bas = 3 * _salinim(1, 0.2);
    for (final bx in const [-9.0, -5.0, 6.0, 10.0]) {
      cizgi(canvas, x + bx, y - 12, x + bx, y, 2, const Color(0xFF8E5F37));
    }
    oval(canvas, x, y - 15, 28, 12, kurk);
    cizgi(canvas, x - 11, y - 17, x - 17, y - 28 + bas, 4.6, kurk);
    oval(canvas, x - 20, y - 30 + bas, 11, 7, kurk);
    daire(canvas, x - 25, y - 29 + bas, 1.3, _govdeKoyu);
    daire(canvas, x - 20, y - 31 + bas, 0.8, _govdeKoyu);
    // Boynuzlar
    cizgi(canvas, x - 17, y - 33 + bas, x - 14, y - 43 + bas, 1.5, _govdeKoyu);
    cizgi(canvas, x - 15.5, y - 38 + bas, x - 10, y - 41 + bas, 1.3,
        _govdeKoyu);
    cizgi(canvas, x - 19, y - 33 + bas, x - 22, y - 43 + bas, 1.5, _govdeKoyu);
    cizgi(canvas, x - 20.5, y - 38 + bas, x - 26, y - 41 + bas, 1.3,
        _govdeKoyu);
    // Sırtındaki benekler ve kuyruğu
    daire(canvas, x - 3, y - 18, 1, _beyaz);
    daire(canvas, x + 3, y - 17, 1, _beyaz);
    daire(canvas, x + 8, y - 18, 1, _beyaz);
    daire(canvas, x + 14, y - 17, 2.2, _beyaz);
  }

  // ------------------------------------------------------- uçan canlılar

  /// Seviye 9: gökyüzünden geçen iki kuş.
  void _kuslar(Canvas canvas) {
    for (var i = 0; i < 2; i++) {
      final t = (zaman + i * 0.13) % 1;
      final x = -20 + 400 * t;
      final y = 24 + i * 9 + 4 * _salinim(3, i * 0.3);
      final kanat = 4 * _salinim(24, i * 0.4);
      final yol = Path();
      yol.moveTo(x - 9, y - kanat);
      yol.quadraticBezierTo(x - 4, y - 3 - kanat * 0.4, x, y);
      yol.quadraticBezierTo(x + 4, y - 3 - kanat * 0.4, x + 9, y - kanat);
      canvas.drawPath(yol, kalem(const Color(0xFF3B4A52), 1.8));
    }
  }

  /// Seviye 7: çiçeklerin üstünde uçan kelebekler.
  void _kelebekler(Canvas canvas) {
    _kelebek(canvas, 82 + 30 * _salinim(1, 0), 150 + 12 * _salinim(2, 0.1),
        const Color(0xFFE98A4B));
    if (seviye >= 12) {
      _kelebek(canvas, 262 + 26 * _salinim(1, 0.5),
          146 + 10 * _salinim(3, 0.3), const Color(0xFF7C9BE0));
    }
  }

  void _kelebek(Canvas canvas, double x, double y, Color renk) {
    // Kanat çırpma: kanatların genişliği 0,3 ile 1 arasında değişir.
    final acik = 0.3 + 0.7 * _salinim(26, 0).abs();
    oval(canvas, x - 4 * acik, y - 2, 8 * acik, 8, renk);
    oval(canvas, x + 4 * acik, y - 2, 8 * acik, 8, renk);
    oval(canvas, x - 3 * acik, y + 3, 6 * acik, 6, renk);
    oval(canvas, x + 3 * acik, y + 3, 6 * acik, 6, renk);
    cizgi(canvas, x, y - 4, x, y + 4, 1.4, _govdeKoyu);
  }

  /// Gece kelebeklerin yerini ateş böcekleri alır.
  void _atesBocekleri(Canvas canvas) {
    for (var i = 0; i < 7; i++) {
      final x = 40 + i * 44 + 12 * _salinim(1, i * 0.23);
      final y = 158 + (i * 29 % 36) + 8 * _salinim(2, i * 0.31);
      final isik = 0.5 + 0.5 * _salinim(4, i * 0.37);
      daire(canvas, x, y, 5, const Color(0xFFFFE98A).withValues(alpha: 0.25 * isik));
      daire(canvas, x, y, 1.6, const Color(0xFFFFF3B0).withValues(alpha: isik));
    }
  }

  /// Seviye 18: kovanın çevresinde dönen arılar.
  void _arilar(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      final aci = (zaman * (2 * i + 5) + i * 0.33) * 2 * math.pi;
      final x = 196 + math.cos(aci) * (13 + i * 5);
      final y = 134 + math.sin(aci) * (8 + i * 3);
      oval(canvas, x, y - 2, 4, 2.4, const Color(0x99FFFFFF));
      oval(canvas, x, y, 4.6, 3, const Color(0xFFF2B632));
      cizgi(canvas, x, y - 1, x, y + 1, 1, _govdeKoyu);
    }
  }

  // ------------------------------------------------------------- mevsim

  /// Kışın kar, sonbaharda yaprak, ilkbaharda taç yaprağı düşer.
  void _mevsimYagisi(Canvas canvas) {
    if (mevsim == Mevsim.yaz) return;
    final sayi = mevsim == Mevsim.kis ? 34 : 11;
    for (var i = 0; i < sayi; i++) {
      final hiz = 1 + i % 2; // tam sayı: döngü başa dönerken sıçramasın
      final t = (zaman * hiz + i * 0.137) % 1;
      final x = (i * 71 % 360) + 12 * _salinim(hiz, i * 0.19);
      final y = -8 + 230 * t;
      if (mevsim == Mevsim.kis) {
        daire(canvas, x, y, 1.1 + i % 3 * 0.5, _beyaz.withValues(alpha: 0.85));
      } else {
        final renk = mevsim == Mevsim.sonbahar
            ? _yapraklar[i % 3]
            : const Color(0xFFF7B9C9);
        _yaprak(canvas, x, y, t * 6 * math.pi + i, 7, renk);
      }
    }
  }

  /// Bir değer değiştiyse sahne yeniden çizilir.
  @override
  bool shouldRepaint(covariant OrmanCizici oldDelegate) =>
      oldDelegate.zaman != zaman ||
      oldDelegate.seviye != seviye ||
      oldDelegate.tamamlanan != tamamlanan ||
      oldDelegate.mevsim != mevsim ||
      oldDelegate.vakit != vakit;
}

/// Orman çizimini ekranda gösteren ve hareket ettiren widget.
///
/// AnimationController 20 saniyede 0'dan 1'e çıkan bir sayı üretir ve başa
/// döner. AnimatedBuilder her karede çizimi bu yeni sayıyla tekrar yapar.
/// SingleTickerProviderStateMixin, ekran görünmezken sayacı durdurur.
class OrmanSahnesi extends StatefulWidget {
  final int seviye;

  /// Baştan sona bitirilip koruya dikilen orman sayısı.
  final int tamamlanan;

  /// false ise resim durur. Küçük önizlemelerde pil harcamamak için.
  final bool hareketli;
  final double yariCap;

  const OrmanSahnesi({
    super.key,
    required this.seviye,
    this.tamamlanan = 0,
    this.hareketli = true,
    this.yariCap = 20,
  });

  @override
  State<OrmanSahnesi> createState() => _OrmanSahnesiState();
}

class _OrmanSahnesiState extends State<OrmanSahnesi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dongu;

  @override
  void initState() {
    super.initState();
    _dongu = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
      value: 0.12,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Telefonda "animasyonları kaldır" ayarı açıksa sahne sabit kalır.
    final animasyonKapali = MediaQuery.disableAnimationsOf(context);
    if (widget.hareketli && !animasyonKapali) {
      if (!_dongu.isAnimating) _dongu.repeat();
    } else {
      _dongu.stop();
    }
  }

  @override
  void dispose() {
    _dongu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    // RepaintBoundary: her karede yalnız bu resim yeniden çizilir, ekranın
    // geri kalanı çizilmez.
    return Semantics(
      image: true,
      label: 'Yaşam Ormanı çizimi, seviye ${widget.seviye}',
      child: AspectRatio(
        aspectRatio: 360 / 220,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.yariCap),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _dongu,
              builder: (context, _) => CustomPaint(
                size: Size.infinite,
                painter: OrmanCizici(
                  seviye: widget.seviye,
                  tamamlanan: widget.tamamlanan,
                  mevsim: mevsimBul(simdi),
                  vakit: vakitBul(simdi),
                  zaman: _dongu.value,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
