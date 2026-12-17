import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ceyiz_listem/core/services/ads/consent_service.dart';
import 'package:ceyiz_listem/features/settings/presentation/widgets/privacy_options_tile.dart';

void main() {
  const title = 'Reklam tercihleri';

  setUp(() => ConsentService.privacyOptionsRequired.value = false);
  tearDown(() => ConsentService.privacyOptionsRequired.value = false);

  Future<void> pumpTile(
    WidgetTester tester, {
    bool formShown = true,
    VoidCallback? onRefresh,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrivacyOptionsTile(
            cardBuilder: (child) => child,
            showForm: () async => formShown,
            refreshAds: () async => onRefresh?.call(),
          ),
        ),
      ),
    );
  }

  testWidgets('gerekli değilse gizli, gerekli olunca görünür', (tester) async {
    await pumpTile(tester);
    expect(find.text(title), findsNothing);

    ConsentService.privacyOptionsRequired.value = true;
    await tester.pump();
    expect(find.text(title), findsOneWidget);

    ConsentService.privacyOptionsRequired.value = false;
    await tester.pump();
    expect(find.text(title), findsNothing);
  });

  testWidgets('form açılınca reklamlar yenilenir, hata mesajı çıkmaz', (
    tester,
  ) async {
    var refreshed = 0;
    ConsentService.privacyOptionsRequired.value = true;
    await pumpTile(tester, onRefresh: () => refreshed++);

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();

    expect(refreshed, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('form açılamazsa mesaj gösterilir', (tester) async {
    var refreshed = 0;
    ConsentService.privacyOptionsRequired.value = true;
    await pumpTile(tester, formShown: false, onRefresh: () => refreshed++);

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();

    expect(find.textContaining('Reklam tercihleri açılamadı'), findsOneWidget);
    expect(refreshed, 1);
  });
}
