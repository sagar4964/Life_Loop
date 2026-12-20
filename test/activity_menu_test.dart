import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_loop/features/learning_plans/screens/activity_menu.dart';
import 'package:life_loop/features/learning_plans/screens/draft_plans_screen.dart';

void main() {
  testWidgets('Activity menu opens scheduled drafts', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ActivityMenu()));
    expect(find.text('Challenge feed'), findsOneWidget);
    await tester.tap(find.text('Drafts (0)'));
    await tester.pumpAndSettle();
    expect(find.byType(DraftPlansScreen), findsOneWidget);
  });
}
