import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:yesil_app/modeller/gunluk.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/modeller/kullanici.dart';
import 'package:yesil_app/modeller/sigara_ayar.dart';
import 'package:yesil_app/yardimci.dart';

/// Kullanıcının bütün verisini Firestore'dan canlı dinler ve ekranlara dağıtır.
///
/// Ekranlar ListenableBuilder ile bu nesneyi dinler. Firestore'da bir şey
/// değişince notifyListeners çağrılır ve ekranlar kendiliğinden yenilenir.
/// Yazma işlemleri beklenmez: Firestore önce telefondaki önbelleğe yazar,
/// internet gelince sunucuya gönderir. Böylece çevrimdışı da kayıt eklenebilir.
///
/// Derste setState küçük projeler için anlatıldı, büyük projede provider
/// önerildi. ChangeNotifier, provider paketinin de kullandığı Flutter sınıfı.
/// Burada paket eklemeden doğrudan kullanılıyor: veri değişince
/// notifyListeners() çağrılıyor, onu dinleyen bütün ekranlar yenileniyor.
class VeriDeposu extends ChangeNotifier {
  String? _uid;
  final List<StreamSubscription<Object?>> _abonelikler = [];

  Kullanici? kullanici;
  bool kullaniciYuklendi = false;
  List<Kayit> kayitlar = [];
  SigaraAyar? sigara;
  Map<String, Gunluk> gunlukler = {};

  /// gunluk, kayitlar ve sigara akışları Firestore'dan en az bir kez geldi mi?
  bool gunlukYuklendi = false;
  bool kayitlarYuklendi = false;
  bool sigaraYuklendi = false;

  /// Dört akış da en az bir kez yüklendiyse true. Açılış sırasında eksik
  /// veriyle yanlış seviye atlama bildirimi gitmesini önler.
  bool get hepsiYuklendi =>
      kullaniciYuklendi &&
      kayitlarYuklendi &&
      sigaraYuklendi &&
      gunlukYuklendi;

  /// Sensörden gelen anlık adım. Firestore'a 20 adımda bir yazılıyor, ekran
  /// ise bu değeri gösteriyor. Böylece ekrandaki sayı her adımda artıyor.
  int? canliAdim;
  String? _canliAdimGunu;

  /// Her adımda haber veren küçük dinleyici. Adım sayısını gösteren birkaç
  /// yazı bunu dinler. Böylece yürürken bütün ekranlar değil, yalnız o
  /// yazılar yeniden çizilir.
  final adimDinleyici = ValueNotifier<int>(0);

  /// Hesabım > Görünüm seçimi. main.dart bunu dinleyip temayı değiştirir.
  final tema = ValueNotifier<String>('sistem');

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _kullaniciBelgesi =>
      _db.collection('kullanicilar').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _kayitKoleksiyonu =>
      _kullaniciBelgesi.collection('kayitlar');

  DocumentReference<Map<String, dynamic>> get _sigaraBelgesi =>
      _kullaniciBelgesi.collection('sigara').doc('ayar');

  CollectionReference<Map<String, dynamic>> get _gunlukKoleksiyonu =>
      _kullaniciBelgesi.collection('gunluk');

