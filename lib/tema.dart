import 'package:material_ui/material_ui.dart';

/// Uygulamanın renkleri. Her modülün kendi rengi var.
class Renkler {
  static const ana = Color(0xFF2D5A3F);
  static const adacayi = Color(0xFF8FB596);
  static const krem = Color(0xFFF6F5F0);
  static const koyuZemin = Color(0xFF111813);
  static const sigara = Color(0xFF2D5A3F);
  static const kan = Color(0xFFE11D48);
  static const geriDonusum = Color(0xFF0891B2);
  static const esya = Color(0xFFD97706);
  static const saglik = Color(0xFF0D9488);
  static const gonullu = Color(0xFF4F46E5);
}

/// Açık tema: koyu yeşil ana renk, krem zemin.
/// Zemin rengi colorScheme.surface üzerinden verildiği için sayfaların
/// zemini ve üst çubukları aynı krem rengi alır.
final acikTema = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    primary: Renkler.ana,
    surface: Renkler.krem,
  ),
);

/// Koyu tema: koyu yeşilimsi zemin, ana renk olarak açık adaçayı yeşili.
/// Koyu yeşil yazı koyu zeminde okunmadığı için ana renk burada açılıyor.
final koyuTema = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    brightness: Brightness.dark,
    primary: Renkler.adacayi,
    surface: Renkler.koyuZemin,
  ),
);

/// Hesabım > Görünüm seçimi: 'sistem', 'acik' ya da 'koyu'.
ThemeMode temaModu(String secim) => switch (secim) {
      'acik' => ThemeMode.light,
      'koyu' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

bool koyuMu(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Açıklama ve kaynak yazılarının soluk rengi. İki temada da okunur.
Color solukRenk(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

/// Kartların rengi: açık temada beyaz, koyu temada zeminden biraz açık.
Color kartRengi(BuildContext context) => koyuMu(context)
    ? Theme.of(context).colorScheme.surfaceContainerHigh
    : Colors.white;

/// Koyu temada koyu renkli yazı ve ikonlar zor seçildiği için rengi açar.
/// Zaten açık olan renkler (örneğin beyaz) olduğu gibi bırakılır.
Color okunurRenk(BuildContext context, Color renk) {
  if (!koyuMu(context) || renk.computeLuminance() > 0.45) return renk;
  return Color.lerp(renk, Colors.white, 0.35)!;
}

/// Formlardaki metin kutularının ortak görünümü.
/// Dolgu rengi yarı saydam olduğu için açık ve koyu temada aynı kod çalışır.
InputDecoration alanStili(String etiket, IconData ikon) {
  return InputDecoration(
    labelText: etiket,
    prefixIcon: Icon(ikon),
    filled: true,
    fillColor: Renkler.adacayi.withValues(alpha: 0.12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  );
}

/// Büyük, tam genişlikte ana buton görünümü.
final buyukButon = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  ),
);
