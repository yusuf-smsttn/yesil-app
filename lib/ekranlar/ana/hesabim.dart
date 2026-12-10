import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/giris/ilk_kurulum.dart';
import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/auth_servisi.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/ortak.dart';
import 'package:yesil_app/yardimci.dart';

/// Profil özeti, görünüm seçici, hedefler, kaynaklar ve çıkış.
class HesabimEkrani extends StatelessWidget {
  const HesabimEkrani({super.key});

  Future<void> _secenekSec(
    BuildContext context, {
    required String baslik,
    required Map<String, String> secenekler,
    required String alan,
  }) async {
    final secilen = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(baslik),
        children: [
          for (final e in secenekler.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.of(c).pop(e.key),
              child: Text(e.value),
            ),
        ],
      ),
    );
    if (secilen != null) veri.kullaniciGuncelle({alan: secilen});
  }

  Future<void> _sayiDegistir(
    BuildContext context, {
    required String baslik,
    required String birim,
    required String alan,
    required num mevcut,
    bool tamSayi = true,
  }) async {
    final yeni = await sayiSor(
      context,
      baslik: baslik,
      birim: birim,
      baslangic: mevcut.toDouble(),
    );
    if (yeni == null || yeni <= 0) return;
    veri.kullaniciGuncelle({alan: tamSayi ? yeni.round() : yeni});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        final k = veri.kullanici;
        if (k == null) return const SizedBox.shrink();

        final simdi = DateTime.now();
        final buAy = veri.kayitlar.where((r) => ayniAy(r.tarih, simdi)).length;
        final sigaraGun = veri.sigara?.seriGun ?? 0;
        final birikim = veri.sigara?.birikenPara ?? 0;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Text(
                'Hesabım',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Profil bilgilerin, görünüm ve bildirim tercihlerin',
                style: TextStyle(fontSize: 12, color: solukRenk(context)),
              ),
              const SizedBox(height: 16),

              // ------------------------------------------ Profil kartı
              Kart(
                yariCap: 26,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Renkler.ana, Renkler.anaKoyu],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            k.ad.isEmpty
                                ? '?'
                                : k.ad.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      k.ad,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 17,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const EtiketRozeti(
                                    metin: 'Aktif Üye',
                                    renk: Renkler.ana,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                k.eposta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: solukRenk(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: icKutuRengi(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: SayiKutusu(
                                deger: '$sigaraGun Gün',
                                etiket: 'Sigarasız',
                                renk: Renkler.ana,
                                ortala: true,
                              ),
                            ),
                            VerticalDivider(
                              width: 1,
                              color: kenarRengi(context),
                            ),
                            Expanded(
                              child: SayiKutusu(
                                deger: '$buAy',
                                etiket: 'Aylık İyilik',
                                ortala: true,
                              ),
                            ),
                            VerticalDivider(
                              width: 1,
                              color: kenarRengi(context),
                            ),
                            Expanded(
                              child: SayiKutusu(
                                deger: paraYaz(birikim),
                                etiket: 'Birikim',
                                ortala: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ---------------------------------------- Görünüm seçici
              const BolumBasligi('Görünüm Teması'),
              Kart(
                yariCap: 24,
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    for (final sec in const [
                      ('sistem', 'Sistem', Icons.phone_android_rounded),
                      ('acik', 'Aydınlık', Icons.wb_sunny_rounded),
                      ('koyu', 'Karanlık', Icons.nightlight_round),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _TemaSecenek(
                            etiket: sec.$2,
                            ikon: sec.$3,
                            secili: k.tema == sec.$1,
                            onTap: () =>
                                veri.kullaniciGuncelle({'tema': sec.$1}),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const BolumBasligi('Profil'),
              Kart(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.wc_rounded,
                        renk: Renkler.ana,
                        boyut: 36,
                      ),
                      title: const Text('Cinsiyet'),
                      subtitle: Text(k.cinsiyetAdi),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _secenekSec(
                        context,
                        baslik: 'Cinsiyet',
                        alan: 'cinsiyet',
                        secenekler: const {
                          'kadin': 'Kadın',
                          'erkek': 'Erkek',
                          '': 'Belirtmeyeyim',
                        },
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.bloodtype_rounded,
                        renk: Renkler.kan,
                        boyut: 36,
                      ),
                      title: const Text('Kan grubu'),
                      subtitle: Text(
                        k.kanGrubu.isEmpty ? 'Belirtilmedi' : k.kanGrubu,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _secenekSec(
                        context,
                        baslik: 'Kan grubu',
                        alan: 'kanGrubu',
                        secenekler: {
                          for (final g in kanGruplari)
                            (g == kanGruplari.first ? '' : g): g,
                        },
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.center_focus_strong_rounded,
                        renk: Renkler.saglik,
                        boyut: 36,
                      ),
                      title: const Text('Ana sayfa odak modülü'),
                      subtitle: Text(modulBul(k.odakModul).baslik),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _secenekSec(
                        context,
                        baslik: 'Odak modül',
                        alan: 'odakModul',
                        secenekler: {
                          for (final m in tumModuller) m.id: m.baslik,
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const BolumBasligi('Hedefler'),
              Kart(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.water_drop_rounded,
                        renk: Renkler.geriDonusum,
                        boyut: 36,
                      ),
                      title: const Text('Günlük su hedefi'),
                      subtitle: Text('${k.suHedefiMl} ml'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük su hedefi',
                        birim: 'ml',
                        alan: 'suHedefiMl',
                        mevcut: k.suHedefiMl,
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.directions_walk_rounded,
                        renk: Renkler.saglik,
                        boyut: 36,
                      ),
                      title: const Text('Günlük adım hedefi'),
                      subtitle: Text(sayiYaz(k.adimHedefi)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük adım hedefi',
                        birim: 'adım',
                        alan: 'adimHedefi',
                        mevcut: k.adimHedefi,
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.straighten_rounded,
                        renk: Renkler.esya,
                        boyut: 36,
                      ),
                      title: const Text('Adım uzunluğu'),
                      subtitle: Text(
                        '${sayiYaz(k.adimUzunlugu, ondalik: 2)} m · 100 m '
                        'yürüyüp adımını sayarak ölçebilirsin',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Adım uzunluğu',
                        birim: 'm',
                        alan: 'adimUzunlugu',
                        mevcut: k.adimUzunlugu,
                        tamSayi: false,
                      ),
                    ),
                  ],
                ),
              ),

              const BolumBasligi('Uygulama'),
              Kart(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const IkonDairesi(
                        ikon: Icons.notifications_outlined,
                        renk: Renkler.kan,
                        boyut: 36,
                      ),
                      title: const Text('Kan bağışı hatırlatması'),
                      subtitle: const Text(
                        'Bekleme süresi dolunca bildirim gelir',
                      ),
                      value: k.kanHatirlatma,
                      onChanged: (acik) {
                        veri.kullaniciGuncelle({'kanHatirlatma': acik});
                        if (acik) bildirimServisi.izinIste();
                      },
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.menu_book_rounded,
                        renk: Renkler.gonullu,
                        boyut: 36,
                      ),
                      title: const Text('Kaynaklarımız'),
                      subtitle: const Text('Hesapların dayandığı kaynaklar'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const KaynaklarEkrani(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.info_outline_rounded,
                        renk: Renkler.ana,
                        boyut: 36,
                      ),
                      title: const Text('Hakkında'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Yeşil Yaşam',
                        applicationVersion: '1.0.0',
                        children: const [
                          Text(
                            'Mobil Uygulama Programlama dersi projesi. '
                            'Kendine, doğaya ve topluma katkıyı tek yerde '
                            'takip etmek için hazırlandı.',
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const IkonDairesi(
                        ikon: Icons.logout_rounded,
                        renk: Renkler.kan,
                        boyut: 36,
                      ),
                      title: const Text(
                        'Çıkış yap',
                        style: TextStyle(
                          color: Renkler.kan,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () => AuthServisi().cikisYap(),
                    ),
                  ],
                ),
              ),

              const BolumBasligi('Gizlilik ve Veri Yönetimi'),
              Kart(
                yariCap: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _yasalMetinAc(
                              context,
                              baslik: 'KVKK Aydınlatma Metni',
                              metin: _kvkkMetni,
                            ),
                            child: const Text(
                              'KVKK Aydınlatma',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _yasalMetinAc(
                              context,
                              baslik: 'Sağlık Verisi Açık Rıza',
                              metin: _saglikRizaMetni,
                            ),
                            child: const Text(
                              'Sağlık Verisi Rızası',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: okunurRenk(context, Renkler.esya),
                        side: BorderSide(
                          color: Renkler.esya.withValues(alpha: 0.45),
                        ),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _verileriSifirlaSor(context),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text(
                        'Sadece Aktivite Verilerimi Sıfırla',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.kan,
                        side: BorderSide(
                          color: Renkler.kan.withValues(alpha: 0.45),
                        ),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _hesabiSilSor(context),
                      icon: const Icon(Icons.delete_forever_rounded, size: 18),
                      label: const Text(
                        'Hesabımı Kalıcı Olarak Sil',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _yasalMetinAc(
    BuildContext context, {
    required String baslik,
    required String metin,
  }) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(baslik),
        content: SingleChildScrollView(
          child: Text(metin, style: const TextStyle(height: 1.45)),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(c).pop(),
            child: const Text('Okudum, kapat'),
          ),
        ],
      ),
    );
  }

  Future<void> _verileriSifirlaSor(BuildContext context) async {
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
    await veri.verileriSifirla();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aktivite verilerin sıfırlandı.')),
    );
  }

  Future<void> _hesabiSilSor(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hesabın kalıcı olarak silinsin mi?'),
        content: const Text(
          'Hesabın, profil bilgilerin ve tüm geçmiş kayıtların kalıcı olarak '
          'silinir. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Renkler.kan),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Kalıcı Sil'),
          ),
        ],
      ),
    );
    if (onay != true || !context.mounted) return;
    try {
      await AuthServisi().hesabiSil();
    } catch (hata) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthServisi.hataMesaji(hata))),
      );
    }
  }
}

const _kvkkMetni =
    '1. Veri Sorumlusu: Yeşil Yaşam, Mobil Uygulama Programlama dersi kapsamında '
    'geliştirilen bireysel bir sürdürülebilirlik ve iyilik takip uygulamasıdır.\n\n'
    '2. İşlenen Veriler: Ad, e-posta, cinsiyet, kan grubu, günlük hedefler ile '
    'kendi girdiğiniz geri dönüşüm, kan bağışı, sigarasız gün, su/adım ve '
    'gönüllülük kayıtları yalnızca kendi hesabınıza özel olarak Cloud Firestore '
    'üzerinde saklanır.\n\n'
    '3. Haklarınız: 6698 sayılı KVKK kapsamında dilediğiniz zaman bu ekrandan '
    'aktivite verilerinizi sıfırlayabilir veya hesabınızı tüm verilerinizle '
    'birlikte kalıcı olarak silebilirsiniz.';

const _saglikRizaMetni =
    'Sigarasız Yaşam, Kan Bağışı ve Sağlıklı Yaşam modüllerinde paylaştığınız '
    'bırakma tarihi, bağış tarihleri, günlük su ve adım kayıtları kişisel sağlık '
    'verisi niteliğindedir.\n\n'
    'Bu veriler yalnızca size özel iyileşme çizelgesi, kan bağışı uygunluk '
    'hatırlatıcısı ve aylık raporunuzu oluşturmak amacıyla saklanır; üçüncü '
    'taraflarla paylaşılmaz.\n\n'
    'Tıbbi Uyarı: Uygulama tıbbi tanı veya tedavi yerine geçmez. Kan bağışı '
    'uygunluk kararını Kızılay hekimi verir.';

class _TemaSecenek extends StatelessWidget {
  final String etiket;
  final IconData ikon;
  final bool secili;
  final VoidCallback onTap;

  const _TemaSecenek({
    required this.etiket,
    required this.ikon,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final aktifRenk = okunurRenk(context, Renkler.ana);
    return Material(
      color: secili ? icKutuRengi(context) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: secili ? Border.all(color: aktifRenk, width: 1.4) : null,
          ),
          child: Column(
            children: [
              Icon(
                ikon,
                size: 20,
                color: secili ? aktifRenk : solukRenk(context),
              ),
              const SizedBox(height: 4),
              Text(
                etiket,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: secili ? FontWeight.w800 : FontWeight.w600,
                  color: secili ? aktifRenk : solukRenk(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KaynaklarEkrani extends StatelessWidget {
  const KaynaklarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kaynaklarımız'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Uygulamadaki her sayı ve sağlık bilgisi aşağıdaki kaynaklara '
            'dayanır. Bağlantıya dokununca kaynak açılır.',
            style: TextStyle(color: solukRenk(context), fontSize: 13),
          ),
          const SizedBox(height: 12),
          for (final kaynak in kaynaklar)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Kart(
                yariCap: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                onTap: () => baglantiAc(kaynak.adres),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    kaynak.konu,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    kaynak.ad,
                    style: TextStyle(fontSize: 12, color: solukRenk(context)),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
