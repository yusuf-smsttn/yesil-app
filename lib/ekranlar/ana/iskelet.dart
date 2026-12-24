import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:yesil_app/ekranlar/ana/ana_sayfa.dart';
import 'package:yesil_app/ekranlar/ana/hesabim.dart';
import 'package:yesil_app/ekranlar/ana/hizli_kayit.dart';
import 'package:yesil_app/ekranlar/ana/kategoriler.dart';
import 'package:yesil_app/ekranlar/ana/kazanimlar.dart';
import 'package:yesil_app/ekranlar/giris/ilk_kurulum.dart';
import 'package:yesil_app/katsayilar.dart';
import 'package:yesil_app/moduller/kan/kan_modulu.dart';
import 'package:yesil_app/moduller/moduller.dart';
import 'package:yesil_app/servisler/adim_servisi.dart';
import 'package:yesil_app/servisler/bildirim_servisi.dart';
import 'package:yesil_app/servisler/veri_servisi.dart';
import 'package:yesil_app/tema.dart';
import 'package:yesil_app/widgetlar/seviye_kutlama.dart';

/// Giriş yapıldıktan sonraki kabuk. Veriyi dinlemeye başlar,
/// ilk kurulum yapılmadıysa kurulum ekranını, yapıldıysa sekmeleri gösterir.
class UygulamaKabugu extends StatefulWidget {
  final String uid;
  const UygulamaKabugu({super.key, required this.uid});

  @override
  State<UygulamaKabugu> createState() => _UygulamaKabuguState();
}

class _UygulamaKabuguState extends State<UygulamaKabugu>
    with WidgetsBindingObserver {
  /// Uygulama açıldığından beri ulaşılan en yüksek seviye. Kayıt silinip
  /// geri alınırsa aynı seviye için ikinci kez kutlama yapılmaz.
  int? _enYuksekSeviye;

  /// Kutlama penceresi açıkken ikincisi üstüne açılmasın.
  bool _kutlamaAcik = false;

  /// Health Connect'in geçmiş günleri uygulama açılışında bir kez okunur.
  bool _gecmisOkundu = false;

  // initState: ekran ilk açıldığında bir kez çalışır. Veriyi dinlemeye,
  // adım sayara ve bildirime burada başlanır.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    veri.baslat(widget.uid);
    veri.addListener(_veriDegisti);
    veri.adimDinleyici.addListener(_adimHedefiKontrol);
    adimServisi.izinVarsaBaslat();
  }

  // dispose: ekran kapanırken (çıkış yapınca) bir kez çalışır. Başlatılan
  // her şey burada durdurulur, yoksa arka planda çalışmaya devam eder.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    veri.removeListener(_veriDegisti);
    veri.adimDinleyici.removeListener(_adimHedefiKontrol);
    bildirimServisi.hepsiniKaldir();
    adimServisi.durdur();
    veri.durdur();
    super.dispose();
  }

  /// Uygulama arka plana geçerken bekleyen adımları hemen kaydeder,
  /// tekrar öne geldiğinde adım sensörünü ve Health Connect'i yeniden okur.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      adimServisi.hemenKaydet();
    } else if (state == AppLifecycleState.resumed) {
      adimServisi.yenile();
      adimServisi.saglikBaglantisindanOku();
    }
  }

  /// Veri her değiştiğinde kan hatırlatması güncellenir, hedefler ve seviye
  /// kontrol edilir.
  void _veriDegisti() {
    final k = veri.kullanici;
    if (k == null) return;

    final tarih = k.kanHatirlatma ? sonrakiUygunTarih(veri) : null;
    bildirimServisi.kanHatirlatmasiAyarla(tarih);
    bildirimServisi.gunlukHatirlatmaAyarla(k.gunlukHatirlatma);

    if (veri.gunlukYuklendi && !_gecmisOkundu) {
      _gecmisOkundu = true;
      adimServisi.saglikBaglantisindanOku(gecmisDahil: true);
    }
    _adimHedefiKontrol();
    _suHedefiKontrol();
    _seviyeKontrol(k.hedefBildirim);
  }

  void _adimHedefiKontrol() {
    final k = veri.kullanici;
    if (k == null || !k.hedefBildirim || !veri.gunlukYuklendi) return;
    final b = veri.bugun;
    if (k.adimHedefi <= 0 || b.adim < k.adimHedefi || b.adimHedefBildirildi) {
      return;
    }
    final km = b.adim * k.adimUzunlugu / 1000;
    veri.gunlukGuncelle(DateTime.now(), {'adimHedefBildirildi': true});
    bildirimServisi.adimHedefiBildir(
      adim: b.adim,
      km: km,
      co2Kg: km * arabaKatsayisi,
    );
  }

  void _suHedefiKontrol() {
    final k = veri.kullanici;
    if (k == null || !k.hedefBildirim || !veri.gunlukYuklendi) return;
    if (k.suHedefiMl <= 0) return;
    final b = veri.bugun;
    if (b.suMl >= k.suHedefiMl && !b.suHedefBildirildi) {
      veri.gunlukGuncelle(DateTime.now(), {'suHedefBildirildi': true});
      bildirimServisi.suHedefiBildir(hedefMl: k.suHedefiMl);
    } else if (b.suMl < k.suHedefiMl && b.suHedefBildirildi) {
      // Su hedefin altına indirilirse ya da hedef yükseltilirse bayrak
      // sıfırlanır; tekrar hedefe ulaşınca bildirim yeniden gider.
      veri.gunlukGuncelle(DateTime.now(), {'suHedefBildirildi': false});
      bildirimServisi.suHedefSifirla();
    }
  }

  /// Seviye atlandıysa: uygulama açıkken kutlama penceresi, arka plandayken
  /// bildirim gösterilir.
  void _seviyeKontrol(bool bildirimAcik) {
    if (!veri.hepsiYuklendi) return;
    final puan = toplamPuan(veri);
    final seviye = toplamSeviye(puan);
    final onceki = _enYuksekSeviye;
    if (onceki != null && seviye <= onceki) return;
    _enYuksekSeviye = seviye;
    if (onceki == null) return; // uygulama yeni açıldı, atlanan seviye yok

    final onde = WidgetsBinding.instance.lifecycleState ==
        AppLifecycleState.resumed;
    if (onde) {
      // Pencere, o an süren ekran çizimi bittikten sonra açılır.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || _kutlamaAcik) return;
        _kutlamaAcik = true;
        await seviyeKutlamasiAc(context, puan);
        _kutlamaAcik = false;
      });
    } else if (bildirimAcik) {
      final s = seviyeBul(puan);
      bildirimServisi.seviyeAtladiBildir(seviyeNo: s.no, seviyeAdi: s.ad);
    }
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

