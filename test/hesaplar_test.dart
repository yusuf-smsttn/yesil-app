import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/gunluk.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/modeller/kullanici.dart';
import 'package:yesil_app/modeller/sigara_ayar.dart';
import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
import 'package:yesil_app/servisler/adim_servisi.dart';
import 'package:yesil_app/servisler/guncelleme_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/widgetlar/orman_sahnesi.dart';
import 'package:yesil_app/yardimci.dart';

void main() {
  group('Yaşam Ormanı seviyeleri', () {
    test('seviye eşikleri doğru çalışıyor', () {
      expect(seviyeBul(0).no, 1);
      expect(seviyeBul(9).no, 1);
      expect(seviyeBul(10).no, 2);
      expect(seviyeBul(134).no, 6);
      expect(seviyeBul(135).no, 7);
      expect(seviyeBul(1045).no, 20);
    });

    test('20 seviye var ve eşikler hep artıyor', () {
      expect(seviyeler.length, 20);
      for (var i = 1; i < seviyeler.length; i++) {
        expect(seviyeler[i].no, i + 1);
        expect(seviyeler[i].esik, greaterThan(seviyeler[i - 1].esik));
      }
      expect(ormanPuani, greaterThan(seviyeler.last.esik));
    });

    test('orman bitince koruya dikilir ve yeni tohumla başlanır', () {
      expect(tamamlananOrman(1149), 0);
      expect(seviyeBul(1149).no, 20);
      expect(tamamlananOrman(1150), 1);
      expect(seviyeBul(1150).no, 1);
      // Seviye sayısı düşmez, 21'den devam eder.
      expect(toplamSeviye(1149), 20);
      expect(toplamSeviye(1150), 21);
    });

    test('kalan puan ve ilerleme', () {
      expect(kalanPuan(0), 10);
      expect(kalanPuan(1100), 50); // son seviyede ormanın bitişine kalan
      expect(seviyeIlerlemesi(10), 0);
      expect(seviyeIlerlemesi(20), closeTo(10 / 15, 0.001));
    });

    test('mevsim ve günün vakti tarihten bulunur', () {
      expect(mevsimBul(DateTime(2026, 12, 23)), Mevsim.kis);
      expect(mevsimBul(DateTime(2026, 4, 1)), Mevsim.ilkbahar);
      expect(vakitBul(DateTime(2026, 12, 23, 12)), GunVakti.gunduz);
      expect(vakitBul(DateTime(2026, 12, 23, 23)), GunVakti.gece);
    });
  });

  group('Günlük puan sınırları', () {
    Kayit esya(String id, double adet, {int gun = 23}) => Kayit(
          id: id,
          modul: 'esya',
          tarih: DateTime(2026, 12, gun, 10),
          miktar: adet,
        );

    test('bir günde en fazla 5 eşya puan kazandırır', () {
      final depo = VeriDeposu()..kayitlar = [esya('a', 4)];
      const modul = EsyaModulu();
      expect(modul.puan(esya('b', 1), depo), 3);
      expect(modul.puan(esya('b', 100), depo), 3); // 5 - 4 = 1 eşya kaldı
      expect(modul.puan(esya('b', 2, gun: 22), depo), 6); // başka gün
    });

    test('düzenlenen kayıt kendi sınırından düşülmez', () {
      final depo = VeriDeposu()..kayitlar = [esya('a', 4)];
      expect(const EsyaModulu().puan(esya('a', 5), depo), 15);
    });

    test('elle 5 teslimden sonrası puansız, QR ile her zaman puanlı', () {
      final gun = DateTime(2026, 12, 23, 9);
      final depo = VeriDeposu()
        ..kayitlar = [
          for (var i = 0; i < 5; i++)
            Kayit(id: '$i', modul: 'geri_donusum', tarih: gun, tur: 'cam'),
        ];
      const modul = GeriDonusumModulu();
      final elle = Kayit(modul: 'geri_donusum', tarih: gun, tur: 'cam');
      final qr = Kayit(
        modul: 'geri_donusum',
        tarih: gun,
        tur: 'cam',
        qrIle: true,
      );
      expect(modul.puan(elle, depo), 0);
      expect(modul.puan(qr, depo), 3);
    });
  });

  group('Sigarasız Yaşam hesapları', () {
    test('içilmeyen sigara, biriken para ve seri korunumu', () {
      final onGunOnce = DateTime.now().subtract(const Duration(days: 10));
      final ayar = SigaraAyar(
        birakmaGunu: onGunOnce,
        seriBaslangici: onGunOnce,
        oncekiSeriGunleri: 5,
        gunlukAdet: 20,
        paketAdedi: 20,
        paketFiyati: 80,
        hedefAdi: 'Bisiklet',
        hedefTutari: 2400,
        atlatilanKriz: 2,
      );

      expect(ayar.seriGun, 10);
      expect(ayar.toplamSigarasizGun, 15);
      expect(ayar.icilmeyenSigara, 300);
      expect(ayar.birikenPara, 1200);
      expect(ayar.hedefIlerleme, 0.5);
    });
  });

  group('Kan bağışı hesapları', () {
    test('erkekte 90, kadın ve belirtilmeyende 120 gün', () {
      expect(const Kullanici(cinsiyet: 'erkek').kanAraligiGun, 90);
      expect(const Kullanici(cinsiyet: 'kadin').kanAraligiGun, 120);
      expect(const Kullanici(cinsiyet: '').kanAraligiGun, 120);
    });

    test('son bağıştan kalan gün ve sonraki uygun tarih', () {
      final depo = VeriDeposu()
        ..kullanici = const Kullanici(cinsiyet: 'erkek')
        ..kayitlar = [
          Kayit(
            modul: 'kan',
            tarih: DateTime.now().subtract(const Duration(days: 30)),
            tur: 'Tam kan',
            puan: 10,
          ),
        ];

      expect(kalanGun(depo), 60);
      expect(beklemeDolanKisim(depo), closeTo(30 / 90, 0.001));
    });
  });

  group('Geri dönüşüm ve QR', () {
    test('PET şişe adetle girilince kiloya çevrilir', () {
      final kayit = Kayit(
        modul: 'geri_donusum',
        tarih: DateTime.now(),
        tur: 'plastik',
        miktar: 10,
        birim: 'şişe',
      );
      // 10 şişe x 0,02 kg = 0,2 kg; 0,2 kg x 1,25 = 0,25 kg CO2e
      expect(kayitCo2(kayit), closeTo(0.25, 0.0001));
    });

    test('alüminyum kutu ve cam şişe adetle girilebilir', () {
      Kayit adetle(String tur, String birim) => Kayit(
            modul: 'geri_donusum',
            tarih: DateTime.now(),
            tur: tur,
            miktar: 100,
            birim: birim,
          );
      // 100 kutu x 9,43 g = 0,943 kg; 0,943 x 10,06
      expect(kayitCo2(adetle('metal', 'kutu')), closeTo(9.487, 0.001));
      // 100 şişe x 170 g = 17 kg; 17 x 0,31
      expect(kayitCo2(adetle('cam', 'şişe')), closeTo(5.27, 0.001));
    });

    test('depozito toplamı', () {
      final depo = VeriDeposu()
        ..kayitlar = [
          Kayit(modul: 'geri_donusum', tarih: DateTime.now(), depozito: 12),
          Kayit(modul: 'geri_donusum', tarih: DateTime.now(), depozito: 3),
          Kayit(modul: 'geri_donusum', tarih: DateTime.now()),
        ];
      expect(toplamDepozito(depo), 15);
    });

    test('EPA katsayılarıyla CO2 hesabı', () {
      final kayit = Kayit(
        modul: 'geri_donusum',
        tarih: DateTime.now(),
        tur: 'metal',
        miktar: 2,
        birim: 'kg',
      );
      expect(kayitCo2(kayit), closeTo(20.12, 0.001));
    });

    test('QR çözümleyici yalnız geçerli teslim noktalarını kabul eder', () {
      expect(qrdanNokta('yesilyasam:nokta:NOKTA-01')?.id, 'NOKTA-01');
      expect(qrdanNokta('yesilyasam:nokta:YOK'), isNull);
      expect(qrdanNokta('https://example.com'), isNull);
    });
  });

  group('Sağlıklı Yaşam ve ulaşım CO2', () {
    test('yürüyüş, bisiklet ve otobüsle önlenen CO2', () {
      const gun = Gunluk(
        adim: 4000, // 0.75 m -> 3 km
        yuruyusKm: 2,
        bisikletKm: 5,
        toplutasimaKm: 10,
      );
      final beklenen =
          (3 + 2 + 5) * arabaKatsayisi + 10 * (arabaKatsayisi - otobusKatsayisi);
      expect(gunlukOnlenenCo2(gun, 0.75), closeTo(beklenen, 0.0001));
    });

    test('su puanı günlük hedefi aşmaz', () {
      final depo = VeriDeposu()
        ..kullanici = const Kullanici(suHedefiMl: 2000, adimUzunlugu: 0.75)
        ..gunlukler = {
          '2026-12-10': const Gunluk(suMl: 3500, yuruyusKm: 2, bisikletKm: 1),
        };
      // Su: 2000 / 500 = 4 puan; yürüyüş + bisiklet = 3 puan -> toplam 7
      expect(const SaglikModulu().ekPuan(depo), 7);
    });
  });

  group('Adım sensörü hesapları', () {
    test('ilk gün sıfırdan başlar ve başlangıç değişti olarak işaretlenir', () {
      final s = gunlukAdimHesapla(
        sensor: 12000,
        bugunKayitliAdim: 0,
        bugunBaslangic: null,
        bugunSonSensor: null,
        dunSonSensor: null,
      );
      expect(s.adim, 0);
      expect(s.baslangic, 12000);
      expect(s.baslangicDegisti, isTrue);
    });

    test('dünün son sensöründen devam edip kapalıyken atılan adımları sayar', () {
      final s = gunlukAdimHesapla(
        sensor: 12650,
        bugunKayitliAdim: 0,
        bugunBaslangic: null,
        bugunSonSensor: null,
        dunSonSensor: 12000,
      );
      expect(s.adim, 650);
      expect(s.baslangic, 12000);
      expect(s.baslangicDegisti, isTrue);
    });

    test('gün içinde telefon yeniden başlayınca önceki adımları korur', () {
      final s = gunlukAdimHesapla(
        sensor: 45,
        bugunKayitliAdim: 1000,
        bugunBaslangic: 11000,
        bugunSonSensor: 12000,
        dunSonSensor: 11000,
      );
      expect(s.adim, 1045);
      expect(s.baslangic, -1000);
      expect(s.baslangicDegisti, isTrue);
    });
  });

  group('Health Connect ile adım tamamlama', () {
    test('daha yüksek toplam korunur, yeni adımlar üstüne eklenir', () {
      // Sensör 4.000 saydı, Health Connect 5.000 dedi ve 5.000 kaydedildi.
      final ilk = gunlukAdimHesapla(
        sensor: 14010,
        bugunKayitliAdim: 5000,
        bugunBaslangic: 10000,
        bugunSonSensor: 14000,
        dunSonSensor: 10000,
      );
      expect(ilk.adim, 5000);
      expect(ilk.baslangicDegisti, isTrue);

      final sonra = gunlukAdimHesapla(
        sensor: 14060,
        bugunKayitliAdim: ilk.adim,
        bugunBaslangic: ilk.baslangic,
        bugunSonSensor: 14010,
        dunSonSensor: 10000,
      );
      expect(sonra.adim, 5050);
      expect(sonra.baslangicDegisti, isFalse);
    });
  });

  group('Güncelleme denetimi', () {
    test('sürüm numaraları sayı olarak karşılaştırılır', () {
      expect(surumDahaYeni('1.1.0', '1.0.0'), isTrue);
      expect(surumDahaYeni('1.10.0', '1.9.0'), isTrue);
      expect(surumDahaYeni('1.1.0', '1.1.0'), isFalse);
      expect(surumDahaYeni('1.0.9', '1.1.0'), isFalse);
      expect(surumDahaYeni('2.0', '1.9.9'), isTrue);
    });

    test('GitHub cevabından sürüm bilgisi okunur', () {
      final s = Surum.haritadan({
        'tag_name': 'v1.2.0',
        'html_url': 'https://github.com/ornek',
        'body': 'Yenilikler',
      });
      expect(s.no, '1.2.0');
      expect(s.sayfa, 'https://github.com/ornek');
      expect(s.notlar, 'Yenilikler');
    });

    test('uygulamadaki sürüm pubspec.yaml ile aynı', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('version: $uygulamaSurumu+'));
    });
  });

  group('Yardımcı fonksiyonlar', () {
    test('kısa sayı ve CO2 yazımı', () {
      expect(kisaSayi(2), '2');
      expect(kisaSayi(2.5), '2,5');
      expect(co2Yaz(0.0949), '95 g');
      expect(co2Yaz(0), '0,0 kg');
      expect(co2Yaz(2.5), '2,5 kg');
    });

    test('Türkçe büyük ve küçük harf', () {
      expect(kucukHarf('İYİLİK IŞIK'), 'iyilik ışık');
      expect(buyukHarf('ibrahim'), 'İBRAHİM');
    });

    test('virgüllü ve noktalı sayı okuma', () {
      expect(sayiOku('2,5'), 2.5);
      expect(sayiOku('2.5'), 2.5);
      expect(sayiOku('abc'), isNull);
    });
  });
}
