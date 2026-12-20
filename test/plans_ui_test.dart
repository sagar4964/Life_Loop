import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_loop/features/plans/plan.dart';
import 'package:life_loop/features/plans/plan_editor.dart';

import 'test_support.dart';
import 'ui_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create personal plan flow: title, goal, description, save, and reopen detail', (tester) async {
    await prepare(tester);
    final state = await makeController();
    await tester.pumpWidget(app(state));
    await settle(tester);

    // Navigate to Create tab
    await createTab(tester);

    expect(find.text('Personal learning plan'), findsOneWidget);
    expect(find.text('Group learning plan'), findsOneWidget);

    // Tap Personal learning plan
    await tester.tap(find.text('Personal learning plan'));
    await settle(tester);

    expect(find.text('Create Personal Plan'), findsOneWidget);

    // Try submitting empty fields
    await tester.tap(find.byKey(const Key('save-plan')));
    await settle(tester);
    expect(find.text('Enter a title.'), findsOneWidget);

    // Fill title, goal, and description
    await tester.enterText(
      find.byKey(const Key('plan-title')),
      ' Learn Dart Basics ',
    );
    await tester.enterText(
      find.byKey(const Key('plan-goal')),
      ' Understand Dart classes and objects. ',
    );
    await tester.enterText(
      find.byKey(const Key('plan-description')),
      ' Practise with small examples after class. ',
    );
    tester.testTextInput.hide();
    await settle(tester);

    // Save plan
    await tester.tap(find.byKey(const Key('save-plan')));
    await settle(tester);

    // Navigates to detail view
    expect(find.text('Personal Learning Plan'), findsOneWidget);
    expect(find.text('Learn Dart Basics'), findsOneWidget);
    expect(find.text('Understand Dart classes and objects.'), findsOneWidget);
    expect(find.text('Practise with small examples after class.'), findsOneWidget);
    expect(find.text('Not started'), findsNWidgets(2));

    // Pop back to feed
    tester.binding.handlePopRoute();
    await settle(tester);

    // Verify saved plan is present in personal plans filter
    await tester.ensureVisible(find.text('Personal Plans'));
    await tester.tap(find.text('Personal Plans'));
    await settle(tester);

    expect(find.text('Learn Dart Basics'), findsOneWidget);
    expect(find.text('Goal: Understand Dart classes and objects.'), findsOneWidget);
    expect(find.text('Personal Plan'), findsOneWidget);
  });

  testWidgets('create group plan flow: title, goal, description, group label, and member count display', (tester) async {
    await prepare(tester);
    final state = await makeController();
    await tester.pumpWidget(app(state));
    await settle(tester);

    // Navigate to Create tab
    await createTab(tester);

    // Tap Group learning plan
    await tester.tap(find.text('Group learning plan'));
    await settle(tester);

    expect(find.text('Create Group Plan'), findsOneWidget);

    // Fill title, goal, and description
    await tester.enterText(
      find.byKey(const Key('plan-title')),
      'Learn Flutter Together',
    );
    await tester.enterText(
      find.byKey(const Key('plan-goal')),
      'Build a simple Flutter screen together.',
    );
    await tester.enterText(
      find.byKey(const Key('plan-description')),
      'Practise using widgets as a group.',
    );
    tester.testTextInput.hide();
    await settle(tester);

    // Save group plan
    await tester.tap(find.byKey(const Key('save-plan')));
    await settle(tester);

    // Navigates to group plan detail
    expect(find.text('Group Learning Plan'), findsOneWidget);
    expect(find.text('Learn Flutter Together'), findsOneWidget);
    expect(find.text('Build a simple Flutter screen together.'), findsOneWidget);
    expect(find.text('Practise using widgets as a group.'), findsOneWidget);
    expect(find.text('1 member (You)'), findsOneWidget);

    // Pop back to feed
    tester.binding.handlePopRoute();
    await settle(tester);

    // Filter by Group Plans
    await tester.ensureVisible(find.text('Group Plans'));
    await tester.tap(find.text('Group Plans'));
    await settle(tester);

    expect(find.text('Learn Flutter Together'), findsOneWidget);
    expect(find.text('Goal: Build a simple Flutter screen together.'), findsOneWidget);
    expect(find.text('Group Plan'), findsOneWidget);
    expect(find.text('1 member'), findsOneWidget);
  });

  testWidgets('edit goal and description on personal plan updates detail and list view', (tester) async {
    await prepare(tester);
    final state = await makeController();
    final created = await state.createPlan(
      type: PlanType.personal,
      title: 'Learn Dart Basics',
      goal: 'Understand Dart classes and objects.',
      description: 'Practise with small examples after class.',
    );

    await tester.pumpWidget(app(state));
    await settle(tester);

    // Open Personal Plans filter and tap card to view detail
    await tester.ensureVisible(find.text('Personal Plans'));
    await tester.tap(find.text('Personal Plans'));
    await settle(tester);

    await tester.tap(find.text('Learn Dart Basics'));
    await settle(tester);

    expect(find.text('Understand Dart classes and objects.'), findsOneWidget);

    // Tap Edit goal and description button
    await tester.tap(find.byKey(const Key('edit-plan')));
    await settle(tester);

    expect(find.text('Edit Learning Plan'), findsOneWidget);

    // Verify prefilled values
    final goalField = tester.widget<TextFormField>(find.byKey(const Key('plan-goal')));
    expect(goalField.controller!.text, 'Understand Dart classes and objects.');

    // Modify goal and description
    await tester.enterText(
      find.byKey(const Key('plan-goal')),
      'Master Dart OOP and Mixins.',
    );
    await tester.enterText(
      find.byKey(const Key('plan-description')),
      'Advanced practice exercises.',
    );
    tester.testTextInput.hide();
    await settle(tester);

    // Save changes
    await tester.tap(find.byKey(const Key('save-plan')));
    await settle(tester);

    // Detail screen immediately shows updated values
    expect(find.text('Master Dart OOP and Mixins.'), findsOneWidget);
    expect(find.text('Advanced practice exercises.'), findsOneWidget);

    expect(state.planById(created.id).goal, 'Master Dart OOP and Mixins.');
  });

  testWidgets('clearing optional description in editor removes description from plan', (tester) async {
    await prepare(tester);
    final state = await makeController();
    await state.createPlan(
      type: PlanType.personal,
      title: 'Study Session',
      goal: 'Learn State Management',
      description: 'Temporary notes to clear',
    );

    await tester.pumpWidget(app(state));
    await settle(tester);

    await tester.ensureVisible(find.text('Personal Plans'));
    await tester.tap(find.text('Personal Plans'));
    await settle(tester);

    await tester.tap(find.text('Study Session'));
    await settle(tester);

    expect(find.text('Temporary notes to clear'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-plan')));
    await settle(tester);

    // Clear description
    await tester.enterText(find.byKey(const Key('plan-description')), '');
    tester.testTextInput.hide();
    await settle(tester);

    await tester.tap(find.byKey(const Key('save-plan')));
    await settle(tester);

    expect(find.text('Temporary notes to clear'), findsNothing);
    expect(state.plans.single.description, isEmpty);
  });

  testWidgets('discarding unsaved changes on cancel/back confirmation leaves original values', (tester) async {
    await prepare(tester);
    final state = await makeController();
    await state.createPlan(
      type: PlanType.personal,
      title: 'Learn Dart Basics',
      goal: 'Original Goal',
      description: 'Original Description',
    );

    await tester.pumpWidget(app(state));
    await settle(tester);

    await tester.ensureVisible(find.text('Personal Plans'));
    await tester.tap(find.text('Personal Plans'));
    await settle(tester);

    await tester.tap(find.text('Learn Dart Basics'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('edit-plan')));
    await settle(tester);

    // Type changes
    await tester.enterText(find.byKey(const Key('plan-goal')), 'Unsaved Modified Goal');
    tester.testTextInput.hide();
    await settle(tester);

    // Pop route (back button)
    tester.binding.handlePopRoute();
    await settle(tester);

    // Discard confirmation dialog pops up
    expect(find.text('Discard changes?'), findsOneWidget);

    // Tap Discard
    await tester.tap(find.text('Discard'));
    await settle(tester);

    // Back on detail screen with original goal intact
    expect(find.text('Original Goal'), findsOneWidget);
    expect(state.plans.single.goal, 'Original Goal');
  });

  testWidgets('form remains usable on Pixel 7 with narrow layout and enlarged text', (tester) async {
    await prepare(tester, scale: 1.3, width: 360);
    final state = await makeController();

    await tester.pumpWidget(
      screen(state, const LearningPlanEditor(initialType: PlanType.personal)),
    );
    await settle(tester);

    expect(find.text('Create Personal Plan'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await settle(tester);

    expect(tester.takeException(), isNull);
  });
}
