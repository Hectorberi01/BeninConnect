import 'package:beninconnect/core/theme/app_theme.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppButton affiche son libellé et réagit à l\'appui', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AppButton(label: 'Se connecter', onPressed: () => taps++)),
      ),
    );

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('AppButton en chargement ignore les appuis', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AppButton(label: 'Envoyer', loading: true, onPressed: () => taps++)),
      ),
    );

    await tester.tap(find.text('Envoyer'));
    await tester.pump();

    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
