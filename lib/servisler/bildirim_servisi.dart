import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_veri;
import 'package:timezone/timezone.dart' as tz;

/// Kan bağışı hatırlatma bildirimi.
///
/// Son bağıştan sonraki bekleme süresi (erkekte 90, kadında 120 gün) dolunca
/// o günün saat 10.00'unda telefona bildirim gelir. Bildirim telefonun
/// alarm sistemine kurulduğu için uygulama kapalıyken de çalışır.
class BildirimServisi {
  static const _kanBildirimNo = 1;
  static const _denemeBildirimNo = 2;

  static const _kanKanali = AndroidNotificationDetails(
    'kan_hatirlatma',
    'Kan bağışı hatırlatması',
    channelDescription: 'Bağışlar arası bekleme süresi dolunca haber verir.',
    importance: Importance.high,
    priority: Priority.high,
  );

  final _eklenti = FlutterLocalNotificationsPlugin();
  bool _hazir = false;

  /// Şu an kurulu hatırlatmanın zamanı. Aynı zamanı tekrar kurmamak için.
  DateTime? _kurulanZaman;
  bool _ilkAyar = true;

  Future<void> _baslat() async {
    if (_hazir) return;
    tz_veri.initializeTimeZones();
    await _eklenti.initialize(
      settings: InitializationSettings(
        // android/app/src/main/res/drawable/ic_bildirim.xml (beyaz yaprak)
        android: const AndroidInitializationSettings('ic_bildirim'),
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
        // tz.local, initializeTimeZones sonrasında UTC'dir. Cihaz saatiyle
        // hesaplanan an aynı kalır, yalnızca UTC olarak ifade edilir.
        scheduledDate: tz.TZDateTime.from(zaman, tz.local),
        notificationDetails: const NotificationDetails(android: _kanKanali),
        // Tam dakikasında olması gerekmiyor. Bu kip ek izin istemez.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (hata) {
      debugPrint('Kan hatırlatması kurulamadı: $hata');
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

  /// Çıkış yapılınca bu hesabın hatırlatması kaldırılır.
  Future<void> hepsiniKaldir() async {
    _kurulanZaman = null;
    _ilkAyar = true;
    if (!_hazir) return;
    await _eklenti.cancelAll();
  }
}

final bildirimServisi = BildirimServisi();
