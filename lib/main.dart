import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'ekranlar/ana/ana_sayfa.dart';
import 'ekranlar/giris/giris.dart';
import 'tema.dart';

Future<void> main() async {
  // Firebase'i başlatmadan önce Flutter motorunun hazır olması gerekiyor.
  WidgetsFlutterBinding.ensureInitialized();

  // Proje bilgileri android/app/google-services.json dosyasından okunuyor.
  await Firebase.initializeApp();

  runApp(const YesilApp());
}

class YesilApp extends StatelessWidget {
  const YesilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yeşil Yaşam',
      debugShowCheckedModeBanner: false,
      theme: acikTema,
      home: const OturumKapisi(),
    );
  }
}

/// Kullanıcının giriş yapıp yapmadığını dinler.
/// Giriş yapılmışsa ana sayfayı, yapılmamışsa giriş ekranını gösterir.
/// Giriş ya da çıkış olduğunda ekran kendiliğinden değişir.
class OturumKapisi extends StatelessWidget {
  const OturumKapisi({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const AnaSayfa();
        }
        return const GirisEkrani();
      },
    );
  }
}
