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

/// Profil, hedefler, kaynaklar ve çıkış.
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

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Kart(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Renkler.ana,
                      child: Text(
                        k.ad.isEmpty ? '?' : k.ad.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            k.ad,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            k.eposta,
                            style: TextStyle(color: solukRenk(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const BolumBasligi('Profil'),
              Kart(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.wc),
                      title: const Text('Cinsiyet'),
                      subtitle: Text(k.cinsiyetAdi),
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
                      leading: const Icon(Icons.bloodtype),
                      title: const Text('Kan grubu'),
                      subtitle: Text(k.kanGrubu.isEmpty ? 'Belirtilmedi' : k.kanGrubu),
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
                      leading: const Icon(Icons.center_focus_strong),
                      title: const Text('Ana sayfadaki odak modül'),
                      subtitle: Text(modulBul(k.odakModul).baslik),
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
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.water_drop),
                      title: const Text('Günlük su hedefi'),
                      subtitle: Text('${k.suHedefiMl} ml'),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük su hedefi',
                        birim: 'ml',
                        alan: 'suHedefiMl',
                        mevcut: k.suHedefiMl,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.directions_walk),
                      title: const Text('Günlük adım hedefi'),
                      subtitle: Text(sayiYaz(k.adimHedefi)),
                      onTap: () => _sayiDegistir(
                        context,
                        baslik: 'Günlük adım hedefi',
                        birim: 'adım',
                        alan: 'adimHedefi',
                        mevcut: k.adimHedefi,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.straighten),
                      title: const Text('Adım uzunluğu'),
                      subtitle: Text(
                        '${sayiYaz(k.adimUzunlugu, ondalik: 2)} m · 100 m '
                        'yürüyüp adımını sayarak ölçebilirsin',
                      ),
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
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Görünüm'),
                      subtitle: Text(k.temaAdi),
                      onTap: () => _secenekSec(
                        context,
                        baslik: 'Görünüm',
                        alan: 'tema',
                        secenekler: const {
                          'sistem': 'Telefona göre',
                          'acik': 'Açık',
                          'koyu': 'Koyu',
                        },
                      ),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Kan bağışı hatırlatması'),
                      subtitle: const Text('Bekleme süresi dolunca bildirim gelir'),
                      value: k.kanHatirlatma,
                      onChanged: (acik) {
                        veri.kullaniciGuncelle({'kanHatirlatma': acik});
                        if (acik) bildirimServisi.izinIste();
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.menu_book),
                      title: const Text('Kaynaklarımız'),
                      subtitle: const Text('Hesapların dayandığı kaynaklar'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const KaynaklarEkrani(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Hakkında'),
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
                      leading: const Icon(Icons.logout, color: Renkler.kan),
                      title: const Text(
                        'Çıkış yap',
                        style: TextStyle(color: Renkler.kan),
                      ),
                      onTap: () => AuthServisi().cikisYap(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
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
          const Text(
            'Uygulamadaki her sayı ve sağlık bilgisi aşağıdaki kaynaklara '
            'dayanır. Bağlantıya dokununca kaynak açılır.',
          ),
          const SizedBox(height: 12),
          for (final kaynak in kaynaklar)
            Card(
              child: ListTile(
                title: Text(kaynak.konu),
                subtitle: Text(kaynak.ad),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => baglantiAc(kaynak.adres),
              ),
            ),
        ],
      ),
    );
  }
}
