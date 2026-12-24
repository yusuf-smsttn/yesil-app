import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:yesil_app/moduller/geri_donusum/geri_donusum_modulu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/moduller/saglik/saglik_modulu.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/yardimci.dart';

/// Kazanımlar sekmesindeki "Aylık rapor" düğmesi: önce ay seçtirir,
/// sonra raporun önizlemesini açar.
Future<void> aylikRaporAc(BuildContext context) async {
  final simdi = DateTime.now();
  final aylar = [
    for (var i = 0; i < 6; i++) DateTime(simdi.year, simdi.month - i),
  ];
  final ay = await showDialog<DateTime>(
    context: context,
    builder: (c) => SimpleDialog(
      title: const Text('Hangi ayın raporu?'),
      children: [
        for (final a in aylar)
          SimpleDialogOption(
            onPressed: () => Navigator.of(c).pop(a),
            child: Text(ayVeYil(a)),
          ),
      ],
    ),
  );
  if (ay == null || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => AylikRaporEkrani(ay: ay)),
  );
}

/// PDF önizlemesi. Alttaki düğmelerle yazdırılabilir ya da paylaşılabilir
/// (WhatsApp, e-posta, Drive gibi).
class AylikRaporEkrani extends StatelessWidget {
  final DateTime ay;

  const AylikRaporEkrani({super.key, required this.ay});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rapor: ${ayVeYil(ay)}')),
      body: PdfPreview(
        build: (format) => aylikRaporOlustur(veri, ay, format),
        initialPageFormat: PdfPageFormat.a4,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        pdfFileName: 'yesil-yasam-${ayAnahtari(ay)}.pdf',
      ),
    );
  }
}

const _ana = PdfColor.fromInt(0xFF2D5A3F);
const _soluk = PdfColors.grey700;
const _acikYesil = PdfColor.fromInt(0xFFEAF2EC);

