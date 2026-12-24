# Yeşil Yaşam ve İyilik Takip Uygulaması

Beykent Üniversitesi, Mobil Uygulama Programlama dersi bireysel projesi.
Flutter ve Dart ile yazıldı, Android için hazırlandı. Veriler Firebase
üzerinde, her kullanıcının kendi hesabında saklanır.

## Modüller

| Modül | İçerik |
| --- | --- |
| Sigarasız Yaşam | Sigarasız gün sayacı, biriken para, iyileşme çizelgesi, 3 dakikalık nefes ekranı |
| Sağlıklı Yaşam ve Ulaşım | Adım sensörü, Health Connect, su takibi, ulaşımda önlenen CO2 |
| Geri Dönüşüm | Teslim kaydı, CO2 hesabı, QR ile teslim noktası, depozito iadesi (DOA) |
| Kan Bağışı | Sonraki uygun tarih, hatırlatma bildirimi, bağış geçmişi |
| Eşya Bağışı | Bağış kaydı ve sayaçlar |
| Gönüllülük | Çalışma ve saat kaydı |

Kayıtlardan gelen puanlar 20 seviyeli Yaşam Ormanı'nı büyütür. Her seviyede
resme yeni bir öge eklenir, mevsim ve gün ışığı telefonun saatine göre
değişir. Orman tamamlanınca koruya dikilir ve yeni bir tohumla başlanır.

## Kurulum

APK dosyası [Releases](https://github.com/yusuf-smsttn/yesil-app/releases)
sayfasında. Android 8.0 ve üstünde çalışır.

Kaynak koddan çalıştırmak için Flutter 3.50 ve üstü gerekir:

```
flutter pub get
flutter run
```

Testler: `flutter test`

`main` dalına gönderilen her değişiklikte GitHub Actions kodu denetler,
testleri çalıştırır ve APK'yı derler. `pubspec.yaml` içindeki sürüm numarası
artmışsa APK yeni sürüm olarak yayımlanır.

## Klasörler

- `lib/modeller`: Firestore belgelerinin sınıfları (Kayit, Gunluk, Kullanici)
- `lib/moduller`: altı modül, hepsi `Modul` soyut sınıfından türer
- `lib/servisler`: veri, giriş, bildirim, adım sensörü ve Health Connect
- `lib/ekranlar`: giriş, ana sekmeler, hesap ve PDF rapor ekranları
- `lib/widgetlar`: ortak kartlar ve çizimler (orman, bardak)
- `lib/katsayilar.dart`: hesaplarda kullanılan sabitler ve kaynakları
- `test`: hesap ve ekran testleri

## Kaynaklar

Katsayılar ve sağlık bilgileri uygulamada Hesabım > Kaynaklarımız sayfasında
bağlantılarıyla listelenir: WHO, EPA WARM, DESNZ, Türk Kızılay, HSE ve
diğerleri. Uygulama tıbbi tanı ya da tedavi yerine geçmez.
