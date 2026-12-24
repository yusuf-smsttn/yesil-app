import 'dart:convert';

import 'package:http/http.dart' as http;

/// GitHub'daki son sürümün numarası, sayfası ve yenilik notları.
class Surum {
  final String no;
  final String sayfa;
  final String notlar;

  const Surum({required this.no, required this.sayfa, this.notlar = ''});

  /// GitHub'ın gönderdiği veriden Surum nesnesi oluşturur. Etiket "v1.1.0"
  /// biçiminde geliyor, baştaki v atılır.
  factory Surum.haritadan(Map<String, dynamic> d) {
    final etiket = d['tag_name'] as String? ?? '';
    return Surum(
      no: etiket.startsWith('v') ? etiket.substring(1) : etiket,
      sayfa: d['html_url'] as String? ?? surumlerSayfasi,
      notlar: d['body'] as String? ?? '',
    );
  }
}

/// APK dosyalarının yayımlandığı sayfa.
const surumlerSayfasi =
    'https://github.com/yusuf-smsttn/yesil-app/releases/latest';

/// Aynı bilginin uygulamaların okuyabileceği (JSON) hali.
const _apiAdresi =
    'https://api.github.com/repos/yusuf-smsttn/yesil-app/releases/latest';

/// Son yayımlanan sürümü internetten getirir. İnternet yoksa ya da GitHub
/// cevap vermezse hata fırlatır, ekran bunu kullanıcıya söyler.
Future<Surum> sonSurumuGetir() async {
  final cevap = await http
      .get(Uri.parse(_apiAdresi))
      .timeout(const Duration(seconds: 10));
  if (cevap.statusCode != 200) {
    throw Exception('GitHub cevabı: ${cevap.statusCode}');
  }
  final bilgi = jsonDecode(utf8.decode(cevap.bodyBytes));
  return Surum.haritadan(bilgi as Map<String, dynamic>);
}

/// [aday], [mevcut] sürümden yeni mi? Metin olarak karşılaştırılsa 1.10.0,
/// 1.9.0'dan küçük çıkardı. Bu yüzden parçalar sayı olarak karşılaştırılır.
bool surumDahaYeni(String aday, String mevcut) {
  final a = _parcala(aday);
  final m = _parcala(mevcut);
  for (var i = 0; i < 3; i++) {
    if (a[i] != m[i]) return a[i] > m[i];
  }
  return false;
}

/// "1.2" -> [1, 2, 0]. Okunamayan parça 0 sayılır.
List<int> _parcala(String surum) {
  final parcalar = surum.split('.');
  return [
    for (var i = 0; i < 3; i++)
      i < parcalar.length ? int.tryParse(parcalar[i]) ?? 0 : 0,
  ];
}
