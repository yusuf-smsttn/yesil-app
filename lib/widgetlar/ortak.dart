import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Uygulamanın her yerinde kullanılan yumuşak kenarlıklı, yuvarlak köşeli kart.
/// [gecis] verilirse renk geçişli (gradient) kahraman kartı olarak çizilir.
///
/// Yapıcıdaki required parametreler zorunlu, diğerleri isteğe bağlı.
/// padding ve yariCap verilmezse varsayılan değerleri kullanılır.
class Kart extends StatelessWidget {
  final Widget child;
  final Color? renk;
  final Gradient? gecis;
  final Color? kenarlik;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double yariCap;

  const Kart({
    super.key,
    required this.child,
    this.renk,
    this.gecis,
    this.kenarlik,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.yariCap = 24,
  });

  @override
  Widget build(BuildContext context) {
    final kose = BorderRadius.circular(yariCap);
    final renkliKart = renk != null || gecis != null;
    final golgeRengi = gecis != null
        ? (renk ?? Renkler.ana).withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: koyuMu(context) ? 0.18 : 0.04);

    return Container(
      decoration: BoxDecoration(
        color: gecis == null ? (renk ?? kartRengi(context)) : null,
        gradient: gecis,
        borderRadius: kose,
        border: renkliKart && kenarlik == null
            ? null
            : Border.all(color: kenarlik ?? kenarRengi(context)),
        boxShadow: [
          BoxShadow(
            color: golgeRengi,
            blurRadius: gecis != null ? 18 : 10,
            offset: Offset(0, gecis != null ? 8 : 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: kose,
        child: InkWell(
          borderRadius: kose,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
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
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              metin,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
            ),
          ),
          ?sag,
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
  final bool ortala;

  const SayiKutusu({
    super.key,
    required this.deger,
    required this.etiket,
    this.renk,
    this.ortala = false,
  });

  @override
  Widget build(BuildContext context) {
    final renk = this.renk == null
        ? Theme.of(context).colorScheme.onSurface
        : okunurRenk(context, this.renk!);
    return Column(
      crossAxisAlignment:
          ortala ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          // Sayı değişince eskisi solar, yenisi belirir.
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              deger,
              key: ValueKey(deger),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: renk,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          etiket,
          textAlign: ortala ? TextAlign.center : TextAlign.start,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: this.renk == Colors.white
                ? Colors.white.withValues(alpha: 0.8)
                : solukRenk(context),
          ),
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
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              ikon,
              size: 28,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            metin,
            textAlign: TextAlign.center,
            style: TextStyle(color: solukRenk(context), height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Yumuşak yuvarlatılmış kare rozet içinde ikon.
/// [dolu] true ise tam renkli zemin + beyaz ikon şeklinde çizilir.
class IkonDairesi extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final double boyut;
  final bool dolu;

  const IkonDairesi({
    super.key,
    required this.ikon,
    required this.renk,
    this.boyut = 42,
    this.dolu = false,
  });

  @override
  Widget build(BuildContext context) {
    final gosterimRengi = okunurRenk(context, renk);
    final kose = BorderRadius.circular(boyut * 0.32);

    if (dolu) {
      return Container(
        width: boyut,
        height: boyut,
        decoration: BoxDecoration(
          color: renk,
          borderRadius: kose,
          boxShadow: [
            BoxShadow(
              color: renk.withValues(alpha: 0.28),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(ikon, color: Colors.white, size: boyut * 0.52),
      );
    }

    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        color: gosterimRengi.withValues(alpha: koyuMu(context) ? 0.18 : 0.12),
        borderRadius: kose,
      ),
      child: Icon(ikon, color: gosterimRengi, size: boyut * 0.52),
    );
  }
}

/// Yuvarlak uçlu ilerleme çubuğu.
class IlerlemeCubugu extends StatelessWidget {
  final double deger;
  final Color renk;
  final double yukseklik;

  const IlerlemeCubugu({
    super.key,
    required this.deger,
    required this.renk,
    this.yukseklik = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(yukseklik),
      // TweenAnimationBuilder: değer değişince çubuk yeni yerine kayarak
      // gider. İlk açılışta 0'dan başlar.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: deger.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, dolu, _) => LinearProgressIndicator(
          value: dolu,
          minHeight: yukseklik,
          color: renk,
          backgroundColor: renk.withValues(alpha: 0.16),
        ),
      ),
    );
  }
}

/// Küçük, hap biçiminde etiket rozeti.
class EtiketRozeti extends StatelessWidget {
  final String metin;
  final Color renk;
  final bool dolu;

  const EtiketRozeti({
    super.key,
    required this.metin,
    required this.renk,
    this.dolu = false,
  });

  @override
  Widget build(BuildContext context) {
    final gosterim = okunurRenk(context, renk);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: dolu
            ? renk
            : gosterim.withValues(alpha: koyuMu(context) ? 0.18 : 0.11),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        metin,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: dolu ? Colors.white : gosterim,
        ),
      ),
    );
  }
}

/// Formlardaki tarih satırı. "Değiştir" takvimi açar, seçilen gün [onSecildi]
/// ile forma geri verilir. Gelecek bir gün seçilemez.
class TarihSatiri extends StatelessWidget {
  final String baslik;
  final DateTime tarih;
  final ValueChanged<DateTime> onSecildi;

  const TarihSatiri({
    super.key,
    this.baslik = 'Tarih',
    required this.tarih,
    required this.onSecildi,
  });

  Future<void> _sec(BuildContext context) async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: tarih,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (secilen != null) onSecildi(secilen);
  }

  @override
  Widget build(BuildContext context) {
    final bugun = gunFarki(tarih, DateTime.now()) == 0;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: Text(baslik),
      subtitle: Text(bugun ? 'Bugün, ${tarihYaz(tarih)}' : tarihYaz(tarih)),
      trailing: Text(
        'Değiştir',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: okunurRenk(context, Renkler.ana),
        ),
      ),
      onTap: () => _sec(context),
    );
  }
}

