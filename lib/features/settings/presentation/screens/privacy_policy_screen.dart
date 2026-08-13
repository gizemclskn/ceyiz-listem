import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Gizlilik politikası metnini gösteren salt-okunur ekran.
///
/// İçerik yer tutucudur — nihai hukuki metin onaylanınca [_sections]
/// listesi güncellenmelidir.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <_PrivacySection>[
    _PrivacySection(
      title: 'Topladığımız Veriler',
      body:
          'Çeyiz Listem, girdiğiniz kategori, ürün ve bütçe bilgilerini '
          'yalnızca cihazınızda yerel olarak saklar. Bu veriler herhangi '
          'bir sunucuya gönderilmez.',
    ),
    _PrivacySection(
      title: 'Verilerin Kullanımı',
      body:
          'Kaydettiğiniz bilgiler yalnızca uygulama içinde ilerleme ve '
          'bütçe özetlerini hesaplamak için kullanılır.',
    ),
    _PrivacySection(
      title: 'Verilerin Saklanması',
      body:
          'Tüm veriler cihazınızdaki yerel depolamada tutulur. Ayarlar '
          'ekranındaki "Verileri sıfırla" seçeneğiyle bu verileri '
          'istediğiniz zaman kalıcı olarak silebilirsiniz.',
    ),
    _PrivacySection(
      title: 'İletişim',
      body:
          'Gizlilikle ilgili sorularınız için uygulama mağazasındaki '
          'geliştirici iletişim bilgilerini kullanabilirsiniz.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(title: const Text('Gizlilik Politikası')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          itemCount: _sections.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final section = _sections[index];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  section.body,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: colors.inkSoft),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PrivacySection {
  const _PrivacySection({required this.title, required this.body});

  final String title;
  final String body;
}
