import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/modeller/kayit.dart';
import 'package:yesil_app/moduller/esya/esya_modulu.dart';
import 'package:yesil_app/moduller/geri_donusum/geri_donusum_formu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/widgetlar/kayit_satiri.dart';
import 'package:yesil_app/widgetlar/orman.dart';
import 'package:yesil_app/widgetlar/orman_sahnesi.dart';
import 'package:yesil_app/widgetlar/seviye_kutlama.dart';

/// Ekran (widget) testleri: widget sanal bir ekrana çizilir, yazılar aranır
/// ve düğmelere basılır. Firebase'e bağlanan bir şey kullanılmaz.
void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  Widget sayfa(Widget icerik) => MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: icerik)),
      );

  test('orman 20 seviyede, her mevsimde ve vakitte hatasız çiziliyor', () {
    for (final seviye in seviyeler) {
      for (final mevsim in Mevsim.values) {
        for (final vakit in GunVakti.values) {
          final kayitci = ui.PictureRecorder();
          OrmanCizici(
            seviye: seviye.no,
            tamamlanan: 1,
            mevsim: mevsim,
            vakit: vakit,
            zaman: 0.1,
          ).paint(Canvas(kayitci), const Size(360, 220));
          kayitci.endRecording().dispose();
        }
      }
    }
  });

  testWidgets('orman kartı seviyeyi gösterir, okla önizleme yapılır',
      (tester) async {
    // Sanal ekran telefon gibi dar ve uzun olsun, kartın tamamı görünsün.
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(sayfa(const OrmanKarti(puan: 140)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Yaşam Ormanın · Seviye 7/20'), findsOneWidget);
    expect(find.text('35 puan kaldı'), findsOneWidget);

    await tester.tap(find.byTooltip('Sonraki seviye'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Önizleme · Seviye 8/20'), findsOneWidget);

    await tester.tap(find.text('Kendi seviyene dön (7)'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Yaşam Ormanın · Seviye 7/20'), findsOneWidget);
  });

  testWidgets('seviye kutlaması yeni gelen şeyi yazar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SeviyeKutlamasi(puan: 450))),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Seviye 13'), findsOneWidget);
    expect(find.text('Yeni gelen: Gölette bir ördek'), findsOneWidget);
  });

  testWidgets('eşya formu 0 adedi kabul etmez', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: EsyaFormu()));
    await tester.enterText(find.widgetWithText(TextField, 'Adet'), '0');
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(
      find.text('Adet 1 ile 200 arasında bir tam sayı olmalı.'),
      findsOneWidget,
    );
  });

  testWidgets('depozito açılınca miktar şişe adedi olur', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GeriDonusumFormu(baslangicTuru: 'plastik')),
    );
    expect(find.text('Teslim noktası'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('1 şişe (0,5 L) 20 g sayılır.'), findsOneWidget);
    expect(find.text('Teslim noktası'), findsNothing);
  });

  testWidgets('kayda dokununca düzenleme formu dolu açılır', (tester) async {
    final kayit = Kayit(
      id: 'k1',
      modul: 'esya',
      tarih: DateTime(2026, 12, 20),
      tur: 'kitap',
      miktar: 3,
      birim: 'adet',
      not: 'Okul kütüphanesi',
    );
    await tester.pumpWidget(sayfa(KayitSatiri(kayit: kayit, menulu: true)));
    await tester.tap(find.text('3 adet kitap'));
    await tester.pumpAndSettle();
    expect(find.text('Kaydı düzenle'), findsOneWidget);
    expect(find.text('Okul kütüphanesi'), findsOneWidget);
  });
}
