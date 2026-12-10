import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../servisler/auth_servisi.dart';
import '../../tema.dart';

/// Şimdilik yer tutucu. Modüller ve Yaşam Ormanı sonraki adımlarda buraya gelecek.
class AnaSayfa extends StatelessWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthServisi();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeşil Yaşam'),
        backgroundColor: Renkler.krem,
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: auth.cikisYap,
          ),
        ],
      ),
      // userChanges, kayıttan hemen sonra adın gelmesini de yakalıyor.
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          final ad = snapshot.data?.displayName ?? '';
          final selam = ad.isEmpty ? 'Merhaba' : 'Merhaba, $ad';

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selam,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Renkler.ana,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Giriş çalışıyor. Modüller bir sonraki adımda buraya gelecek.',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