/// Alt menü: Ana Sayfa, Kategoriler, ortada 45° eğik Kayıt Ekle düğmesi,
/// Kazanımlar ve Hesabım.
class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  // Seçili sekmenin sırası. Bu değer değişince ekran yeniden çizilmeli,
  // bu yüzden AnaIskelet StatefulWidget ve değişiklik setState ile yapılıyor.
  int _sekme = 0;

  // late: liste ilk kullanıldığında oluşturulur. Ana sayfadaki orman kartı
  // Kazanımlar sekmesine geçirdiği için setState'e burada ihtiyacı var.
  late final List<Widget> _sayfalar = [
    AnaSayfa(onOrman: () => setState(() => _sekme = 2)),
    const KategorilerEkrani(),
    const KazanimlarEkrani(),
    const HesabimEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack dört sekmeyi de açık tutar, yalnız seçileni gösterir.
      // TickerMode, görünmeyen sekmedeki animasyonları durdurur.
      body: IndexedStack(
        index: _sekme,
        children: [
          for (var i = 0; i < _sayfalar.length; i++)
            TickerMode(enabled: i == _sekme, child: _sayfalar[i]),
        ],
      ),
      bottomNavigationBar: _AltMenu(
        secili: _sekme,
        onSec: (i) => setState(() => _sekme = i),
        onEkle: () => hizliKayitAc(context),
      ),
    );
  }
}

class _AltMenu extends StatelessWidget {
  final int secili;
  final ValueChanged<int> onSec;
  final VoidCallback onEkle;

  const _AltMenu({
    required this.secili,
    required this.onSec,
    required this.onEkle,
  });

  @override
  Widget build(BuildContext context) {
    final koyu = koyuMu(context);
    final zemin = koyu ? const Color(0xFF171C19) : Colors.white;
    final aktifRenk = koyu ? Renkler.adacayi : Renkler.ana;

    return Container(
      decoration: BoxDecoration(
        color: zemin,
        border: Border(top: BorderSide(color: kenarRengi(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: koyu ? 0.25 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _SekmeDugmesi(
                ikon: Icons.home_outlined,
                seciliIkon: Icons.home_rounded,
                etiket: 'Ana Sayfa',
                secili: secili == 0,
                aktifRenk: aktifRenk,
                onTap: () => onSec(0),
              ),
              _SekmeDugmesi(
                ikon: Icons.grid_view_outlined,
                seciliIkon: Icons.grid_view_rounded,
                etiket: 'Kategoriler',
                secili: secili == 1,
                aktifRenk: aktifRenk,
                onTap: () => onSec(1),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onEkle,
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: -20,
                        child: Transform.rotate(
                          angle: math.pi / 4,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Renkler.anaAcik, Renkler.anaKoyu],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: koyu ? Renkler.koyuZemin : Renkler.krem,
                                width: 3.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Renkler.ana.withValues(alpha: 0.38),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Transform.rotate(
                              angle: -math.pi / 4,
                              child: const Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        child: Text(
                          'Kayıt ekle',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: aktifRenk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _SekmeDugmesi(
                ikon: Icons.bar_chart_outlined,
                seciliIkon: Icons.bar_chart_rounded,
                etiket: 'Kazanımlar',
                secili: secili == 2,
                aktifRenk: aktifRenk,
                onTap: () => onSec(2),
              ),
              _SekmeDugmesi(
                ikon: Icons.person_outline_rounded,
                seciliIkon: Icons.person_rounded,
                etiket: 'Hesabım',
                secili: secili == 3,
                aktifRenk: aktifRenk,
                onTap: () => onSec(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SekmeDugmesi extends StatelessWidget {
  final IconData ikon;
  final IconData seciliIkon;
  final String etiket;
  final bool secili;
  final Color aktifRenk;
  final VoidCallback onTap;

  const _SekmeDugmesi({
    required this.ikon,
    required this.seciliIkon,
    required this.etiket,
    required this.secili,
    required this.aktifRenk,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final renk = secili ? aktifRenk : solukRenk(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(secili ? seciliIkon : ikon, color: renk, size: 23),
            const SizedBox(height: 3),
            Text(
              etiket,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: secili ? FontWeight.w800 : FontWeight.w600,
                color: renk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
