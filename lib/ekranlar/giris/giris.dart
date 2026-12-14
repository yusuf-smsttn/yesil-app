import 'package:material_ui/material_ui.dart';

import '../../servisler/auth_servisi.dart';
import '../../tema.dart';
import '../../widgetlar/ortak.dart';
import '../../widgetlar/uygulama_basligi.dart';
import 'kayit.dart';
import 'sifre.dart';
import 'tanitim.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  final _auth = AuthServisi();

  bool _yukleniyor = false;
  bool _sifreGizli = true;

  @override
  void dispose() {
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _yukleniyor = true);
    try {
      await _auth.girisYap(_eposta.text, _sifre.text);
      // Giriş başarılı olursa OturumKapisi ana sayfayı kendisi açıyor.
    } catch (hata) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthServisi.hataMesaji(hata))),
      );
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  void _ac(Widget ekran) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ekran));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Koyu orman yeşili üst karşılama bloğu
                Kart(
                  renk: Renkler.ana,
                  gecis: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Renkler.ana, Color(0xFF244B34), Color(0xFF173322)],
                  ),
                  yariCap: 30,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'GÜVENLİ OTURUM',
                            style: TextStyle(
                              color: Renkler.adacayiPastel,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const MarkaLogosu(boyut: 52),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hoş geldin',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Yeşil Yaşam ile sağlık ve iyilik yolculuğuna devam et.',
                                  style: TextStyle(
                                    color: Renkler.adacayiPastel,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Yükseltilmiş giriş kartı
                Kart(
                  yariCap: 28,
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _eposta,
                          keyboardType: TextInputType.emailAddress,
                          decoration:
                              alanStili('E-posta', Icons.mail_outline_rounded),
                          validator: AuthServisi.epostaKontrol,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _sifre,
                          obscureText: _sifreGizli,
                          decoration:
                              alanStili('Şifre', Icons.lock_outline_rounded)
                                  .copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _sifreGizli
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                              ),
                              onPressed: () =>
                                  setState(() => _sifreGizli = !_sifreGizli),
                            ),
                          ),
                          validator: (deger) =>
                              (deger == null || deger.isEmpty)
                                  ? 'Şifreni yaz.'
                                  : null,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => _ac(const SifreEkrani()),
                            child: const Text('Şifremi unuttum'),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FilledButton(
                          onPressed: _yukleniyor ? null : _girisYap,
                          style: buyukButon,
                          child: _yukleniyor
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Giriş yap'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Hesabın yok mu?',
                      style: TextStyle(color: solukRenk(context)),
                    ),
                    TextButton(
                      onPressed: () => _ac(const KayitEkrani()),
                      child: const Text(
                        'Kayıt ol',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _ac(const TanitimEkrani()),
                  icon: const Icon(Icons.explore_outlined, size: 17),
                  label: const Text('Yeşil Yaşam nasıl çalışır?'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
