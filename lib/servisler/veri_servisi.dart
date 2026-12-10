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
class VeriDeposu extends ChangeNotifier {
  String? _uid;
  final List<StreamSubscription<Object?>> _abonelikler = [];

  Kullanici? kullanici;
  bool kullaniciYuklendi = false;
  List<Kayit> kayitlar = [];
  SigaraAyar? sigara;
  Map<String, Gunluk> gunlukler = {};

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
      notifyListeners();
    }));

    _abonelikler.add(_sigaraBelgesi.snapshots().listen((belge) {
      final d = belge.data();
      sigara = d == null ? null : SigaraAyar.haritadan(d);
      notifyListeners();
    }));

    _abonelikler.add(_gunlukKoleksiyonu.snapshots().listen((sorgu) {
      gunlukler = {
        for (final b in sorgu.docs) b.id: Gunluk.haritadan(b.data()),
      };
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
    // tema burada sıfırlanmıyor: durdur() ekran kapanırken çağrılıyor ve o
    // sırada temayı değiştirmek Flutter'da hataya yol açar. Giriş ekranı son
    // seçilen görünümde kalır.
  }

  // ---------------------------------------------------------------- okuma

  List<Kayit> modulKayitlari(String modulId) =>
      kayitlar.where((k) => k.modul == modulId).toList();

  Gunluk gunluk(DateTime gun) => gunlukler[gunAnahtari(gun)] ?? const Gunluk();

  Gunluk get bugun => gunluk(DateTime.now());

  // ---------------------------------------------------------------- yazma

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

  /// Kullanıcının kimlik ve hedeflerini korur; tüm kayıt, günlük ve sigara
  /// verilerini siler.
  Future<void> verileriSifirla() async {
    if (_uid == null) return;
    final kayitSorgu = await _kayitKoleksiyonu.get();
    for (final b in kayitSorgu.docs) {
      await b.reference.delete();
    }
    final gunlukSorgu = await _gunlukKoleksiyonu.get();
    for (final b in gunlukSorgu.docs) {
      await b.reference.delete();
    }
    await _sigaraBelgesi.delete();
  }

  /// Hesap silinirken kullanicilar/{uid} belgesini de kaldırır.
  Future<void> kullaniciBelgesiniSil() async {
    if (_uid == null) return;
    await verileriSifirla();
    await _kullaniciBelgesi.delete();
  }
}

/// Uygulamanın tek veri deposu. Bütün ekranlar bunu kullanır.
final veri = VeriDeposu();
