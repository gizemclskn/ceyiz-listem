import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';

const privacyPolicyUrl =
    'https://gizemcaliskandev.github.io/ceyiz-listem-privacy/';
const privacyContactEmail = 'gizemcaliskan.dev@gmail.com';

Future<bool> _openInApp(Uri url) =>
    launchUrl(url, mode: LaunchMode.inAppBrowserView);

/// Gizlilik özetini gösterir ve yayındaki politikaya bağlantı verir.
///
/// Özet çevrimdışı okunabilir; asıl metin [privacyPolicyUrl] adresindedir.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key, this.openUrl = _openInApp});

  final Future<bool> Function(Uri url) openUrl;

  static const _sections = <(String, String)>[
    (
      'Listeleriniz',
      'Kategori, ürün ve bütçe bilgileriniz cihazınızda yerel olarak '
          'saklanır; geliştiricinin sunucularına gönderilmez. Ayarlar '
          'ekranındaki "Verileri sıfırla" seçeneği oluşturduğunuz '
          'kategorileri, eklediğiniz ürünleri ve bütçe bilgilerinizi '
          'sıfırlar; varsayılan kategori ve ürünler yeniden oluşturulur.',
    ),
    (
      'Reklamlar',
      'Uygulama, reklam göstermek için Google AdMob kullanır. Google; '
          'IP adresi ve buradan tahmin edilebilen yaklaşık konum, reklam '
          'veya cihaz kimlikleri, uygulama açılışı, dokunma ve video '
          'izleme gibi etkileşimler, görülen reklamlar ile tanılama ve '
          'performans verilerini işleyebilir. Bu veriler reklam sunma ve '
          'ölçme, analiz, dolandırıcılığı önleme ve izin verilen durumlarda '
          'reklamları kişiselleştirme için kullanılabilir.',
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

  Future<void> _sendEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'mailto', path: privacyContactEmail));
    } catch (_) {
      // Aşağıdaki mesajla bildirilir.
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'E-posta uygulaması açılamadı. Bize $privacyContactEmail '
            'adresinden ulaşabilirsiniz.',
          ),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: textTheme.titleMedium),
    );

    Widget card(List<Widget> children) => Material(
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.border, width: 0.5),
        borderRadius: AppTheme.signatureRadius,
      ),
      child: Column(children: children),
    );

    Widget link({
      required IconData icon,
      required String title,
      required VoidCallback onTap,
      String? subtitle,
    }) => ListTile(
      leading: Icon(icon, color: colors.terracottaDark),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(title: const Text('Gizlilik Politikası')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                for (final (title, body) in _sections) ...[
                  heading(title),
                  Text(body, style: bodyStyle),
                  const SizedBox(height: 24),
                ],
                heading('Politikanın tamamı'),
                card([
                  link(
                    icon: Icons.description_outlined,
                    title: 'Gizlilik Politikası (Türkçe)',
                    onTap: () => _open(context, 'tr'),
                  ),
                  Divider(height: 1, color: colors.border),
                  link(
                    icon: Icons.language,
                    title: 'Privacy Policy (English)',
                    onTap: () => _open(context, 'en'),
                  ),
                ]),
                const SizedBox(height: 24),
                heading('İletişim'),
                card([
                  link(
                    icon: Icons.mail_outline,
                    title: 'E-posta gönder',
                    subtitle: privacyContactEmail,
                    onTap: () => _sendEmail(context),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
