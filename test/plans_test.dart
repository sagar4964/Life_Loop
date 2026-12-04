import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_loop/features/plans/plan.dart';
import 'package:life_loop/features/plans/plan_store.dart';
import 'package:life_loop/features/posts/post.dart';
import 'package:life_loop/features/posts/posts_controller.dart';

import 'test_support.dart';

Future<PostsController> makePlanController({
  MemoryPostStore? postStore,
  MemoryPlanStore? planStore,
  PostAuthor? user,
}) async {
  final controller = PostsController(
    store: postStore ?? MemoryPostStore(),
    planStore: planStore ?? MemoryPlanStore(),
    currentUser: user ?? testUser,
  );
  await controller.initialize();
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('create personal plan with valid title, goal, description, neutral status and no group members', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    final plan = await controller.createPlan(
      type: PlanType.personal,
      title: ' Learn Dart Basics ',
      goal: ' Understand Dart classes and objects. ',
      description: ' Practise with small examples after class. ',
    );

    expect(plan.title, 'Learn Dart Basics');
    expect(plan.goal, 'Understand Dart classes and objects.');
    expect(plan.description, 'Practise with small examples after class.');
    expect(plan.type, PlanType.personal);
    expect(plan.isPersonal, isTrue);
    expect(plan.isGroup, isFalse);
    expect(plan.status, 'not_started');
    expect(plan.tasks, isEmpty);
    expect(plan.members, isEmpty);
    expect(plan.creator.id, testUser.id);
    expect(plan.creator.name, 'You');

    final reloaded = await makePlanController(planStore: planStore);
    expect(reloaded.plans.length, 1);
    expect(reloaded.personalPlans.length, 1);
    expect(reloaded.groupPlans, isEmpty);
    expect(reloaded.plans.single.title, 'Learn Dart Basics');
    expect(reloaded.plans.single.goal, 'Understand Dart classes and objects.');
  });

  test('create group plan with valid data and creator as initial member', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    final plan = await controller.createPlan(
      type: PlanType.group,
      title: ' Learn Flutter Together ',
      goal: ' Build a simple Flutter screen together. ',
      description: ' Practise using widgets as a group. ',
    );

    expect(plan.title, 'Learn Flutter Together');
    expect(plan.goal, 'Build a simple Flutter screen together.');
    expect(plan.description, 'Practise using widgets as a group.');
    expect(plan.type, PlanType.group);
    expect(plan.isGroup, isTrue);
    expect(plan.status, 'not_started');
    expect(plan.tasks, isEmpty);
    expect(plan.members, equals([testUser.id]));
    expect(plan.members.length, 1);

    final reloaded = await makePlanController(planStore: planStore);
    expect(reloaded.plans.length, 1);
    expect(reloaded.groupPlans.length, 1);
    expect(reloaded.personalPlans, isEmpty);
    expect(reloaded.groupPlans.single.members, equals([testUser.id]));
  });

  test('reject empty and whitespace-only required title or goal fields', () async {
    final controller = await makePlanController();

    // Empty title
    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: '   ',
        goal: 'Valid goal',
      ),
      throwsA(isA<PostFailure>()),
    );

    // Empty goal
    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: 'Valid Title',
        goal: '   ',
      ),
      throwsA(isA<PostFailure>()),
    );

    expect(controller.plans, isEmpty);
  });

  test('reject oversized title, goal, and description field limits', () async {
    final controller = await makePlanController();

    // Oversized title (>100)
    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: 'a' * 101,
        goal: 'Valid goal',
      ),
      throwsA(isA<PostFailure>()),
    );

    // Oversized goal (>200)
    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: 'Valid Title',
        goal: 'b' * 201,
      ),
      throwsA(isA<PostFailure>()),
    );

    // Oversized description (>1000)
    await expectLater(
      controller.createPlan(
        type: PlanType.group,
        title: 'Valid Title',
        goal: 'Valid goal',
        description: 'c' * 1001,
      ),
      throwsA(isA<PostFailure>()),
    );

    expect(controller.plans, isEmpty);
  });

  test('edit goal and description updates existing record by ID without creating duplicates', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    final created = await controller.createPlan(
      type: PlanType.personal,
      title: 'Learn Dart Basics',
      goal: 'Original Goal',
      description: 'Original Description',
    );

    expect(controller.plans.length, 1);

    final updated = await controller.updatePlan(
      id: created.id,
      title: 'Learn Dart Basics',
      goal: 'Updated Goal Statement',
      description: 'Updated Description Notes',
    );

    expect(updated.id, created.id);
    expect(updated.goal, 'Updated Goal Statement');
    expect(updated.description, 'Updated Description Notes');
    expect(updated.updatedAt, isNotNull);

    expect(controller.plans.length, 1);
    expect(controller.plans.single.goal, 'Updated Goal Statement');

    final reloaded = await makePlanController(planStore: planStore);
    expect(reloaded.plans.length, 1);
    expect(reloaded.plans.single.goal, 'Updated Goal Statement');
  });

  test('edit group plan preserves members, creator, and group type', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    final created = await controller.createPlan(
      type: PlanType.group,
      title: 'Learn Flutter Together',
      goal: 'Initial Goal',
      description: 'Initial Description',
    );

    final updated = await controller.updatePlan(
      id: created.id,
      title: 'Learn Flutter Together',
      goal: 'Revised Flutter Goal',
      description: 'Revised Flutter Description',
    );

    expect(updated.type, PlanType.group);
    expect(updated.members, equals([testUser.id]));
    expect(updated.creator.id, testUser.id);
    expect(updated.goal, 'Revised Flutter Goal');

    final reloaded = await makePlanController(planStore: planStore);
    expect(reloaded.groupPlans.single.members, equals([testUser.id]));
    expect(reloaded.groupPlans.single.goal, 'Revised Flutter Goal');
  });

  test('clearing optional description updates record and remains cleared on reload', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    final created = await controller.createPlan(
      type: PlanType.personal,
      title: 'Study Session',
      goal: 'Learn State Management',
      description: 'Temporary description',
    );

    await controller.updatePlan(
      id: created.id,
      title: 'Study Session',
      goal: 'Learn State Management',
      description: '',
    );

    expect(controller.plans.single.description, isEmpty);

    final reloaded = await makePlanController(planStore: planStore);
    expect(reloaded.plans.single.description, isEmpty);
  });

  test('unauthorized edit attempt by non-creator is rejected', () async {
    final planStore = MemoryPlanStore();
    final ownerController = await makePlanController(
      planStore: planStore,
      user: const PostAuthor(id: 'owner_user', name: 'Owner'),
    );

    final created = await ownerController.createPlan(
      type: PlanType.personal,
      title: 'Owner Plan',
      goal: 'Owner Goal',
    );

    final unauthorizedController = await makePlanController(
      planStore: planStore,
      user: const PostAuthor(id: 'other_user', name: 'Stranger'),
    );

    await expectLater(
      unauthorizedController.updatePlan(
        id: created.id,
        title: 'Owner Plan',
        goal: 'Hacked Goal',
      ),
      throwsA(isA<PostFailure>()),
    );

    expect(ownerController.plans.single.goal, 'Owner Goal');
  });

  test('repeated save taps while pending block duplicate writes', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    planStore.gate = Completer<void>();
    final firstSave = controller.createPlan(
      type: PlanType.personal,
      title: 'First Plan',
      goal: 'First Goal',
    );

    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: 'Second Plan',
        goal: 'Second Goal',
      ),
      throwsA(isA<PostFailure>()),
    );

    planStore.gate!.complete();
    await firstSave;

    expect(controller.plans.length, 1);
    expect(controller.plans.single.title, 'First Plan');
  });

  test('failed save leaves no phantom plan and allows clean retry', () async {
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(planStore: planStore);

    planStore.fail = true;
    await expectLater(
      controller.createPlan(
        type: PlanType.personal,
        title: 'Draft Plan',
        goal: 'Draft Goal',
      ),
      throwsA(isA<PostFailure>()),
    );
    expect(controller.plans, isEmpty);

    planStore.fail = false;
    final saved = await controller.createPlan(
      type: PlanType.personal,
      title: 'Draft Plan',
      goal: 'Draft Goal',
    );
    expect(saved.title, 'Draft Plan');
    expect(controller.plans.length, 1);
  });

  test('file plan store survives reopening and safely handles older missing goal fields', () async {
    final dir = await Directory.systemTemp.createTemp('lifeloop-plans-');
    addTearDown(() => dir.delete(recursive: true));

    final fileStore = FilePlanStore(dir, currentUser: testUser);
    final controller = PostsController(
      store: MemoryPostStore(),
      planStore: fileStore,
      currentUser: testUser,
    );
    await controller.initialize();

    await controller.createPlan(
      type: PlanType.personal,
      title: 'Personal Study',
      goal: 'Understand Async Programming',
    );

    final restored = PostsController(
      store: MemoryPostStore(),
      planStore: FilePlanStore(dir, currentUser: testUser),
      currentUser: testUser,
    );
    await restored.initialize();

    expect(restored.plans.length, 1);
    expect(restored.personalPlans.single.goal, 'Understand Async Programming');

    // Legacy plan JSON without goal field
    final legacyJson = {
      'schemaVersion': 1,
      'plans': [
        {
          'id': 'old_1',
          'title': 'Legacy Plan Title',
          'creatorId': 'user1',
          'creatorName': 'Old User',
          'createdAt': '2026-01-01T10:00:00.000Z',
          'type': 'group',
        }
      ]
    };

    final plansFile = File('${dir.path}/plans.json');
    await plansFile.writeAsString(jsonEncode(legacyJson));

    final legacyRestored = PostsController(
      store: MemoryPostStore(),
      planStore: FilePlanStore(dir, currentUser: testUser),
      currentUser: testUser,
    );
    await legacyRestored.initialize();

    final legacyPlan = legacyRestored.plans.single;
    expect(legacyPlan.title, 'Legacy Plan Title');
    expect(legacyPlan.goal, isEmpty);
    expect(legacyPlan.status, 'not_started');
  });

  test('plan writes do not interfere with post persistence', () async {
    final postStore = MemoryPostStore();
    final planStore = MemoryPlanStore();
    final controller = await makePlanController(
      postStore: postStore,
      planStore: planStore,
    );

    await controller.create(
      kind: PostKind.text,
      body: 'A regular post',
    );
    await controller.createPlan(
      type: PlanType.personal,
      title: 'A learning plan',
      goal: 'A goal',
    );

    expect(controller.posts.length, 1);
    expect(controller.plans.length, 1);
    expect(controller.posts.single.body, 'A regular post');
    expect(controller.plans.single.title, 'A learning plan');
  });
}
