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

// ---------------------------------------------------------------------------
// Yaşam Ormanı seviyeleri
// ---------------------------------------------------------------------------

class Seviye {
  final int no;
  final String ad;
  final int esik;
  const Seviye(this.no, this.ad, this.esik);
}

const seviyeler = <Seviye>[
  Seviye(1, 'Tohum Filizi', 0),
  Seviye(2, 'Genç Fide', 15),
  Seviye(3, 'Gelişen Fidan', 35),
  Seviye(4, 'Yeşil Genç Ağaç', 60),
  Seviye(5, 'Gür Orman Ağacı', 95),
  Seviye(6, 'Çiçekli Yaşam Ağacı', 140),
  Seviye(7, 'İkiz Koru Ağacı', 190),
  Seviye(8, 'Ekosistem Korusu', 250),
  Seviye(9, 'Kadim Doğa Vadisi', 320),
  Seviye(10, 'Zirve Yaşam Ormanı', 400),
];

Seviye seviyeBul(int puan) => seviyeler.lastWhere((s) => puan >= s.esik);

Seviye? sonrakiSeviye(Seviye s) =>
    s.no < seviyeler.length ? seviyeler[s.no] : null;

/// Bir sonraki seviyeye ne kadar yaklaşıldığı (0 ile 1 arası).
double seviyeIlerlemesi(int puan) {
  final s = seviyeBul(puan);
  final sonraki = sonrakiSeviye(s);
  if (sonraki == null) return 1;
  return ((puan - s.esik) / (sonraki.esik - s.esik)).clamp(0.0, 1.0);
}