/// Sayı girilen küçük pencere. Vazgeçilirse null döner. Yazılan sayı
/// [enAz] ile [enCok] arasında değilse pencere kapanmaz, uyarı gösterir.
Future<double?> sayiSor(
  BuildContext context, {
  required String baslik,
  required String birim,
  double? baslangic,
  required double enAz,
  required double enCok,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _SayiPenceresi(
      baslik: baslik,
      birim: birim,
      baslangic: baslangic,
      enAz: enAz,
      enCok: enCok,
    ),
  );
}

class _SayiPenceresi extends StatefulWidget {
  final String baslik;
  final String birim;
  final double? baslangic;
  final double enAz;
  final double enCok;

  const _SayiPenceresi({
    required this.baslik,
    required this.birim,
    required this.baslangic,
    required this.enAz,
    required this.enCok,
  });

  @override
  State<_SayiPenceresi> createState() => _SayiPenceresiState();
}

class _SayiPenceresiState extends State<_SayiPenceresi> {
  final _kutu = TextEditingController();
  String? _hata;

  @override
  void initState() {
    super.initState();
    final ilk = widget.baslangic;
    if (ilk != null) _kutu.text = kisaSayi(ilk);
  }

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  void _tamam() {
    final sayi = sayiOku(_kutu.text);
    if (sayi == null || sayi < widget.enAz || sayi > widget.enCok) {
      setState(() {
        _hata = '${kisaSayi(widget.enAz)} ile ${kisaSayi(widget.enCok)} '
            'arasında bir sayı yaz.';
      });
      return;
    }
    Navigator.of(context).pop(sayi);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.baslik),
      content: TextField(
        controller: _kutu,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: widget.birim,
          errorText: _hata,
          errorMaxLines: 2,
        ),
        onSubmitted: (_) => _tamam(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _tamam, child: const Text('Tamam')),
      ],
    );
  }
}
