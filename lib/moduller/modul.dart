import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';

/// Uygulamanın üç değeri. Her modül bunlardan birine ait, Kategoriler
/// sekmesindeki filtre de buna bakar.
/// Bu bir enum: değerleri sabit ve sınırlı bir liste. Her değerin ekranda
/// görünen adı var; ad, enum'un yapıcı metoduyla veriliyor.
enum Deger {
  kendine('Kendine'),
  dogaya('Doğaya'),
  topluma('Topluma');

  final String ad;
  const Deger(this.ad);
}

/// Odak kartındaki tek bir sayı ve açıklaması.
class Ozet {
  final String deger;
  final String etiket;
  const Ozet(this.deger, this.etiket);
}

/// Bütün modüllerin türediği soyut sınıf (abstract class).
/// Soyut sınıftan doğrudan nesne oluşturulamaz, yalnız ondan türetilir.
/// Gövdesi olmayan metotlar (sayfa(), ozet() gibi) her alt sınıfta mutlaka
/// yazılmalı. Gövdesi olanlar (puan() gibi) isteğe göre ezilebilir.
/// Örnek alt sınıf: KanModulu extends Modul (moduller/kan/kan_modulu.dart).
///
/// Ana sayfa, Kategoriler ve + düğmesi modülleri tek bir listeden
/// (tumModuller) okur ve hepsine bu ortak arayüzle ulaşır. Yeni bir modül
/// eklemek için bu sınıftan türeyen bir sınıf yazmak yeterli.
abstract class Modul {
  const Modul();

  String get id;
  String get baslik;
  String get aciklama;
  Deger get deger;
  IconData get ikon;
  Color get renk;

  /// Modülün kendi ekranı.
  Widget sayfa();

  /// + düğmesinden açılan hızlı kayıt ekranı.
  Widget kayitFormu();

  /// Var olan bir kaydı düzenleme ekranı. Kayıt tutmayan modüllerde (sigara,
  /// sağlık) null döner.
  Widget? duzenlemeFormu(Kayit kayit) => null;

  /// Bir kaydın Yaşam Ormanı puanı. Kayıt eklenirken hesaplanıp saklanır.
  /// v: günlük sınırı olan modüller o günün diğer kayıtlarına bakar.
  int puan(Kayit kayit, VeriDeposu v) => 0;

  /// Kayıt dışındaki verilerden gelen puan (sigarasız günler, su, km).
  int ekPuan(VeriDeposu v) => 0;

  /// Odak kartındaki üç sayı.
  List<Ozet> ozet(VeriDeposu v);

  /// Ana sayfadaki küçük kartın tek satırlık özeti.
  String kisaOzet(VeriDeposu v);

  /// Odak kartındaki hedef çubuğu (0 ile 1 arası) ve açıklaması.
  double hedefIlerleme(VeriDeposu v) => 0;
  String hedefMetni(VeriDeposu v) => '';

  /// Son kayıtlar listesinde gösterilen cümle.
  String kayitAciklamasi(Kayit kayit) => baslik;
}
