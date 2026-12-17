import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseParagraph, LicenseRegistry;
import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

const _fontNames = ['Fraunces', 'Inter'];

/// Açık kaynak lisanslarını tek sütunlu bir liste olarak gösterir.
///
/// İçerik Flutter'ın [LicenseRegistry] kayıtlarından gelir.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final Future<Map<String, List<LicenseEntry>>> _licenses = _load();

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final result = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        (result[package] ??= []).add(entry);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(title: const Text('Açık kaynak lisansları')),
      body: FutureBuilder<Map<String, List<LicenseEntry>>>(
        future: _licenses,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Lisanslar yüklenemedi.'));
          }
          final licenses = snapshot.data;
          if (licenses == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final fonts = _fontNames.where(licenses.containsKey).toList();
          final packages =
              licenses.keys.where((name) => !_fontNames.contains(name)).toList()
                ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          final rows = <String>[
            if (fonts.isNotEmpty) ...['YAZI TİPLERİ', ...fonts],
            if (packages.isNotEmpty) ...['KÜTÜPHANELER', ...packages],
          ];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final name = rows[index];
                  final entries = licenses[name];
                  if (entries == null) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 6),
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.label,
                          letterSpacing: 0.5,
                        ),
                      ),
                    );
                  }
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _LicenseDetailScreen(name: name, entries: entries),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LicenseDetailScreen extends StatelessWidget {
  const _LicenseDetailScreen({required this.name, required this.entries});

  final String name;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final paragraphs = <LicenseParagraph?>[
      for (final (index, entry) in entries.indexed) ...[
        if (index > 0) null,
        ...entry.paragraphs,
      ],
    ];

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(title: Text(name)),
      body: SelectionArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: paragraphs.length,
              itemBuilder: (context, index) {
                final paragraph = paragraphs[index];
                if (paragraph == null) return const Divider(height: 40);

                final centered =
                    paragraph.indent == LicenseParagraph.centeredIndent;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: 12,
                    left: centered ? 0 : 12.0 * paragraph.indent,
                  ),
                  child: Text(
                    paragraph.text,
                    textAlign: centered ? TextAlign.center : TextAlign.start,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
