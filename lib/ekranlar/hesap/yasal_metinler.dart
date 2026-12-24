import 'package:material_ui/material_ui.dart';

// KVKK aydınlatma metni, sağlık verisi rızası ve bunları gösteren pencere.

const kvkkMetni =
    '1. Veri sorumlusu: Yeşil Yaşam, Mobil Uygulama Programlama dersi kapsamında '
    'geliştirilen bireysel bir sürdürülebilirlik ve iyilik takip uygulamasıdır.\n\n'
    '2. İşlenen veriler: Ad, e-posta, cinsiyet, kan grubu, günlük hedefler ile '
    'kendi girdiğiniz geri dönüşüm, kan bağışı, sigarasız gün, su/adım ve '
    'gönüllülük kayıtları yalnızca kendi hesabınıza özel olarak Cloud Firestore '
    'üzerinde saklanır.\n\n'
    '3. Haklarınız: 6698 sayılı KVKK kapsamında dilediğiniz zaman bu ekrandan '
    'aktivite verilerinizi sıfırlayabilir veya hesabınızı tüm verilerinizle '
    'birlikte kalıcı olarak silebilirsiniz.';

const saglikRizaMetni =
    'Sigarasız Yaşam, Kan Bağışı ve Sağlıklı Yaşam modüllerinde paylaştığınız '
    'bırakma tarihi, bağış tarihleri, günlük su ve adım kayıtları kişisel sağlık '
    'verisi niteliğindedir.\n\n'
    'Health Connect bağlanırsa oradan yalnız adım sayısı okunur, hiçbir veri '
    'yazılmaz. İzin telefonun ayarlarından her zaman geri alınabilir.\n\n'
    'Bu veriler yalnızca size özel iyileşme çizelgesi, kan bağışı uygunluk '
    'hatırlatıcısı ve aylık raporunuzu oluşturmak amacıyla saklanır; üçüncü '
    'taraflarla paylaşılmaz.\n\n'
    'Tıbbi uyarı: Uygulama tıbbi tanı veya tedavi yerine geçmez. Kan bağışı '
    'uygunluk kararını Kızılay hekimi verir.';

void yasalMetinAc(
  BuildContext context, {
  required String baslik,
  required String metin,
}) {
  showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(baslik),
      content: SingleChildScrollView(
        child: Text(metin, style: const TextStyle(height: 1.45)),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text('Okudum, kapat'),
        ),
      ],
    ),
  );
}
