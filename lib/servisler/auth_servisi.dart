import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';

/// Giriş, kayıt, şifre sıfırlama ve çıkış işlemleri.
/// Ekranlar Firebase'e doğrudan değil, bu sınıf üzerinden ulaşıyor.
class AuthServisi {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Şu an giriş yapmış kullanıcı. Giriş yoksa null.
  User? get kullanici => _auth.currentUser;

  /// Firebase'e e-posta ve şifreyle giriş. Hata olursa (yanlış şifre gibi)
  /// FirebaseAuthException fırlar; ekran bunu try/catch ile yakalayıp
  /// hataMesaji ile Türkçe gösterir.
  Future<void> girisYap(String eposta, String sifre) async {
    await _auth.signInWithEmailAndPassword(
      email: eposta.trim(),
      password: sifre,
    );
  }

  /// Yeni hesap açar ve Firestore'da kullanicilar/{uid} belgesini oluşturur.
  Future<void> kayitOl(String ad, String eposta, String sifre) async {
    final sonuc = await _auth.createUserWithEmailAndPassword(
      email: eposta.trim(),
      password: sifre,
    );
    final yeniKullanici = sonuc.user!;
    await yeniKullanici.updateDisplayName(ad.trim());

    await _db.collection('kullanicilar').doc(yeniKullanici.uid).set({
      'ad': ad.trim(),
      'eposta': eposta.trim(),
      'olusturma': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Şifre yenileme bağlantısını postayla gönderir. Posta Türkçe gelsin diye
  /// önce dil ayarlanır.
  Future<void> sifreSifirla(String eposta) async {
    await _auth.setLanguageCode('tr');
    await _auth.sendPasswordResetEmail(email: eposta.trim());
  }

  Future<void> cikisYap() => _auth.signOut();

  /// Hesabı ve bütün verileri kalıcı olarak siler.
  /// Firebase, hesap silmeden önce şifrenin yeniden girilmesini isteyebilir.
  /// Bu yüzden önce şifre doğrulanır; şifre yanlışsa hata fırlar ve hiçbir
  /// şey silinmez. Sıra önemli: önce veriler, en son giriş hesabı.
  Future<void> hesabiSil(String sifre) async {
    final mevcut = _auth.currentUser;
    if (mevcut == null || mevcut.email == null) return;
    final kimlik = EmailAuthProvider.credential(
      email: mevcut.email!,
      password: sifre,
    );
    await mevcut.reauthenticateWithCredential(kimlik);
    await veri.kullaniciBelgesiniSil();
    await mevcut.delete();
  }

  /// Formlardaki e-posta kutusunun kontrolü.
  static String? epostaKontrol(String? deger) {
    final metin = deger?.trim() ?? '';
    if (metin.isEmpty) return 'E-posta adresini yaz.';
    if (!metin.contains('@') || !metin.contains('.')) {
      return 'Geçerli bir e-posta adresi yaz.';
    }
    return null;
  }

  /// Firebase'in İngilizce hata kodlarını Türkçe mesaja çevirir.
  static String hataMesaji(Object hata) {
    if (hata is FirebaseAuthException) {
      switch (hata.code) {
        case 'invalid-email':
          return 'E-posta adresi geçerli değil.';
        case 'user-disabled':
          return 'Bu hesap kapatılmış.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'E-posta ya da şifre yanlış.';
        case 'email-already-in-use':
          return 'Bu e-postayla açılmış bir hesap zaten var.';
        case 'weak-password':
          return 'Şifre en az 6 karakter olmalı.';
        case 'too-many-requests':
          return 'Çok fazla deneme yapıldı. Biraz sonra tekrar dene.';
        case 'network-request-failed':
          return 'İnternet bağlantısı yok.';
        case 'requires-recent-login':
          return 'Güvenlik için çıkış yapıp tekrar giriş yaptıktan sonra '
              'hesabını silebilirsin.';
        case 'missing-password':
          return 'Şifreni yaz.';
      }
    }
    return 'Bir hata oluştu. Tekrar dene.';
  }
}
