import 'package:material_ui/material_ui.dart';

/// Uygulamanın renkleri. Her modülün kendi rengi var.
class Renkler {
  static const ana = Color(0xFF2D5A3F);
  static const adacayi = Color(0xFF8FB596);
  static const krem = Color(0xFFF6F5F0);
  static const sigara = Color(0xFF2D5A3F);
  static const kan = Color(0xFFE11D48);
  static const geriDonusum = Color(0xFF0891B2);
  static const esya = Color(0xFFD97706);
  static const saglik = Color(0xFF0D9488);
  static const gonullu = Color(0xFF4F46E5);
}

/// Uygulamanın genel teması: koyu yeşil ana renk, krem zemin.
final acikTema = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    primary: Renkler.ana,
  ),
  scaffoldBackgroundColor: Renkler.krem,
);

/// Formlardaki metin kutularının ortak görünümü.
InputDecoration alanStili(String etiket, IconData ikon) {
  return InputDecoration(
    labelText: etiket,
    prefixIcon: Icon(ikon),
    filled: true,
    fillColor: Colors.white,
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
