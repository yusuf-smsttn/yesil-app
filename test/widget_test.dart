import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/giris/giris.dart';

void main() {
  testWidgets('Giriş ekranı açılıyor', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: GirisEkrani()));

    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Kayıt ol'), findsOneWidget);
  });
}
