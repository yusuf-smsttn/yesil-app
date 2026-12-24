import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/gonullu/gonullu_modulu.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
import 'package:yesil_app/moduller/sigara/sigara_modulu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';

/// Uygulamadaki altı modül. Sıralama Kategoriler ekranındaki sıradır.
const List<Modul> tumModuller = [
  SigaraModulu(),
  SaglikModulu(),
  GeriDonusumModulu(),
  EsyaModulu(),
  KanModulu(),
  GonulluModulu(),
];

Modul modulBul(String id) => tumModuller.firstWhere(
      (m) => m.id == id,
      orElse: () => tumModuller.first,
    );

/// Yaşam Ormanı puanı: kayıtların puanı + modüllerin ek puanı.
int toplamPuan(VeriDeposu v) {
  var toplam = 0;
  for (final k in v.kayitlar) {
    toplam += k.puan;
  }
  for (final m in tumModuller) {
    toplam += m.ekPuan(v);
  }
  return toplam;
}

/// Kazanımlar > "Nasıl puan alırım?" penceresindeki satırlar.
const puanKurallari = <String>[
  'Kan bağışı: 10 puan',
  'Gönüllülük: kayıt başına 5 puan, günde en fazla '
      '${GonulluModulu.gunlukSinir} kayıt',
  'Geri dönüşüm: teslim başına 3 puan. Elle girişte günde en fazla '
      '${GeriDonusumModulu.gunlukElleSinir} teslim, QR ile sınır yok',
  'Eşya bağışı: eşya başına 3 puan, günde en fazla '
      '${EsyaModulu.gunlukSinir} eşya',
  'Sigarasız geçen her gün ve atlatılan her kriz: 1 puan',
  'Su: günlük hedefe kadar her 500 ml için 1 puan',
  'Yürüyüş ve bisiklet: her kilometre için 1 puan',
];

// ---------------------------------------------------------------------------
// Yaşam Ormanı seviyeleri
// ---------------------------------------------------------------------------

/// Ormanın bir seviyesi. yenilik: bu seviyede resme eklenen şey.
class Seviye {
  final int no;
  final String ad;

  /// Bu seviyeye geçmek için gereken puan.
  final int esik;
  final String yenilik;
  const Seviye(this.no, this.ad, this.esik, this.yenilik);
}

/// 20 seviye. Eşikler 10, 15, 20, 25... diye artan aralıklarla büyür:
/// başta sık, sonra daha seyrek seviye atlanır.
const seviyeler = <Seviye>[
  Seviye(1, 'Tohum', 0, 'Toprağa bir tohum düştü'),
  Seviye(2, 'Filiz', 10, 'Tohum filizlendi'),
  Seviye(3, 'Fide', 25, 'Dört yapraklı fide ve ilk çimenler'),
  Seviye(4, 'Fidan', 45, 'Gövde ve ilk dallar'),
  Seviye(5, 'Genç ağaç', 70, 'Mantarlar'),
  Seviye(6, 'Çiçekli çayır', 100, 'Kır çiçekleri'),
  Seviye(7, 'Kelebekli çayır', 135, 'Bir kelebek (gece ateş böcekleri)'),
  Seviye(8, 'Taşlı bahçe', 175, 'Taşlar ve bir çalı'),
  Seviye(9, 'Kuşların uğrağı', 220, 'Gökyüzünde kuşlar'),
  Seviye(10, 'Yuvalı ağaç', 270, 'Dalda bir kuş yuvası'),
  Seviye(11, 'Çam komşusu', 325, 'Bir çam ağacı'),
  Seviye(12, 'Gölet kıyısı', 385, 'Gölet, sazlar ve ikinci kelebek'),
  Seviye(13, 'Ördekli gölet', 450, 'Gölette bir ördek'),
  Seviye(14, 'Meyveli ağaç', 520, 'Elmalar ve uzakta koru ağaçları'),
  Seviye(15, 'Sincabın evi', 595, 'Gövdede bir sincap'),
  Seviye(16, 'Patikalı koru', 675, 'Patika ve bir bank'),
  Seviye(17, 'Karma orman', 760, 'Huş ağacı ve ikinci çam'),
  Seviye(18, 'Arıların ormanı', 850, 'Arı kovanı ve arılar'),
  Seviye(19, 'Geyikli vadi', 945, 'Ağaçların arasında bir geyik'),
  Seviye(20, 'Yaşam Ormanı', 1045, 'Gökkuşağı (gece kayan yıldız)'),
];

/// Bir ormanı bitirmek için gereken puan. Bitince orman uzaktaki koruya
/// dikilir ve yeni bir tohumla baştan başlanır.
const ormanPuani = 1150;

/// Kaç orman tamamlandı? ~/ tam sayı bölmesi: 2400 ~/ 1150 = 2
int tamamlananOrman(int puan) => puan ~/ ormanPuani;

/// Şu anki ormanda biriken puan. % bölümden kalan: 2400 % 1150 = 100
int ormandakiPuan(int puan) => puan % ormanPuani;

Seviye seviyeBul(int puan) {
  final buOrman = ormandakiPuan(puan);
  return seviyeler.lastWhere((s) => buOrman >= s.esik);
}

Seviye? sonrakiSeviye(Seviye s) =>
    s.no < seviyeler.length ? seviyeler[s.no] : null;

/// Sonraki seviyenin eşiği. Son seviyede ormanın biteceği puan.
int _sonrakiEsik(Seviye s) => sonrakiSeviye(s)?.esik ?? ormanPuani;

/// Sonraki seviyeye kaç puan kaldı?
int kalanPuan(int puan) => _sonrakiEsik(seviyeBul(puan)) - ormandakiPuan(puan);

/// Bir sonraki seviyeye ne kadar yaklaşıldığı (0 ile 1 arası).
double seviyeIlerlemesi(int puan) {
  final s = seviyeBul(puan);
  final aralik = _sonrakiEsik(s) - s.esik;
  return (ormandakiPuan(puan) - s.esik) / aralik;
}

/// Bütün ormanlar boyunca geçilen seviye sayısı. İkinci ormanın 1. seviyesi
/// 21 sayılır. Seviye atlandığını anlamak için kullanılır.
int toplamSeviye(int puan) =>
    tamamlananOrman(puan) * seviyeler.length + seviyeBul(puan).no;
