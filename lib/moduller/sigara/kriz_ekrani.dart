import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/cizim.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// "Şu an içme isteğim var" ekranı.
/// Akciğer ve diyafram nefes simülasyonu, 3 dakikalık sayaç ve 3 anlık adım.
/// Sayaç sonuna kadar tamamlanırsa "atlatılan kriz" sayısı 1 artar.
class KrizEkrani extends StatefulWidget {
  const KrizEkrani({super.key});

  @override
  State<KrizEkrani> createState() => _KrizEkraniState();
}

class _KrizEkraniState extends State<KrizEkrani> {
  static const _toplamSaniye = 180;
  Timer? _zamanlayici;
  int _gecen = 0;
  bool _bitti = false;
  int _seciliAdim = 0;

  // Timer.periodic: verilen fonksiyonu her saniye bir kez çağırır.
  // Her çağrıda setState ile _gecen 1 artar, ekrandaki sayaç ve nefes
  // evresi buna göre yeniden çizilir.
  @override
  void initState() {
    super.initState();
    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (_) => _tik());
  }

  // Ekran kapanınca zamanlayıcı durdurulmalı, yoksa arka planda çalışır.
  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  void _tik() {
    setState(() => _gecen++);
    if (_gecen >= _toplamSaniye) {
      _zamanlayici?.cancel();
      setState(() => _bitti = true);
      if (veri.sigara != null) {
        veri.sigaraGuncelle({'atlatilanKriz': FieldValue.increment(1)});
      }
    }
  }

  /// 12 saniyelik döngü: 0-4 nefes al, 4-8 tut, 8-12 ver.
  int get _evre => (_gecen % 12) ~/ 4;

  String get _evreBaslik {
    if (_evre == 0) return 'Derin nefes al';
    if (_evre == 1) return 'Nefesini tut';
    return 'Yavaşça ver';
  }

  String get _evreAlt {
    if (_evre == 0) {
      return 'Burnundan yavaşça nefes al (4 sn)';
    }
    if (_evre == 1) return 'Omuzlarını gevşet (4 sn)';
    return 'Ağzından yavaşça ver (4 sn)';
  }

  /// Ekrandaki 3 öneri kartı. Üçüncüsü kullanıcının birikimine göre değişir.
  List<_Oneri> get _adimlar {
    final hedef = veri.sigara?.hedefAdi ?? '';
    final para = paraYaz(veri.sigara?.birikenPara ?? 0);
    return [
      const _Oneri(
        Icons.water_drop_rounded,
        'Su iç',
        'Bir bardak soğuk su iç. İrlanda sağlık kurumu HSE, istek gelince '
            'soğuk su içmeyi öneriyor.',
      ),
      const _Oneri(
        Icons.timer_rounded,
        'Bekle',
        'Bir içme isteği genelde 3-5 dakikada geçer (HSE). Bu sayacın '
            'bitmesini bekle.',
      ),
      _Oneri(
        Icons.flag_rounded,
        'Hedefin',
        hedef.isEmpty
            ? 'Şimdiye kadar $para biriktirdin. Emeğini ve sağlıklı günlerini '
                'hatırla.'
            : 'Şimdiye kadar $para biriktirdin. "$hedef" hedefine her gün '
                'biraz daha yaklaşıyorsun.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final kalan = _toplamSaniye - _gecen;
    final dakika = kalan ~/ 60;
    final saniye = (kalan % 60).toString().padLeft(2, '0');
    final buyuk = _evre == 0 || _evre == 1;
    final adimlar = _adimlar;
    final koyu = koyuMu(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nefes ve istek yönetimi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            if (_bitti) ...[
              Kart(
                yariCap: 28,
                gecis: modulGecisi(Renkler.ana),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        color: Colors.white, size: 64),
                    const SizedBox(height: 12),
                    const Text(
                      'Krizi atlattın',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'İstek dalgalar halinde gelir ve geçer. Bu sefer geçti.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Renkler.ana,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Yolculuğuma devam et'),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // --------------------------------------- Akciğer simülasyonu
              Kart(
                yariCap: 28,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Akciğerlerinle ritmi takip et',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: solukRenk(context),
                          ),
                        ),
                        EtiketRozeti(
                          metin: '$dakika:$saniye',
                          renk: Renkler.ana,
                          dolu: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 170,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(seconds: 4),
                            curve: Curves.easeInOut,
                            width: buyuk ? 158 : 108,
                            height: buyuk ? 158 : 108,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: koyu
                                  ? Renkler.ana.withValues(alpha: 0.28)
                                  : Renkler.adacayiPastel,
                            ),
                          ),
                          AnimatedScale(
                            duration: const Duration(seconds: 4),
                            curve: Curves.easeInOut,
                            scale: buyuk ? 1.08 : 0.88,
                            child: SizedBox(
                              width: 132,
                              height: 120,
                              child: CustomPaint(
                                painter: _AkcigerCizici(
                                  renk: okunurRenk(context, Renkler.ana),
                                  dolu: buyuk,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _evreBaslik,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: okunurRenk(context, Renkler.ana),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _evreAlt,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: solukRenk(context)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --------------------------------------- 3 etkili adım
              Text(
                'Şu an yapabileceklerin',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: solukRenk(context),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < adimlar.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Kart(
                        yariCap: 18,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        renk: _seciliAdim == i ? Renkler.ana : null,
                        onTap: () => setState(() => _seciliAdim = i),
                        child: Column(
                          children: [
                            Icon(
                              adimlar[i].ikon,
                              size: 20,
                              color: _seciliAdim == i
                                  ? Colors.white
                                  : okunurRenk(context, Renkler.ana),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              adimlar[i].baslik,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _seciliAdim == i ? Colors.white : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Kart(
                yariCap: 20,
                renk: koyu
                    ? Renkler.ana.withValues(alpha: 0.2)
                    : Renkler.adacayiPastel,
                kenarlik: Renkler.adacayi.withValues(alpha: 0.45),
                child: Text(
                  adimlar[_seciliAdim].metin,
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => telefonAc('171'),
              icon: const Icon(Icons.phone_rounded, size: 18),
              label: const Text('ALO 171 Sigara Bırakma Hattını ara'),
            ),
            TextButton(
              onPressed: () => baglantiAc(kaynakHse.adres),
              child: const Text('Kaynak: HSE'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Öneri kartı: ikon, kısa başlık ve açıklama.
class _Oneri {
  final IconData ikon;
  final String baslik;
  final String metin;

  const _Oneri(this.ikon, this.baslik, this.metin);
}

/// Akciğer ve diyafram çizimi. 120 x 110'luk alana göre yazıldı.
/// dolu true iken (nefes alırken ve tutarken) akciğerlerin içi biraz daha
/// koyu boyanır ve diyafram düzleşir. Büyüyüp küçülme animasyonunu
/// çizim değil, dışındaki AnimatedScale yapıyor.
class _AkcigerCizici extends CustomPainter {
  final Color renk;
  final bool dolu;

  const _AkcigerCizici({required this.renk, required this.dolu});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 110);

    // Soluk borusu ve iki bronş
    final boru = Path()
      ..moveTo(60, 10)
      ..lineTo(60, 38)
      ..moveTo(60, 38)
      ..lineTo(48, 48)
      ..moveTo(60, 38)
      ..lineTo(72, 48);
    canvas.drawPath(boru, kalem(renk, 4.4, yumusakKose: true));

    // İki akciğer: önce içi yarı saydam boyanır, sonra kenarı çizilir.
    final ic = Paint()..color = renk.withValues(alpha: dolu ? 0.24 : 0.14);
    final kenar = kalem(renk, 3.5, yumusakKose: true);

    final sol = Path()
      ..moveTo(54, 34)
      ..cubicTo(38, 34, 22, 48, 20, 72)
      ..cubicTo(19, 84, 26, 90, 38, 88)
      ..cubicTo(47, 86, 54, 81, 54, 72)
      ..close();
    canvas.drawPath(sol, ic);
    canvas.drawPath(sol, kenar);

    // Sağ akciğer, sol akciğerin x = 60 çizgisine göre aynadaki görüntüsü.
    final sag = Path()
      ..moveTo(66, 34)
      ..cubicTo(82, 34, 98, 48, 100, 72)
      ..cubicTo(101, 84, 94, 90, 82, 88)
      ..cubicTo(73, 86, 66, 81, 66, 72)
      ..close();
    canvas.drawPath(sag, ic);
    canvas.drawPath(sag, kenar);

    // Diyafram: nefes alınca ortası aşağı iner, yani eğri düzleşir.
    final diyafram = Path()
      ..moveTo(22, 96)
      ..quadraticBezierTo(60, dolu ? 92 : 84, 98, 96);
    canvas.drawPath(diyafram, kalem(Renkler.esya, 3.5));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AkcigerCizici oldDelegate) =>
      oldDelegate.dolu != dolu || oldDelegate.renk != renk;
}
