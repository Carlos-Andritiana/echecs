import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echecs/main.dart';

void main() {
  testWidgets('menu shows the requested game modes and button styling',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Menu()));

    expect(find.text('ÉCHECS'), findsOneWidget);
    expect(find.byType(CustomPaint), findsNWidgets(2));
    expect(find.text('SOLO'), findsOneWidget);
    expect(find.text('MULTIPLAYER'), findsOneWidget);
    expect(find.text('MODE EN LIGNE'), findsOneWidget);
    expect(find.text('ROI D’OR'), findsNothing);
    expect(find.text('CRÉER EN LIGNE'), findsNothing);
    expect(find.text('REJOINDRE'), findsNothing);
    expect(find.text('Code de la partie'), findsNothing);

    final title = tester.widget<Text>(find.text('ÉCHECS'));
    expect(title.style!.fontSize, 35);
    expect(title.style!.fontFamily, 'EchecsBold');

    final solo = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'SOLO'),
    );
    expect(solo.style!.backgroundColor!.resolve({}), const Color(0xFFFFB000));
    expect(
      solo.style!.shape!.resolve({}),
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
        side: const BorderSide(color: Colors.white24, width: 2),
      ),
    );

    final online = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'MODE EN LIGNE'),
    );
    expect(
      online.style!.backgroundColor!.resolve({}),
      const Color(0xFFFFB52E),
    );
  });
}
