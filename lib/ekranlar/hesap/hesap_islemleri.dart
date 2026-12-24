import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/servisler/auth_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';

/// Aktivite verilerini sıfırlar. Önce onay ister.
Future<void> verileriSifirlaSor(BuildContext context) async {
  final onay = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Aktivite verileri sıfırlansın mı?'),
      content: const Text(
        'Profil bilgilerin ve hedeflerin korunur. Tüm kayıtların, günlük '
        'su/adım verilerin ve sigara sayacın silinir.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(c).pop(true),
          child: const Text('Sıfırla'),
        ),
      ],
    ),
  );
  if (onay != true || !context.mounted) return;
  veri.verileriSifirla();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Aktivite verilerin sıfırlandı.')),
  );
}

/// Hesap silme: Firebase güvenlik için şifreyi yeniden ister. Şifre bu
/// pencerede alınır, AuthServisi.hesabiSil önce şifreyi doğrular.
Future<void> hesabiSilSor(BuildContext context) async {
  final sifreKutusu = TextEditingController();
  final onay = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Hesabın kalıcı olarak silinsin mi?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Hesabın, profil bilgilerin ve tüm geçmiş kayıtların kalıcı '
            'olarak silinir. Bu işlem geri alınamaz. Onaylamak için '
            'şifreni yaz.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: sifreKutusu,
            obscureText: true,
            decoration: alanStili('Şifre', Icons.lock_outline),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Renkler.kan),
          onPressed: () => Navigator.of(c).pop(true),
          child: const Text('Kalıcı olarak sil'),
        ),
      ],
    ),
  );
  final sifre = sifreKutusu.text;
  if (onay != true || !context.mounted) return;
  if (sifre.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hesabı silmek için şifreni yaz.')),
    );
    return;
  }
  try {
    await AuthServisi().hesabiSil(sifre);
  } catch (hata) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AuthServisi.hataMesaji(hata))),
    );
  }
}
