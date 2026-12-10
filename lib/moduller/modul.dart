import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';

/// Uygulamanın üç değeri. Kategoriler sekmesindeki filtre buna bakar.
enum Deger { kendine, dogaya, topluma }

extension DegerAdi on Deger {
  String get ad => switch (this) {
        Deger.kendine => 'Kendine',
        Deger.dogaya => 'Doğaya',
        Deger.topluma => 'Topluma',
      };
}

/// Odak kartındaki tek bir sayı ve açıklaması.
class Ozet {
  final String deger;
  final String etiket;
  const Ozet(this.deger, this.etiket);
}

/// Bütün modüllerin türediği soyut sınıf.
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

  /// Bir kaydın Yaşam Ormanı puanı. Kayıt eklenirken hesaplanıp saklanır.
  int puan(Kayit kayit) => 0;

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
