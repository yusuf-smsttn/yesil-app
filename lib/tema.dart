import 'package:material_ui/material_ui.dart';

/// Uygulamanın renk paleti. Her modülün kendi vurgu rengi var.
class Renkler {
  static const ana = Color(0xFF2D5A3F);
  static const anaAcik = Color(0xFF3E7554);
  static const anaKoyu = Color(0xFF1D3D2A);
  static const adacayi = Color(0xFF8FB596);
  static const adacayiPastel = Color(0xFFEBF3EC);
  static const krem = Color(0xFFF6F5F0);
  static const koyuZemin = Color(0xFF111513);
  static const koyuKart = Color(0xFF181D1A);
  static const sigara = Color(0xFF2D5A3F);
  static const kan = Color(0xFFE11D48);
  static const geriDonusum = Color(0xFF0891B2);
  static const esya = Color(0xFFD97706);
  static const saglik = Color(0xFF0D9488);
  static const gonullu = Color(0xFF4F46E5);
}

/// Açık tema: koyu orman yeşili ana renk, sıcak krem zemin.
final acikTema = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    primary: Renkler.ana,
    surface: Renkler.krem,
  ),
  scaffoldBackgroundColor: Renkler.krem,
  appBarTheme: const AppBarTheme(
    backgroundColor: Renkler.krem,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: Color(0xFF18181B),
      fontSize: 19,
      fontWeight: FontWeight.w800,
    ),
  ),
);

/// Koyu tema: koyu orman zemini, ana renk olarak adaçayı yeşili.
final koyuTema = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    brightness: Brightness.dark,
    primary: Renkler.adacayi,
    surface: Renkler.koyuZemin,
  ),
  scaffoldBackgroundColor: Renkler.koyuZemin,
  appBarTheme: const AppBarTheme(
    backgroundColor: Renkler.koyuZemin,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 19,
      fontWeight: FontWeight.w800,
    ),
  ),
);

/// Hesabım > Görünüm seçimi: 'sistem', 'acik' ya da 'koyu'.
ThemeMode temaModu(String secim) {
  switch (secim) {
    case 'acik':
      return ThemeMode.light;
    case 'koyu':
      return ThemeMode.dark;
    default:
      return ThemeMode.system; // telefonun ayarına göre
  }
}

bool koyuMu(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Açıklama ve kaynak yazılarının soluk rengi. İki temada da okunur.
Color solukRenk(BuildContext context) => koyuMu(context)
    ? const Color(0xFFA1A1AA)
    : const Color(0xFF71717A);

/// Kartların rengi: açık temada beyaz, koyu temada derin yeşilimsi koyu gri.
Color kartRengi(BuildContext context) =>
    koyuMu(context) ? Renkler.koyuKart : Colors.white;

/// Kart kenarlık rengi: yumuşak derinlik verir.
Color kenarRengi(BuildContext context) => koyuMu(context)
    ? const Color(0xFF272E2A)
    : const Color(0xFFE4E4E7).withValues(alpha: 0.8);

/// Kartların içindeki ikinci seviye kutu zemini (ör. odak kartı sayı şeridi).
Color icKutuRengi(BuildContext context) => koyuMu(context)
    ? const Color(0xFF131815)
    : Renkler.krem;

/// Koyu temada koyu renkli yazı ve ikonlar zor seçildiği için rengi açar.
/// Zaten açık olan renkler (örneğin beyaz) olduğu gibi bırakılır.
/// computeLuminance rengin parlaklığını 0 (siyah) ile 1 (beyaz) arasında
/// verir. Color.lerp iki rengi karıştırır: burada %38 beyaz eklenir.
Color okunurRenk(BuildContext context, Color renk) {
  if (!koyuMu(context) || renk.computeLuminance() > 0.45) return renk;
  return Color.lerp(renk, Colors.white, 0.38)!;
}

/// Modül rengine uygun modern geçiş (gradient) üretir.
LinearGradient modulGecisi(Color renk) {
  final koyu = Color.lerp(renk, Colors.black, 0.22)!;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [renk, koyu],
  );
}

/// Formlardaki metin kutularının ortak görünümü.
InputDecoration alanStili(String etiket, IconData ikon) {
  return InputDecoration(
    labelText: etiket,
    prefixIcon: Icon(ikon, size: 20),
    filled: true,
    fillColor: Renkler.adacayi.withValues(alpha: 0.12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Renkler.adacayi.withValues(alpha: 0.35)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Renkler.adacayi.withValues(alpha: 0.3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Renkler.ana, width: 1.6),
    ),
  );
}

/// Büyük, tam genişlikte ana buton görünümü.
final buyukButon = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
);
