import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'ekranlar/ana/iskelet.dart';
import 'ekranlar/giris/giris.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'tema.dart';

// Uygulamanın başladığı yer. async: içinde await ile beklenen işler var
// (Firebase'in açılması gibi). Future<void>: bitince geriye değer dönmüyor.
Future<void> main() async {
  // Firebase'i başlatmadan önce Flutter motorunun hazır olması gerekiyor.
  WidgetsFlutterBinding.ensureInitialized();

  // Proje bilgileri android/app/google-services.json dosyasından okunuyor.
  await Firebase.initializeApp();

  // Tarihler Türkçe yazılsın: "10 Aralık 2026, Perşembe"
  await initializeDateFormatting('tr_TR');
  Intl.defaultLocale = 'tr_TR';

  runApp(const YesilApp());
}

/// Uygulamanın kökü. StatelessWidget: kendi içinde değişen bir durumu yok.
/// Temanın değişmesini dışarıdaki veri.tema değeri sağlıyor.
class YesilApp extends StatelessWidget {
  const YesilApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Görünüm seçimi (telefona göre, açık, koyu) değişince tema da değişir.
    return ValueListenableBuilder<String>(
      valueListenable: veri.tema,
      builder: (context, secim, _) => MaterialApp(
        title: 'Yeşil Yaşam',
        debugShowCheckedModeBanner: false,
        theme: acikTema,
        darkTheme: koyuTema,
        themeMode: temaModu(secim),
        // Takvim gibi hazır pencerelerin yazıları da Türkçe olsun.
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Telefonda yazı boyutu çok büyütülürse kartlar taşmasın diye
        // büyütme 1,3 katla sınırlı.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: const OturumKapisi(),
      ),
    );
  }
}

/// Kullanıcının giriş yapıp yapmadığını dinler.
/// Giriş yapılmışsa uygulamanın kendisini, yapılmamışsa giriş ekranını gösterir.
/// Giriş ya da çıkış olduğunda ekran kendiliğinden değişir.
class OturumKapisi extends StatelessWidget {
  const OturumKapisi({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder: Firebase'den gelen "giriş durumu" akışını dinler.
    // Akışa yeni değer geldikçe builder yeniden çalışır. User? soru işaretli
    // çünkü giriş yoksa değer null.
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final kullanici = snapshot.data;
        if (kullanici != null) {
          // Her kullanıcı için ayrı bir kabuk: çıkış yapınca veriler temizlenir.
          return UygulamaKabugu(
            key: ValueKey(kullanici.uid),
            uid: kullanici.uid,
          );
        }
        return const GirisEkrani();
      },
    );
  }
}
