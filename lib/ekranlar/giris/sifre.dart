import 'package:material_ui/material_ui.dart';

import '../../servisler/auth_servisi.dart';
import '../../tema.dart';

/// Şifresini unutan kullanıcıya sıfırlama bağlantısı gönderir.
class SifreEkrani extends StatefulWidget {
  const SifreEkrani({super.key});

  @override
  State<SifreEkrani> createState() => _SifreEkraniState();
}

class _SifreEkraniState extends State<SifreEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _eposta = TextEditingController();
  final _auth = AuthServisi();

  bool _yukleniyor = false;

  @override
  void dispose() {
    _eposta.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _yukleniyor = true);
    try {
      await _auth.sifreSifirla(_eposta.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bu adrese kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi.',
          ),
        ),
      );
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
        title: const Text('Şifremi unuttum'),
        backgroundColor: Renkler.krem,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Hesabının e-posta adresini yaz, şifreni yenilemen için '
                  'bir bağlantı gönderelim.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _eposta,
                  keyboardType: TextInputType.emailAddress,
                  decoration: alanStili('E-posta', Icons.mail_outline),
                  validator: AuthServisi.epostaKontrol,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _yukleniyor ? null : _gonder,
                  style: buyukButon,
                  child: _yukleniyor
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Bağlantı gönder'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