/// Seçilen ayın raporunu PDF olarak üretir.
///
/// Türkçe harfler (ş, ğ, ı, İ) ve ₺ işareti PDF'in yerleşik yazı tipinde
/// olmadığı için Roboto yazı tipi uygulamanın içine eklendi (assets/fonts).
Future<Uint8List> aylikRaporOlustur(
  VeriDeposu v,
  DateTime ay,
  PdfPageFormat format,
) async {
  final yazi = await fontFromAssetBundle('assets/fonts/Roboto-Regular.ttf');
  final kalin = await fontFromAssetBundle('assets/fonts/Roboto-Bold.ttf');

  // ----------------------------------------------------------- hesaplar
  // Bu ayın kayıtları, eskiden yeniye sıralı
  final ayinKayitlari = v.kayitlar.where((k) => ayniAy(k.tarih, ay)).toList();
  ayinKayitlari.sort((a, b) => a.tarih.compareTo(b.tarih));
  var kayitPuani = 0;
  for (final k in ayinKayitlari) {
    kayitPuani += k.puan;
  }
  var depozito = 0.0;
  for (final k in ayinKayitlari) {
    depozito += k.depozito;
  }
  final geriDonusumCo2 = co2Toplami(
    ayinKayitlari.where((k) => k.modul == 'geri_donusum').toList(),
  );

  // Sağlıklı yaşam değerleri günlük belgelerde tutuluyor (2026-12-05 gibi).
  final anahtar = ayAnahtari(ay);
  final adimUzunlugu = v.kullanici?.adimUzunlugu ?? 0.75;
  var adim = 0;
  var suMl = 0;
  var km = 0.0;
  var ulasimCo2 = 0.0;
  v.gunlukler.forEach((gun, g) {
    if (!gun.startsWith(anahtar)) return;
    adim += g.adim;
    suMl += g.suMl;
    km += g.yuruyusToplamKm(adimUzunlugu) + g.bisikletKm + g.toplutasimaKm;
    ulasimCo2 += gunlukOnlenenCo2(g, adimUzunlugu);
  });

  final puan = toplamPuan(v);
  final seviye = seviyeBul(puan);
  final ad = v.kullanici?.ad ?? '';

  // ----------------------------------------------------------- sayfa
  final doc = pw.Document(title: 'Yeşil Yaşam aylık rapor', author: ad);

  doc.addPage(
    pw.MultiPage(
      pageFormat: format,
      theme: pw.ThemeData.withFont(base: yazi, bold: kalin),
      margin: const pw.EdgeInsets.all(36),
      footer: (c) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Yeşil Yaşam ile oluşturuldu: ${tarihYaz(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 8, color: _soluk),
          ),
          pw.Text(
            '${c.pageNumber} / ${c.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: _soluk),
          ),
        ],
      ),
      build: (c) => [
        pw.Text(
          'Aylık rapor',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: _ana,
          ),
        ),
        pw.Text(
          ad.isEmpty ? ayVeYil(ay) : '$ad · ${ayVeYil(ay)}',
          style: const pw.TextStyle(fontSize: 12, color: _soluk),
        ),
        pw.SizedBox(height: 16),
        pw.Row(
          children: [
            _kutu('Bu ayki kayıt', '${ayinKayitlari.length}'),
            pw.SizedBox(width: 8),
            _kutu('Kayıtlardan gelen puan', '$kayitPuani'),
            pw.SizedBox(width: 8),
            _kutu('Yaşam Ormanı', '$puan puan, seviye ${seviye.no}'),
          ],
        ),
        _baslik('Bu ay'),
        _tablo(
          basliklar: ['Ölçü', 'Değer'],
          satirlar: [
            [
              'Geri dönüşümle önlenen CO2',
              co2Yaz(geriDonusumCo2),
            ],
            ['Depozito iadesi', paraYaz(depozito)],
            ['Adım', sayiYaz(adim)],
            ['İçilen su', '${sayiYaz(suMl / 1000, ondalik: 1)} L'],
            [
              'Yürüyüş, bisiklet ve toplu taşıma',
              '${sayiYaz(km, ondalik: 1)} km',
            ],
            [
              'Ulaşımda önlenen CO2',
              co2Yaz(ulasimCo2),
            ],
          ],
        ),
        _baslik('Modüllerin bugünkü durumu'),
        _tablo(
          basliklar: ['Modül', 'Durum'],
          satirlar: [
            for (final m in tumModuller)
              [
                m.baslik,
                m.ozet(v).map((o) => '${o.deger} ${o.etiket}').join(' · '),
              ],
          ],
        ),
        _baslik('Bu ayın kayıtları'),
        if (ayinKayitlari.isEmpty)
          pw.Text('Bu ay kayıt girilmemiş.')
        else
          _tablo(
            basliklar: ['Tarih', 'Modül', 'Kayıt', 'Puan'],
            satirlar: [
              for (final k in ayinKayitlari)
                [
                  kisaTarih(k.tarih),
                  modulBul(k.modul).baslik,
                  modulBul(k.modul).kayitAciklamasi(k),
                  '${k.puan}',
                ],
            ],
          ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Hesapların dayandığı kaynaklar uygulamadaki Hesabım > '
          'Kaynaklarımız sayfasında listelenir.',
          style: const pw.TextStyle(fontSize: 9, color: _soluk),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _baslik(String metin) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
      child: pw.Text(
        metin,
        style: pw.TextStyle(
          fontSize: 14,
          fontWeight: pw.FontWeight.bold,
          color: _ana,
        ),
      ),
    );

pw.Widget _kutu(String etiket, String deger) => pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: _acikYesil,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              deger,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              etiket,
              style: const pw.TextStyle(fontSize: 9, color: _soluk),
            ),
          ],
        ),
      ),
    );

pw.Widget _tablo({
  required List<String> basliklar,
  required List<List<String>> satirlar,
}) {
  return pw.TableHelper.fromTextArray(
    headers: basliklar,
    data: satirlar,
    border: null,
    headerStyle: pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
      fontSize: 10,
    ),
    headerDecoration: const pw.BoxDecoration(color: _ana),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(fontSize: 10),
    cellAlignment: pw.Alignment.centerLeft,
    oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
  );
}
