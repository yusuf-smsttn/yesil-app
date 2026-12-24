import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tarih, sayı ve bağlantı işleri için küçük yardımcı fonksiyonlar.

/// Dart'ın toLowerCase ve toUpperCase metotları Türkçe i/ı ayrımını bilmiyor
/// ("İ" yanlış küçülür, "i" noktasız büyür). Önce bu harfler çevriliyor.
String kucukHarf(String s) =>
    s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

String buyukHarf(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Günlük belgelerin anahtarı: 2026-12-10
String gunAnahtari(DateTime t) => DateFormat('yyyy-MM-dd').format(t);

/// Bu ayın anahtarı: 2026-12
String ayAnahtari(DateTime t) => DateFormat('yyyy-MM').format(t);

DateTime sadeceGun(DateTime t) => DateTime(t.year, t.month, t.day);

/// İki tarih arasındaki gün farkı (saatleri yok sayar).
int gunFarki(DateTime ilk, DateTime son) {
  final a = DateTime.utc(ilk.year, ilk.month, ilk.day);
  final b = DateTime.utc(son.year, son.month, son.day);
  return b.difference(a).inDays;
}

bool ayniAy(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;

String tarihYaz(DateTime t) => DateFormat('d MMMM y', 'tr_TR').format(t);

String kisaTarih(DateTime t) => DateFormat('d MMM', 'tr_TR').format(t);

String ayKisaAdi(DateTime t) => DateFormat('MMM', 'tr_TR').format(t);

/// "Aralık 2026"
String ayVeYil(DateTime t) => DateFormat('MMMM y', 'tr_TR').format(t);

String gunVeTarih(DateTime t) => DateFormat('d MMMM, EEEE', 'tr_TR').format(t);

String paraYaz(num tutar) => NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '₺',
      decimalDigits: 0,
    ).format(tutar);

String sayiYaz(num sayi, {int ondalik = 0}) => NumberFormat.decimalPatternDigits(
      locale: 'tr_TR',
      decimalDigits: ondalik,
    ).format(sayi);

/// Kullanıcının yazdığı "2,5" ya da "2.5" gibi sayıları okur.
double? sayiOku(String metin) =>
    double.tryParse(metin.trim().replaceAll(',', '.'));

/// Sayıyı metin kutusuna ve kayıt satırına uygun yazar: 2.0 -> "2",
/// 2.5 -> "2,5". sayiYaz'dan farkı, gereksiz ondalığı yazmaması.
String kisaSayi(double sayi) {
  if (sayi == sayi.roundToDouble()) return sayi.round().toString();
  return sayi.toString().replaceAll('.', ',');
}

/// Önlenen CO2'yi yazar. 1 kilodan azsa gram olarak: "94 g", "2,5 kg".
String co2Yaz(double kg) {
  if (kg > 0 && kg < 1) return '${(kg * 1000).round()} g';
  return '${sayiYaz(kg, ondalik: 1)} kg';
}

/// Kalan süreyi okunur hale getirir: "3 gün", "5 saat", "12 dakika".
String sureYaz(Duration sure) {
  if (sure.inDays >= 365) return '${sure.inDays ~/ 365} yıl';
  if (sure.inDays >= 30) return '${sure.inDays ~/ 30} ay';
  if (sure.inDays >= 1) return '${sure.inDays} gün';
  if (sure.inHours >= 1) return '${sure.inHours} saat';
  return '${sure.inMinutes} dakika';
}

Future<bool> baglantiAc(String adres) async {
  try {
    return await launchUrl(
      Uri.parse(adres),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

Future<bool> telefonAc(String numara) async {
  try {
    return await launchUrl(Uri(scheme: 'tel', path: numara));
  } catch (_) {
    return false;
  }
}
