import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/servisler/guncelleme_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

/// Hesabım > Güncellemeleri denetle.
void guncellemeleriDenetle(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => const GuncellemePenceresi(),
  );
}

/// GitHub'daki son sürümü sorar. Uygulama güncelse bunu yazar, değilse
/// yenilikleri ve indirme sayfasını açan düğmeyi gösterir.
class GuncellemePenceresi extends StatefulWidget {
  const GuncellemePenceresi({super.key});

  @override
  State<GuncellemePenceresi> createState() => _GuncellemePenceresiState();
}

class _GuncellemePenceresiState extends State<GuncellemePenceresi> {
  // Sorgu bir kez, pencere açılırken başlar. build içinde başlatılsaydı her
  // çizimde yeniden internete çıkılırdı.
  final Future<Surum> _sorgu = sonSurumuGetir();

  @override
  Widget build(BuildContext context) {
    // FutureBuilder: sonucu sonradan gelecek bir işi bekler. Sonuç ya da
    // hata gelince builder yeniden çalışır.
    return FutureBuilder<Surum>(
      future: _sorgu,
      builder: (context, sonuc) {
        if (sonuc.hasError) {
          return _pencere(
            baslik: 'Kontrol edilemedi',
            metin: 'GitHub\'a ulaşılamadı. İnternet bağlantına bakıp tekrar '
                'dene ya da indirme sayfasını aç.',
            sayfa: surumlerSayfasi,
          );
        }
        final son = sonuc.data;
        if (son == null) {
          return const AlertDialog(
            title: Text('Kontrol ediliyor'),
            content: LinearProgressIndicator(),
          );
        }
        if (!surumDahaYeni(son.no, uygulamaSurumu)) {
          return _pencere(
            baslik: 'Güncelsin',
            metin: 'Yüklü sürüm $uygulamaSurumu. Daha yeni bir sürüm yok.',
          );
        }
        return _pencere(
          baslik: 'Yeni sürüm var: ${son.no}',
          metin: 'Yüklü sürüm $uygulamaSurumu. Açılan sayfanın altındaki '
              'Assets bölümünden APK dosyasını indirip kurabilirsin.',
          notlar: son.notlar,
          sayfa: son.sayfa,
        );
      },
    );
  }

  /// sayfa verilirse "İndirme sayfasını aç" düğmesi de görünür.
  Widget _pencere({
    required String baslik,
    required String metin,
    String notlar = '',
    String? sayfa,
  }) {
    return AlertDialog(
      title: Text(baslik),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(metin),
            if (notlar.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                notlar,
                style: TextStyle(fontSize: 13, color: solukRenk(context)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
        if (sayfa != null)
          FilledButton(
            onPressed: () => baglantiAc(sayfa),
            child: const Text('İndirme sayfasını aç'),
          ),
      ],
    );
  }
}
