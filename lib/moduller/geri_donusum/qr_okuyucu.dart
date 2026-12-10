import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Kamerayla QR okur ve okunan metni bir önceki ekrana geri verir.
class QrOkuyucu extends StatefulWidget {
  const QrOkuyucu({super.key});

  @override
  State<QrOkuyucu> createState() => _QrOkuyucuState();
}

class _QrOkuyucuState extends State<QrOkuyucu> {
  bool _okundu = false;

  void _algilandi(BarcodeCapture yakalanan) {
    if (_okundu) return;
    for (final kod in yakalanan.barcodes) {
      final metin = kod.rawValue;
      if (metin != null && metin.isNotEmpty) {
        _okundu = true;
        Navigator.of(context).pop(metin);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teslim noktasının QR kodu')),
      body: Stack(
        children: [
          MobileScanner(onDetect: _algilandi),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Teslim noktasındaki QR kodu kameraya göster',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
