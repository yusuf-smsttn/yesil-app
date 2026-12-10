import 'package:material_ui/material_ui.dart';

import '../../servisler/auth_servisi.dart';
import '../../tema.dart';
import '../../widgetlar/uygulama_basligi.dart';
import 'kayit.dart';
import 'sifre.dart';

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
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const UygulamaBasligi(),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _eposta,
                    keyboardType: TextInputType.emailAddress,
                    decoration: alanStili('E-posta', Icons.mail_outline),
                    validator: AuthServisi.epostaKontrol,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _sifre,
                    obscureText: _sifreGizli,
                    decoration: alanStili('Şifre', Icons.lock_outline).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sifreGizli ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _sifreGizli = !_sifreGizli),
                      ),
                    ),
                    validator: (deger) =>
                        (deger == null || deger.isEmpty) ? 'Şifreni yaz.' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _ac(const SifreEkrani()),
                      child: const Text('Şifremi unuttum'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _yukleniyor ? null : _girisYap,
                    style: buyukButon,
                    child: _yukleniyor
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Giriş yap'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Hesabın yok mu?'),
                      TextButton(
                        onPressed: () => _ac(const KayitEkrani()),
                        child: const Text('Kayıt ol'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
