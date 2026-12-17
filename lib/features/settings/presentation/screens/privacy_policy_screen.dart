import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

const privacyPolicyUrl =
    'https://gizemcaliskandev.github.io/ceyiz-listem-privacy/';
const privacyContactEmail = 'gizemcaliskan.dev@gmail.com';

Future<bool> _openExternally(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Gizlilik özetini gösterir ve yayındaki politikaya bağlantı verir.
///
/// Özet çevrimdışı okunabilir; asıl metin [privacyPolicyUrl] adresindedir.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key, this.openUrl = _openExternally});

  final Future<bool> Function(Uri url) openUrl;

  static const _sections = <(String, String)>[
    (
      'Listeleriniz',
      'Kategori, ürün ve bütçe bilgileriniz cihazınızda yerel olarak (Hive) '
          'saklanır; geliştiricinin sunucularına gönderilmez. Ayarlar '
          'ekranındaki "Verileri sıfırla" seçeneği oluşturduğunuz '
          'kategorileri, eklediğiniz ürünleri ve bütçe bilgilerinizi '
          'sıfırlar; varsayılan kategori ve ürünler yeniden oluşturulur.',
    ),
    (
      'Reklamlar',
      'Uygulama, üçüncü taraf reklam SDK\'sı olarak Google AdMob kullanır. '
          'AdMob; reklam veya cihaz kimliği, IP adresi, reklam etkileşimleri '
          've tanılama bilgileri gibi verileri Google\'ın gizlilik politikası '
          'kapsamında işleyebilir.',
    ),
  ];

  Future<void> _open(BuildContext context, String section) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await openUrl(Uri.parse('$privacyPolicyUrl#$section'));
    } catch (_) {
      // Aşağıdaki mesajla bildirilir.
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Bağlantı açılamadı. Lütfen daha sonra tekrar deneyin.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = textTheme.bodyLarge?.copyWith(color: colors.inkSoft);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: textTheme.titleMedium),
    );

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(title: const Text('Gizlilik Politikası')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            for (final (title, body) in _sections) ...[
              heading(title),
              Text(body, style: bodyStyle),
              const SizedBox(height: 20),
            ],
            heading('Politikanın tamamı'),
            OutlinedButton(
              onPressed: () => _open(context, 'tr'),
              child: const Text('Gizlilik Politikası (Türkçe)'),
            ),
            OutlinedButton(
              onPressed: () => _open(context, 'en'),
              child: const Text('Privacy Policy (English)'),
            ),
            const SizedBox(height: 8),
            SelectableText(privacyPolicyUrl, style: bodyStyle),
            const SizedBox(height: 20),
            heading('İletişim'),
            SelectableText(privacyContactEmail, style: bodyStyle),
          ],
        ),
      ),
    );
  }
}
