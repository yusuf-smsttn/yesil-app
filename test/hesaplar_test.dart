import 'package:flutter_test/flutter_test.dart';
import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/modeller/gunluk.dart';
import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/modeller/kullanici.dart';
import 'package:yesil_app/modeller/sigara_ayar.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
import 'package:yesil_app/servisler/adim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/yardimci.dart';

void main() {
  group('Yaşam Ormanı seviyeleri', () {
    test('seviye eşikleri doğru çalışıyor', () {
      expect(seviyeBul(0).no, 1);
      expect(seviyeBul(14).no, 1);
      expect(seviyeBul(15).no, 2);
      expect(seviyeBul(399).no, 9);
      expect(seviyeBul(400).no, 10);
      expect(seviyeBul(900).no, 10);
    });

    test('son seviyede ilerleme 1 döner', () {
      expect(seviyeIlerlemesi(400), 1.0);
      expect(sonrakiSeviye(seviyeBul(400)), isNull);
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

  group('Yardımcı fonksiyonlar', () {
    test('virgüllü ve noktalı sayı okuma', () {
      expect(sayiOku('2,5'), 2.5);
      expect(sayiOku('2.5'), 2.5);
      expect(sayiOku('abc'), isNull);
    });
  });
}
