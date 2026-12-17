import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';
import 'package:ceyiz_listem/features/settings/presentation/providers/settings_controller_provider.dart';
import 'package:ceyiz_listem/features/settings/presentation/providers/theme_mode_provider.dart';
import 'package:ceyiz_listem/features/settings/presentation/screens/licenses_screen.dart';
import 'package:ceyiz_listem/features/settings/presentation/widgets/privacy_options_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: colors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          children: [
            Text('Ayarlar', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            const _SectionLabel('GÖRÜNÜM'),
            const SizedBox(height: 10),
            _SettingsCard(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Karanlık Mod'),
                value: themeMode == ThemeMode.dark,
                activeThumbColor: colors.terracottaDark,
                onChanged: (isDark) {
                  ref.read(themeModeProvider.notifier).setDarkMode(isDark);
                },
              ),
            ),
            const SizedBox(height: 24),
            const _SectionLabel('VERİLER'),
            const SizedBox(height: 10),
            _SettingsCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, color: colors.dangerText),
                title: const Text('Verileri sıfırla'),
                subtitle: const Text(
                  'Listeleriniz ve bütçeniz sıfırlanır; varsayılan kategori '
                  've ürünler geri yüklenir.',
                ),
                onTap: () => _confirmReset(context, ref),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionLabel('HAKKINDA'),
            const SizedBox(height: 10),
            _SettingsCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Gizlilik Politikası'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/privacy'),
              ),
            ),
            const SizedBox(height: 10),
            _SettingsCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: const Text('Açık kaynak lisansları'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LicensesScreen(),
                  ),
                ),
              ),
            ),
            // AB/İngiltere gibi bölgelerde zorunlu "Reklam tercihleri" girişi.
            PrivacyOptionsTile(
              cardBuilder: (child) => _SettingsCard(child: child),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final colors = context.colors;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verileri sıfırla'),
        content: const Text(
          'Oluşturduğunuz kategoriler, eklediğiniz ürünler ve bütçe '
          'bilgileriniz sıfırlanır. Uygulama varsayılan kategoriler ve '
          'ürünlerle yeniden başlatılır. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Sıfırla', style: TextStyle(color: colors.dangerText)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(settingsControllerProvider).resetAllData();

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Veriler sıfırlandı.')));
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.colors.label,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppTheme.signatureRadius,
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: child,
    );
  }
}
