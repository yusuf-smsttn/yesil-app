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
  // Vazgeçilirse null, "Kalıcı olarak sil"e basılırsa yazılan şifre döner.
  final sifre = await showDialog<String>(
    context: context,
    builder: (_) => const _HesapSilPenceresi(),
  );
  if (sifre == null || !context.mounted) return;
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

/// Şifre kutusu olan onay penceresi. Kutunun denetleyicisi pencere
/// kapanınca dispose ile bırakılsın diye StatefulWidget.
class _HesapSilPenceresi extends StatefulWidget {
  const _HesapSilPenceresi();

  @override
  State<_HesapSilPenceresi> createState() => _HesapSilPenceresiState();
}

class _HesapSilPenceresiState extends State<_HesapSilPenceresi> {
  final _sifre = TextEditingController();

  @override
  void dispose() {
    _sifre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hesabın kalıcı olarak silinsin mi?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Hesabın, profil bilgilerin ve tüm geçmiş kayıtların kalıcı '
              'olarak silinir. Bu işlem geri alınamaz. Onaylamak için '
              'şifreni yaz.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sifre,
              obscureText: true,
              decoration: alanStili('Şifre', Icons.lock_outline),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Renkler.kan),
          onPressed: () => Navigator.of(context).pop(_sifre.text),
          child: const Text('Kalıcı olarak sil'),
        ),
      ],
    );
  }
}
