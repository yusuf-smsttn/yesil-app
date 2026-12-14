import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_veri;
import 'package:timezone/timezone.dart' as tz;

import 'package:yesil_app/yardimci.dart';

/// Yerel bildirimler:
/// 1. Kan bağışı hatırlatması (bekleme süresi dolduğu gün saat 10.00'da)
/// 2. Günlük adım hedefi, günlük su hedefi ve Yaşam Ormanı seviye atlama
///    bildirimleri (günde / seviyede en fazla bir kez).
class BildirimServisi {
  static const _kanBildirimNo = 1;
  static const _denemeBildirimNo = 2;
  static const _adimBildirimNo = 3;
  static const _suBildirimNo = 4;
  static const _ormanBildirimNo = 5;
  static const _gunlukBildirimNo = 6;

  static const _kanKanali = AndroidNotificationDetails(
    'kan_hatirlatma',
    'Kan bağışı hatırlatması',
    channelDescription: 'Bağışlar arası bekleme süresi dolunca haber verir.',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _hedefKanali = AndroidNotificationDetails(
    'hedef_bildirimleri',
    'Hedef ve kazanım bildirimleri',
    channelDescription:
        'Günlük adım, su hedefi ve Yaşam Ormanı seviye atlama bildirimleri.',
    importance: Importance.high,
    priority: Priority.high,
  );

  final _eklenti = FlutterLocalNotificationsPlugin();
  bool _hazir = false;

  /// Şu an kurulu kan hatırlatmasının zamanı. Aynı zamanı tekrar kurmamak için.
  DateTime? _kurulanZaman;
  bool _ilkAyar = true;
  bool? _gunlukKurulu;

  /// Aynı gün içinde aynı hedef bildirimini tekrarlamamak için.
  String? _adimBildirilenGun;
  String? _suBildirilenGun;

  Future<void> _baslat() async {
    if (_hazir) return;
    tz_veri.initializeTimeZones();
    await _eklenti.initialize(
      settings: const InitializationSettings(
        // android/app/src/main/res/drawable/ic_bildirim.xml (beyaz yaprak)
        android: AndroidInitializationSettings('ic_bildirim'),
      ),
    );
    _hazir = true;
  }

  /// Android 13 ve sonrasında bildirim göstermek için kullanıcı izni gerekir.
  Future<bool> izinIste() async {
    try {
      await _baslat();
      final android = _eklenti.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (hata) {
      debugPrint('Bildirim izni alınamadı: $hata');
      return false;
    }
  }

  /// Hatırlatmayı uygun tarihin saat 10.00'una kurar.
  /// Tarih null ya da geçmişteyse kurulu hatırlatmayı kaldırır.
  Future<void> kanHatirlatmasiAyarla(DateTime? uygunTarih) async {
    DateTime? zaman;
    if (uygunTarih != null) {
      zaman = DateTime(uygunTarih.year, uygunTarih.month, uygunTarih.day, 10);
      if (!zaman.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
        zaman = null;
      }
    }
    if (!_ilkAyar && zaman == _kurulanZaman) return;
    _ilkAyar = false;
    _kurulanZaman = zaman;

    try {
      await _baslat();
      await _eklenti.cancel(id: _kanBildirimNo);
      if (zaman == null) return;
      await _eklenti.zonedSchedule(
        id: _kanBildirimNo,
        title: 'Kan bağışı yapabilirsin',
        body: 'Son bağışından bu yana gereken süre doldu. '
            'Uygunluk kararını Kızılay hekimi verir.',
        scheduledDate: tz.TZDateTime.from(zaman, tz.local),
        notificationDetails: const NotificationDetails(android: _kanKanali),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (hata) {
      debugPrint('Kan hatırlatması kurulamadı: $hata');
    }
  }

  /// Günlük adım hedefine ulaşıldığında günde bir kez bildirim gönderir.
  Future<void> adimHedefiBildir({
    required int adim,
    required double km,
    required double co2Kg,
  }) async {
    final bugun = gunAnahtari(DateTime.now());
    if (_adimBildirilenGun == bugun) return;
    _adimBildirilenGun = bugun;
    await _anlikGoster(
      id: _adimBildirimNo,
      baslik: 'Günlük adım hedefine ulaştın!',
      icerik: 'Bugün ${sayiYaz(adim)} adımı geçtin '
          '(≈ ${sayiYaz(km, ondalik: 1)} km, ${sayiYaz(co2Kg, ondalik: 2)} kg CO2 önlendi).',
    );
  }

  /// Günlük su hedefine ulaşıldığında günde bir kez bildirim gönderir.
  Future<void> suHedefiBildir({required int hedefMl}) async {
    final bugun = gunAnahtari(DateTime.now());
    if (_suBildirilenGun == bugun) return;
    _suBildirilenGun = bugun;
    await _anlikGoster(
      id: _suBildirimNo,
      baslik: 'Günlük su hedefine ulaştın!',
      icerik: 'Bugün ${sayiYaz(hedefMl)} ml su içerek vücuduna iyi baktın.',
    );
  }

  /// Su miktarı hedefin altına düşürülürse tekrar ulaşıldığında bildirim
  /// gidebilmesi için bellek bayrağını temizler.
  void suHedefSifirla() {
    _suBildirilenGun = null;
  }

  /// Yaşam Ormanı yeni bir seviyeye geçtiğinde bildirim gönderir.
  Future<void> seviyeAtladiBildir({
    required int seviyeNo,
    required String seviyeAdi,
  }) async {
    await _anlikGoster(
      id: _ormanBildirimNo,
      baslik: 'Yaşam Ormanın büyüdü!',
      icerik: 'Seviye $seviyeNo: $seviyeAdi aşamasına ulaştın.',
    );
  }

  Future<void> _anlikGoster({
    required int id,
    required String baslik,
    required String icerik,
  }) async {
    try {
      await _baslat();
      await _eklenti.show(
        id: id,
        title: baslik,
        body: icerik,
        notificationDetails: const NotificationDetails(android: _hedefKanali),
      );
    } catch (hata) {
      debugPrint('Bildirim gönderilemedi: $hata');
    }
  }

  /// Sunumda göstermek için hatırlatmanın aynısını hemen gönderir.
  Future<void> denemeGonder() async {
    await izinIste();
    try {
      await _eklenti.show(
        id: _denemeBildirimNo,
        title: 'Kan bağışı yapabilirsin',
        body: 'Bu bir deneme bildirimi. Gerçek hatırlatma bekleme süresi '
            'dolunca gelir.',
        notificationDetails: const NotificationDetails(android: _kanKanali),
      );
    } catch (hata) {
      debugPrint('Deneme bildirimi gönderilemedi: $hata');
    }
  }

  /// Her akşam saat 20.00'da su, adım ve iyilik kaydı için nazik hatırlatma.
  Future<void> gunlukHatirlatmaAyarla(bool acik) async {
    if (_gunlukKurulu == acik) return;
    _gunlukKurulu = acik;

    try {
      await _baslat();
      await _eklenti.cancel(id: _gunlukBildirimNo);
      if (!acik) return;

      final simdi = DateTime.now();
      var hedef = DateTime(simdi.year, simdi.month, simdi.day, 20);
      if (!hedef.isAfter(simdi.add(const Duration(minutes: 1)))) {
        hedef = hedef.add(const Duration(days: 1));
      }

      await _eklenti.zonedSchedule(
        id: _gunlukBildirimNo,
        title: 'Günün özetini ekledin mi?',
        body: 'Bugün içtiğin suyu, adımlarını veya geri dönüşüm teslimini '
            'kaydetmeyi unutma.',
        scheduledDate: tz.TZDateTime.from(hedef, tz.local),
        notificationDetails: const NotificationDetails(android: _hedefKanali),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (hata) {
      debugPrint('Günlük hatırlatma kurulamadı: $hata');
    }
  }

  /// Çıkış yapılınca bu hesabın hatırlatması ve günlük bildirim durumu temizlenir.
  Future<void> hepsiniKaldir() async {
    _kurulanZaman = null;
    _ilkAyar = true;
    _gunlukKurulu = null;
    _adimBildirilenGun = null;
    _suBildirilenGun = null;
    if (!_hazir) return;
    await _eklenti.cancelAll();
  }
}

final bildirimServisi = BildirimServisi();