  /// Giriş yapılınca çağrılır, dört kaynağı dinlemeye başlar.
  /// snapshots().listen(...): Firestore'daki belge ya da koleksiyon her
  /// değiştiğinde süslü parantezin içi yeniden çalışır. Gelen veri model
  /// nesnesine (Kullanici, Kayit...) çevrilip bu sınıfın alanlarına yazılır.
  void baslat(String uid) {
    if (_uid == uid) return;
    durdur();
    _uid = uid;

    _abonelikler.add(_kullaniciBelgesi.snapshots().listen((belge) {
      kullanici = Kullanici.haritadan(belge.data() ?? <String, dynamic>{});
      kullaniciYuklendi = true;
      tema.value = kullanici!.tema;
      notifyListeners();
    }));

    _abonelikler.add(_kayitKoleksiyonu
        .orderBy('tarih', descending: true)
        .snapshots()
        .listen((sorgu) {
      kayitlar = sorgu.docs.map(Kayit.belgeden).toList();
      if (!sorgu.metadata.isFromCache || sorgu.docs.isNotEmpty) {
        kayitlarYuklendi = true;
      }
      notifyListeners();
    }));

    _abonelikler.add(_sigaraBelgesi.snapshots().listen((belge) {
      final d = belge.data();
      sigara = d == null ? null : SigaraAyar.haritadan(d);
      if (!belge.metadata.isFromCache || belge.exists) {
        sigaraYuklendi = true;
      }
      notifyListeners();
    }));

    _abonelikler.add(_gunlukKoleksiyonu.snapshots().listen((sorgu) {
      final yeni = <String, Gunluk>{};
      for (final b in sorgu.docs) {
        yeni[b.id] = Gunluk.haritadan(b.data()); // anahtar: '2026-12-10'
      }
      gunlukler = yeni;
      // Telefonda henüz hiç veri yokken gelen boş önbellek sayılmaz,
      // sunucudan gerçek veri gelmesi beklenir.
      if (!sorgu.metadata.isFromCache || sorgu.docs.isNotEmpty) {
        gunlukYuklendi = true;
      }
      notifyListeners();
    }));
  }

  /// Çıkış yapılınca dinlemeyi bırakır ve bellekteki veriyi temizler.
  void durdur() {
    for (final a in _abonelikler) {
      a.cancel();
    }
    _abonelikler.clear();
    _uid = null;
    kullanici = null;
    kullaniciYuklendi = false;
    kayitlar = [];
    sigara = null;
    gunlukler = {};
    gunlukYuklendi = false;
    kayitlarYuklendi = false;
    sigaraYuklendi = false;
    canliAdim = null;
    _canliAdimGunu = null;
    // tema burada sıfırlanmıyor: durdur() ekran kapanırken çağrılıyor ve o
    // sırada temayı değiştirmek Flutter'da hataya yol açar. Giriş ekranı son
    // seçilen görünümde kalır.
  }

  // ---------------------------------------------------------------- okuma

  List<Kayit> modulKayitlari(String modulId) =>
      kayitlar.where((k) => k.modul == modulId).toList();

  /// Aynı modülde aynı güne girilmiş diğer kayıtlar. Günlük puan sınırları
  /// buna göre hesaplanır. Düzenlenen kaydın kendisi listeye girmez.
  List<Kayit> ayniGunKayitlari(Kayit kayit) {
    return kayitlar.where((k) {
      final kendisi = kayit.id != null && k.id == kayit.id;
      return !kendisi &&
          k.modul == kayit.modul &&
          gunFarki(k.tarih, kayit.tarih) == 0;
    }).toList();
  }

  /// Verilen kayıtların toplam puanı.
  static int puanToplami(Iterable<Kayit> liste) {
    var toplam = 0;
    for (final k in liste) {
      toplam += k.puan;
    }
    return toplam;
  }

  Gunluk gunluk(DateTime gun) => gunlukler[gunAnahtari(gun)] ?? const Gunluk();

  /// Bugünün değerleri. Sensörden bugüne ait anlık adım geldiyse adım olarak
  /// Firestore'daki biraz geride kalan değer yerine o kullanılır.
  Gunluk get bugun {
    final simdi = DateTime.now();
    final g = gunluk(simdi);
    if (canliAdim == null || _canliAdimGunu != gunAnahtari(simdi)) return g;
    return Gunluk(
      adim: canliAdim!,
      adimBaslangic: g.adimBaslangic,
      adimSonSensor: g.adimSonSensor,
      suMl: g.suMl,
      yuruyusKm: g.yuruyusKm,
      bisikletKm: g.bisikletKm,
      toplutasimaKm: g.toplutasimaKm,
      adimHedefBildirildi: g.adimHedefBildirildi,
      suHedefBildirildi: g.suHedefBildirildi,
    );
  }

