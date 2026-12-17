import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/services/ads/consent_service.dart';

/// "Reklam tercihleri" girişi. Yalnızca UMP gizlilik seçeneklerini gerekli
/// gördüğünde görünür.
class PrivacyOptionsTile extends StatefulWidget {
  const PrivacyOptionsTile({
    super.key,
    required this.cardBuilder,
    this.showForm = ConsentService.showPrivacyOptionsForm,
    this.refreshAds = AdService.refreshAfterConsentChange,
  });

  final Widget Function(Widget child) cardBuilder;
  final Future<bool> Function() showForm;
  final Future<void> Function() refreshAds;

  @override
  State<PrivacyOptionsTile> createState() => _PrivacyOptionsTileState();
}

class _PrivacyOptionsTileState extends State<PrivacyOptionsTile> {
  bool _busy = false;

  Future<void> _open() async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final shown = await widget.showForm();
      if (!shown) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Reklam tercihleri açılamadı. İnternet bağlantınızı kontrol '
              'edip tekrar deneyin.',
            ),
          ),
        );
      }
      await widget.refreshAds();
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ConsentService.privacyOptionsRequired,
      builder: (context, isRequired, _) {
        if (!isRequired) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: widget.cardBuilder(
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.tune),
              title: const Text('Reklam tercihleri'),
              subtitle: const Text('Reklam gizliliği ve izin ayarlarını yönet.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _open,
            ),
          ),
        );
      },
    );
  }
}
