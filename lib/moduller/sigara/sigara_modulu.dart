import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/moduller/modul.dart';
import 'package:yesil_app/moduller/sigara/kriz_ekrani.dart';
import 'package:yesil_app/moduller/sigara/sigara_formu.dart';
import 'package:yesil_app/moduller/sigara/sigara_sayfasi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/yardimci.dart';

class SigaraModulu extends Modul {
  const SigaraModulu();

  @override
  String get id => 'sigara';
  @override
  String get baslik => 'Sigarasız Yaşam';
  @override
  String get aciklama => 'Sigarasız günler, biriken para ve iyileşme çizelgesi';
  @override
  Deger get deger => Deger.kendine;
  @override
  IconData get ikon => Icons.smoke_free;
  @override
  Color get renk => Renkler.sigara;

  @override
  Widget sayfa() => const SigaraSayfasi();

  /// Ayar yoksa önce bırakma tarihi istenir, varsa kriz anı ekranı açılır.
  @override
  Widget kayitFormu() =>
      veri.sigara == null ? const SigaraFormu() : const KrizEkrani();

  /// Her sigarasız gün 1, sonuna kadar tamamlanan her kriz sayacı 1 puan.
  @override
  int ekPuan(VeriDeposu v) {
    final s = v.sigara;
    if (s == null) return 0;
    return s.toplamSigarasizGun + s.atlatilanKriz;
  }

  @override
  List<Ozet> ozet(VeriDeposu v) {
    final s = v.sigara;
    if (s == null) {
      return const [
        Ozet('–', 'gün sigarasız'),
        Ozet('–', 'içilmeyen sigara'),
        Ozet('–', 'biriken para'),
      ];
    }
    return [
      Ozet('${s.seriGun}', 'gün sigarasız'),
      Ozet(sayiYaz(s.icilmeyenSigara), 'içilmeyen sigara'),
      Ozet(paraYaz(s.birikenPara), 'biriken para'),
    ];
  }

  @override
  String kisaOzet(VeriDeposu v) {
    final s = v.sigara;
    if (s == null) return 'Bırakma tarihini girerek başla';
    return '${s.seriGun} gündür sigarasız';
  }

  @override
  double hedefIlerleme(VeriDeposu v) => v.sigara?.hedefIlerleme ?? 0;

  @override
  String hedefMetni(VeriDeposu v) {
    final s = v.sigara;
    if (s == null || s.hedefTutari <= 0) return '';
    final ad = s.hedefAdi.isEmpty ? 'Hedef' : s.hedefAdi;
    return '$ad: ${paraYaz(s.birikenPara)} / ${paraYaz(s.hedefTutari)}';
  }
}
