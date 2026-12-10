import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Giriş ve kayıt ekranlarının üstündeki logo, ad ve slogan.
class UygulamaBasligi extends StatelessWidget {
  const UygulamaBasligi({super.key});

  @override
  Widget build(BuildContext context) {
    final yazilar = Theme.of(context).textTheme;

    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: Renkler.ana,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(Icons.eco, color: Colors.white, size: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Yeşil Yaşam',
          style: yazilar.headlineMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Kendine, doğaya ve topluma katkını takip et',
          textAlign: TextAlign.center,
          style: yazilar.bodyMedium?.copyWith(color: solukRenk(context)),
        ),
      ],
    );
  }
}
