import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// "Şu an içme isteğim var" ekranı.
/// 3 dakikalık sayaç ve 4-4-4 nefes egzersizi. Sayaç sonuna kadar
/// tamamlanırsa "atlatılan kriz" sayısı 1 artar.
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

  @override
  void initState() {
    super.initState();
    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (_) => _tik());
  }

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

  String get _evreMetni => switch (_evre) {
        0 => 'Nefes al',
        1 => 'Tut',
        _ => 'Yavaşça ver',
      };

  @override
  Widget build(BuildContext context) {
    final kalan = _toplamSaniye - _gecen;
    final dakika = kalan ~/ 60;
    final saniye = (kalan % 60).toString().padLeft(2, '0');
    final buyuk = _evre == 0 || _evre == 1;

    return Scaffold(
      backgroundColor: Renkler.ana,
      appBar: AppBar(
        backgroundColor: Renkler.ana,
        foregroundColor: Colors.white,
        title: const Text('Kriz anı'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_bitti) ...[
              const Icon(Icons.emoji_events, color: Colors.white, size: 72),
              const SizedBox(height: 12),
              const Text(
                'Krizi atlattın',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'İstek dalgalar halinde gelir ve geçer. Bu sefer geçti.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Renkler.ana,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kapat'),
              ),
            ] else ...[
              Text(
                '$dakika:$saniye',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'İstek genellikle birkaç dakikada geçer. Sayaç bitene kadar '
                'nefesine odaklan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              Center(
                child: AnimatedContainer(
                  duration: const Duration(seconds: 4),
                  curve: Curves.easeInOut,
                  width: buyuk ? 220 : 120,
                  height: buyuk ? 220 : 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Renkler.adacayi.withValues(alpha: 0.35),
                    border: Border.all(color: Renkler.adacayi, width: 3),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _evreMetni,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _Oneri(Icons.local_drink, 'Bir bardak su iç'),
              const _Oneri(Icons.directions_walk,
                  'Bulunduğun ortamı değiştir, kısa bir yürüyüş yap'),
              const _Oneri(Icons.restaurant, 'Şekersiz sakız çiğne'),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => telefonAc('171'),
              icon: const Icon(Icons.phone),
              label: const Text('ALO 171 Sigara Bırakma Hattını ara'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Oneri extends StatelessWidget {
  final IconData ikon;
  final String metin;
  const _Oneri(this.ikon, this.metin);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(ikon, color: Renkler.adacayi),
          const SizedBox(width: 12),
          Expanded(
            child: Text(metin, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
