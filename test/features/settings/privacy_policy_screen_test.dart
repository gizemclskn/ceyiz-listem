import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/features/settings/presentation/screens/privacy_policy_screen.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Future<bool> Function(Uri) openUrl,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppColors.light]),
        home: PrivacyPolicyScreen(openUrl: openUrl),
      ),
    );
  }

  testWidgets('bağlantılar doğru bölümleri açar', (tester) async {
    final opened = <Uri>[];
    await pumpScreen(tester, (url) async {
      opened.add(url);
      return true;
    });

    await tester.tap(find.text('Gizlilik Politikası (Türkçe)'));
    await tester.tap(find.text('Privacy Policy (English)'));
    await tester.pumpAndSettle();

    expect(opened.map((u) => u.toString()), [
      '$privacyPolicyUrl#tr',
      '$privacyPolicyUrl#en',
    ]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('bağlantı açılamazsa mesaj gösterilir', (tester) async {
    await pumpScreen(tester, (_) async => false);

    await tester.tap(find.text('Privacy Policy (English)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bağlantı açılamadı'), findsOneWidget);
  });

  testWidgets('açma hata fırlatırsa uygulama çökmez', (tester) async {
    await pumpScreen(tester, (_) async => throw Exception('tarayıcı yok'));

    await tester.tap(find.text('Gizlilik Politikası (Türkçe)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Bağlantı açılamadı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
