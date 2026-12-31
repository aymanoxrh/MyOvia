import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myovia/shared/widgets/common.dart';

void main() {
  testWidgets('MyoviaLogo and ProgressionJours render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              MyoviaLogo(),
              ProgressionJours(dureeJours: 7, joursFaits: 3),
            ],
          ),
        ),
      ),
    );

    expect(find.text('myovia'), findsOneWidget);
    expect(find.byType(ProgressionJours), findsOneWidget);
  });
}