  /// Adım servisi her sensör okumasında çağırır.
  void canliAdimGuncelle(int adim) {
    canliAdim = adim;
    _canliAdimGunu = gunAnahtari(DateTime.now());
    adimDinleyici.value = adim;
  }

  // ---------------------------------------------------------------- yazma

  /// Bütün yazmalar buradan geçer. Firestore işlemi bir Future döndürür ama
  /// burada beklenmez (await yok): Firestore önce telefondaki önbelleğe yazar,
  /// ekran hemen güncellenir. Hata olursa yalnızca konsola yazılır.
  void _yaz(Future<Object?> islem) {
    islem.then<void>(
      (_) {},
      onError: (Object hata) {
        debugPrint('Firestore yazma hatası: $hata');
      },
    );
  }

  void kullaniciGuncelle(Map<String, dynamic> alanlar) {
    _yaz(_kullaniciBelgesi.set(alanlar, SetOptions(merge: true)));
  }

  void kayitEkle(Kayit kayit) {
    _yaz(_kayitKoleksiyonu.add(kayit.haritaya()));
  }

  /// Var olan kaydın üzerine yazar. Düzenlemede ve silmeyi geri alırken
  /// kullanılır: silinen kayıt aynı id ile yeniden yazılır.
  void kayitYaz(Kayit kayit) {
    _yaz(_kayitKoleksiyonu.doc(kayit.id).set(kayit.haritaya()));
  }

  void kayitSil(String id) {
    _yaz(_kayitKoleksiyonu.doc(id).delete());
  }

  void sigaraKaydet(SigaraAyar ayar) {
    _yaz(_sigaraBelgesi.set(ayar.haritaya()));
  }

  void sigaraGuncelle(Map<String, dynamic> alanlar) {
    _yaz(_sigaraBelgesi.set(alanlar, SetOptions(merge: true)));
  }

  void gunlukGuncelle(DateTime gun, Map<String, dynamic> alanlar) {
    _yaz(_gunlukKoleksiyonu
        .doc(gunAnahtari(gun))
        .set(alanlar, SetOptions(merge: true)));
  }

  // ------------------------------------------------------------ silme

  /// Silinecek belgeleri tek bir "toplu yazma"da (batch) toplar: kayıtlar,
  /// günlük değerler ve sigara ayarı. Bellekteki listeler zaten Firestore'un
  /// kopyası olduğu için önce okuma yapmaya gerek yok.
  WriteBatch _silmeListesi() {
    final toplu = _db.batch();
    for (final k in kayitlar) {
      toplu.delete(_kayitKoleksiyonu.doc(k.id));
    }
    for (final gun in gunlukler.keys) {
      toplu.delete(_gunlukKoleksiyonu.doc(gun));
    }
    toplu.delete(_sigaraBelgesi);
    return toplu;
  }

  /// Hesabım > Verileri sıfırla. Profil ve hedefler kalır, aktivite verileri
  /// silinir. Diğer yazmalar gibi beklenmez: önce telefondan silinir, internet
  /// gelince sunucuya gider. Bu yüzden internetsiz de takılmaz.
  void verileriSifirla() {
    if (_uid == null) return;
    _yaz(_silmeListesi().commit());
    canliAdim = null;
    _canliAdimGunu = null;
    adimDinleyici.value = 0;
  }

  /// Hesap silinirken çağrılır: aktivite verileriyle birlikte kullanıcı
  /// belgesini de siler. Burada sunucunun onayı beklenir (await), çünkü hesap
  /// silindikten sonra güvenlik kuralları bu belgelere dokunmaya izin vermez.
  Future<void> kullaniciBelgesiniSil() async {
    if (_uid == null) return;
    final toplu = _silmeListesi();
    toplu.delete(_kullaniciBelgesi);
    await toplu.commit();
  }
}

/// Uygulamanın tek veri deposu. Bütün ekranlar bunu kullanır.
final veri = VeriDeposu();
