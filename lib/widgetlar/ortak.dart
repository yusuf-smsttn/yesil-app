import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/tema.dart';

/// Uygulamanın her yerinde kullanılan yuvarlak köşeli kart.
/// Renk verilmezse açık temada beyaz, koyu temada koyu gri olur.
class Kart extends StatelessWidget {
  final Widget child;
  final Color? renk;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const Kart({
    super.key,
    required this.child,
    this.renk,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final kose = BorderRadius.circular(20);
    return Material(
      color: renk ?? kartRengi(context),
      borderRadius: kose,
      child: InkWell(
        borderRadius: kose,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Bölüm başlığı. Sağına bir düğme konabilir ("Tümünü gör" gibi).
class BolumBasligi extends StatelessWidget {
  final String metin;
  final Widget? sag;

  const BolumBasligi(this.metin, {super.key, this.sag});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              metin,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (sag != null) sag!,
        ],
      ),
    );
  }
}

/// Büyük bir sayı ve altında açıklaması.
class SayiKutusu extends StatelessWidget {
  final String deger;
  final String etiket;

  /// Verilmezse temanın yazı rengi kullanılır.
  final Color? renk;

  const SayiKutusu({
    super.key,
    required this.deger,
    required this.etiket,
    this.renk,
  });

  @override
  Widget build(BuildContext context) {
    final renk = this.renk ?? Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            deger,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: renk,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          etiket,
          style: TextStyle(fontSize: 12, color: renk.withValues(alpha: 0.75)),
        ),
      ],
    );
  }
}

/// Liste boşken gösterilen açıklama.
class BosDurum extends StatelessWidget {
  final IconData ikon;
  final String metin;

  const BosDurum({super.key, required this.ikon, required this.metin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(ikon, size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(
            metin,
            textAlign: TextAlign.center,
            style: TextStyle(color: solukRenk(context)),
          ),
        ],
      ),
    );
  }
}

/// Renkli, yuvarlak arka planlı ikon.
class IkonDairesi extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final double boyut;

  const IkonDairesi({
    super.key,
    required this.ikon,
    required this.renk,
    this.boyut = 40,
  });

  @override
  Widget build(BuildContext context) {
    // Koyu temada koyu renkli ikonlar zor seçildiği için renk biraz açılır.
    final renk = koyuMu(context)
        ? Color.lerp(this.renk, Colors.white, 0.35)!
        : this.renk;
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(ikon, color: renk, size: boyut * 0.55),
    );
  }
}

/// Yuvarlak uçlu ilerleme çubuğu.
class IlerlemeCubugu extends StatelessWidget {
  final double deger;
  final Color renk;

  const IlerlemeCubugu({super.key, required this.deger, required this.renk});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: deger.clamp(0.0, 1.0),
        minHeight: 8,
        color: renk,
        backgroundColor: renk.withValues(alpha: 0.15),
      ),
    );
  }
}

/// Silmeden önce onay isteyen pencere.
Future<bool> silmeOnayi(BuildContext context, String metin) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Silinsin mi?'),
      content: Text(metin),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(c).pop(true),
          child: const Text('Sil'),
        ),
      ],
    ),
  );
  return sonuc ?? false;
}

/// Sayı girilen küçük pencere. Vazgeçilirse null döner.
Future<double?> sayiSor(
  BuildContext context, {
  required String baslik,
  required String birim,
  double? baslangic,
}) async {
  final kutu = TextEditingController(
    text: baslangic == null ? '' : baslangic.toString(),
  );
  final sonuc = await showDialog<double>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(baslik),
      content: TextField(
        controller: kutu,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(suffixText: birim),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () {
            final s = double.tryParse(kutu.text.trim().replaceAll(',', '.'));
            Navigator.of(c).pop(s);
          },
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
  // Kutu, pencerenin kapanma animasyonu bitmeden yok edilmesin diye
  // burada dispose edilmiyor.
  return sonuc;
}
