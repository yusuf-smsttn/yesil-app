import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/ana/ana_sayfa.dart';
import 'package:yesil_app/ekranlar/ana/hesabim.dart';
import 'package:yesil_app/ekranlar/ana/hizli_kayit.dart';
import 'package:yesil_app/ekranlar/ana/kategoriler.dart';
import 'package:yesil_app/ekranlar/ana/kazanimlar.dart';
import 'package:yesil_app/ekranlar/giris/ilk_kurulum.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/servisler/adim_servisi.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';

/// Giriş yapıldıktan sonraki kabuk. Veriyi dinlemeye başlar,
/// ilk kurulum yapılmadıysa kurulum ekranını, yapıldıysa sekmeleri gösterir.
class UygulamaKabugu extends StatefulWidget {
  final String uid;
  const UygulamaKabugu({super.key, required this.uid});

  @override
  State<UygulamaKabugu> createState() => _UygulamaKabuguState();
}

class _UygulamaKabuguState extends State<UygulamaKabugu> {
  @override
  void initState() {
    super.initState();
    veri.baslat(widget.uid);
    veri.addListener(_hatirlatmayiGuncelle);
    adimServisi.izinVarsaBaslat();
  }

  @override
  void dispose() {
    veri.removeListener(_hatirlatmayiGuncelle);
    bildirimServisi.hepsiniKaldir();
    adimServisi.durdur();
    veri.durdur();
    super.dispose();
  }

  /// Veri her değiştiğinde kan bağışı hatırlatmasının tarihi yeniden
  /// hesaplanır. Tarih değişmediyse servis hiçbir şey yapmaz.
  void _hatirlatmayiGuncelle() {
    final k = veri.kullanici;
    if (k == null) return;
    final tarih = k.kanHatirlatma ? sonrakiUygunTarih(veri) : null;
    bildirimServisi.kanHatirlatmasiAyarla(tarih);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: veri,
      builder: (context, _) {
        if (!veri.kullaniciYuklendi) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!(veri.kullanici?.kurulumTamam ?? false)) {
          return const IlkKurulumEkrani();
        }
        return const AnaIskelet();
      },
    );
  }
}

/// Alt menü: Ana Sayfa, Kategoriler, + (hızlı kayıt), Kazanımlar, Hesabım.
class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  int _sekme = 0;

  static const _sayfalar = <Widget>[
    AnaSayfa(),
    KategorilerEkrani(),
    KazanimlarEkrani(),
    HesabimEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    // Menüdeki 3. düğme (+) bir sekme değil, hızlı kayıt penceresini açar.
    final menuSirasi = _sekme >= 2 ? _sekme + 1 : _sekme;

    return Scaffold(
      body: IndexedStack(index: _sekme, children: _sayfalar),
      bottomNavigationBar: NavigationBar(
        selectedIndex: menuSirasi,
        onDestinationSelected: (i) {
          if (i == 2) {
            hizliKayitAc(context);
            return;
          }
          setState(() => _sekme = i > 2 ? i - 1 : i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Kategoriler',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle, size: 36),
            label: 'Ekle',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Kazanımlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Hesabım',
          ),
        ],
      ),
    );
  }
}
