import 'package:material_ui/material_ui.dart';

import '../../servisler/auth_servisi.dart';
import '../../tema.dart';

class KayitEkrani extends StatefulWidget {
  const KayitEkrani({super.key});

  @override
  State<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends State<KayitEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  final _sifreTekrar = TextEditingController();
  final _auth = AuthServisi();

  bool _yukleniyor = false;
  bool _sifreGizli = true;

  @override
  void dispose() {
    _ad.dispose();
    _eposta.dispose();
    _sifre.dispose();
    _sifreTekrar.dispose();
    super.dispose();
  }

  Future<void> _kayitOl() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _yukleniyor = true);
    try {
      await _auth.kayitOl(_ad.text, _eposta.text, _sifre.text);
      if (!mounted) return;
      // Hesap açılınca kullanıcı giriş yapmış sayılıyor.
      // Bu ekranı kapatınca altta ana sayfa görünüyor.
      Navigator.of(context).pop();
    } catch (hata) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthServisi.hataMesaji(hata))),
      );
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kayıt ol'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _ad,
                  textCapitalization: TextCapitalization.words,
                  decoration: alanStili('Adın', Icons.person_outline),
                  validator: (deger) => (deger == null || deger.trim().isEmpty)
                      ? 'Adını yaz.'
                      : null,
                ),
                const SizedBox(height: 12),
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
                  validator: (deger) => (deger == null || deger.length < 6)
                      ? 'Şifre en az 6 karakter olmalı.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sifreTekrar,
                  obscureText: _sifreGizli,
                  decoration: alanStili('Şifre (tekrar)', Icons.lock_outline),
                  validator: (deger) =>
                      deger != _sifre.text ? 'Şifreler aynı değil.' : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _yukleniyor ? null : _kayitOl,
                  style: buyukButon,
                  child: _yukleniyor
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Hesap oluştur'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
