import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/giris/ilk_kurulum.dart';
import 'package:yesil_app/ekranlar/giris/tanitim.dart';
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

  /// Görünüm seçicideki üç düğmeden biri. kod Firestore'a yazılan değer:
  /// 'sistem', 'acik' ya da 'koyu'.
  Widget _temaDugmesi(String mevcut, String kod, String etiket, IconData ikon) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _TemaSecenek(
          etiket: etiket,
          ikon: ikon,
          secili: mevcut == kod,
          onTap: () => veri.kullaniciGuncelle({'tema': kod}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder: veri (VeriDeposu) her değiştiğinde bu kısım yeniden
    // çizilir. Ekran StatelessWidget olduğu halde güncel kalmasının sebebi bu.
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
                                    metin: 'Aktif üye',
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
                                deger: '$sigaraGun gün',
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
                                etiket: 'Aylık iyilik',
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
              const BolumBasligi('Görünüm teması'),
              Kart(
                yariCap: 24,
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    _temaDugmesi(k.tema, 'sistem', 'Sistem',
                        Icons.phone_android_rounded),
                    _temaDugmesi(k.tema, 'acik', 'Aydınlık',
                        Icons.wb_sunny_rounded),
                    _temaDugmesi(k.tema, 'koyu', 'Karanlık',
                        Icons.nightlight_round),
                  ],
                ),
              ),

              const BolumBasligi('Profil'),
              Kart(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    _AyarSatiri(
                      ikon: Icons.wc_rounded,
                      renk: Renkler.ana,
                      baslik: 'Cinsiyet',
                      altYazi: k.cinsiyetAdi,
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
                    _AyarSatiri(
                      ikon: Icons.bloodtype_rounded,
                      renk: Renkler.kan,
                      baslik: 'Kan grubu',
                      altYazi: k.kanGrubu.isEmpty ? 'Belirtilmedi' : k.kanGrubu,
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
                    _AyarSatiri(
                      ikon: Icons.center_focus_strong_rounded,
                      renk: Renkler.saglik,
                      baslik: 'Ana sayfa odak modülü',
                      altYazi: modulBul(k.odakModul).baslik,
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
                    _AyarSatiri(
                      ikon: Icons.water_drop_rounded,
                      renk: Renkler.geriDonusum,
                      baslik: 'Günlük su hedefi',
                      altYazi: '${k.suHedefiMl} ml',
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük su hedefi',
                        birim: 'ml',
                        alan: 'suHedefiMl',
                        mevcut: k.suHedefiMl,
                      ),
                    ),
                    _AyarSatiri(
                      ikon: Icons.directions_walk_rounded,
                      renk: Renkler.saglik,
                      baslik: 'Günlük adım hedefi',
                      altYazi: sayiYaz(k.adimHedefi),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük adım hedefi',
                        birim: 'adım',
                        alan: 'adimHedefi',
                        mevcut: k.adimHedefi,
                      ),
                    ),
                    _AyarSatiri(
                      ikon: Icons.straighten_rounded,
                      renk: Renkler.esya,
                      baslik: 'Adım uzunluğu',
                      altYazi: '${sayiYaz(k.adimUzunlugu, ondalik: 2)} m · '
                          '100 m yürüyüp adımını sayarak ölçebilirsin',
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
                    SwitchListTile(
                      secondary: const IkonDairesi(
                        ikon: Icons.emoji_events_outlined,
                        renk: Renkler.saglik,
                        boyut: 36,
                      ),
                      title: const Text('Hedef ve kazanım bildirimleri'),
                      subtitle: const Text(
                        'Günlük adım, su hedefi ve orman seviyesi bildirimi',
                      ),
                      value: k.hedefBildirim,
                      onChanged: (acik) {
                        veri.kullaniciGuncelle({'hedefBildirim': acik});
                        if (acik) bildirimServisi.izinIste();
                      },
                    ),
                    SwitchListTile(
                      secondary: const IkonDairesi(
                        ikon: Icons.alarm_rounded,
                        renk: Renkler.esya,
                        boyut: 36,
                      ),
                      title: const Text('Günlük akşam hatırlatması'),
                      subtitle: const Text(
                        'Her gün saat 20.00\'da su ve kayıt hatırlatması',
                      ),
                      value: k.gunlukHatirlatma,
                      onChanged: (acik) {
                        veri.kullaniciGuncelle({'gunlukHatirlatma': acik});
                        if (acik) bildirimServisi.izinIste();
                      },
                    ),
                    _AyarSatiri(
                      ikon: Icons.explore_outlined,
                      renk: Renkler.ana,
                      baslik: 'Uygulama rehberi',
                      altYazi: '3 adımda Yeşil Yaşam nasıl çalışır?',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TanitimEkrani(),
                        ),
                      ),
                    ),
                    _AyarSatiri(
                      ikon: Icons.menu_book_rounded,
                      renk: Renkler.gonullu,
                      baslik: 'Kaynaklarımız',
                      altYazi: 'Hesapların dayandığı kaynaklar',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const KaynaklarEkrani(),
                        ),
                      ),
                    ),
                    _AyarSatiri(
                      ikon: Icons.info_outline_rounded,
                      renk: Renkler.ana,
                      baslik: 'Hakkında',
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

              const BolumBasligi('Gizlilik ve veri yönetimi'),
              Kart(
                yariCap: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _metinDugmesi(
                          context,
                          yazi: 'KVKK aydınlatma',
                          baslik: 'KVKK aydınlatma metni',
                          metin: _kvkkMetni,
                        ),
                        const SizedBox(width: 8),
                        _metinDugmesi(
                          context,
                          yazi: 'Sağlık verisi rızası',
                          baslik: 'Sağlık verisi açık rıza metni',
                          metin: _saglikRizaMetni,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _uyariDugmesi(
                      yaziRengi: okunurRenk(context, Renkler.esya),
                      cerceveRengi: Renkler.esya,
                      ikon: Icons.restart_alt_rounded,
                      yazi: 'Yalnızca aktivite verilerimi sıfırla',
                      onPressed: () => _verileriSifirlaSor(context),
                    ),
                    const SizedBox(height: 8),
                    _uyariDugmesi(
                      yaziRengi: Renkler.kan,
                      cerceveRengi: Renkler.kan,
                      ikon: Icons.delete_forever_rounded,
                      yazi: 'Hesabımı kalıcı olarak sil',
                      onPressed: () => _hesabiSilSor(context),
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

  /// KVKK ve sağlık verisi metinlerini açan küçük düğme.
  Widget _metinDugmesi(
    BuildContext context, {
    required String yazi,
    required String baslik,
    required String metin,
  }) {
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _yasalMetinAc(context, baslik: baslik, metin: metin),
        child: Text(
          yazi,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// Verileri sıfırlama ve hesabı silme düğmeleri: renkli çerçeveli, ekran
  /// genişliğinde.
  Widget _uyariDugmesi({
    required Color yaziRengi,
    required Color cerceveRengi,
    required IconData ikon,
    required String yazi,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: yaziRengi,
        side: BorderSide(color: cerceveRengi.withValues(alpha: 0.45)),
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(ikon, size: 18),
      label: Text(
        yazi,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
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
    veri.verileriSifirla();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aktivite verilerin sıfırlandı.')),
    );
  }

  /// Hesap silme: Firebase güvenlik için şifreyi yeniden ister. Şifre bu
  /// pencerede alınır, AuthServisi.hesabiSil önce şifreyi doğrular.
  Future<void> _hesabiSilSor(BuildContext context) async {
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
}

const _kvkkMetni =
    '1. Veri sorumlusu: Yeşil Yaşam, Mobil Uygulama Programlama dersi kapsamında '
    'geliştirilen bireysel bir sürdürülebilirlik ve iyilik takip uygulamasıdır.\n\n'
    '2. İşlenen veriler: Ad, e-posta, cinsiyet, kan grubu, günlük hedefler ile '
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
    'Tıbbi uyarı: Uygulama tıbbi tanı veya tedavi yerine geçmez. Kan bağışı '
    'uygunluk kararını Kızılay hekimi verir.';

/// Hesabım listesindeki bir satır: solda renkli ikon, başlık, alt yazı ve
/// sağda ok. Aynı görünüm sekiz kez tekrar ettiği için tek widget'a alındı.
/// altYazi isteğe bağlı (String?), verilmezse satırda yalnız başlık olur.
class _AyarSatiri extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final String baslik;
  final String? altYazi;
  final VoidCallback onTap;

  const _AyarSatiri({
    required this.ikon,
    required this.renk,
    required this.baslik,
    this.altYazi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: IkonDairesi(ikon: ikon, renk: renk, boyut: 36),
      title: Text(baslik),
      subtitle: altYazi == null ? null : Text(altYazi!),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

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
