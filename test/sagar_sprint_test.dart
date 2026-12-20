import 'package:flutter_test/flutter_test.dart';
import 'package:lifeloops/models/learning_plan.dart';

void main() {
  group('Sagar Baraily Sprint Tasks (Sprint 3, 4 & 5)', () {
    setUp(() {
      LearningPlanRepository.allPlans.clear();
    });

    test('US31: Start-date and deadline scheduling', () {
      final start = DateTime(2026, 11, 25);
      final deadline = DateTime(2026, 12, 25);

      final plan = LearningPlan(
        id: 'plan-31',
        title: 'Flutter Advanced',
        description: 'Advanced scheduling plan',
        startDate: start,
        deadlineDate: deadline,
      );

      expect(plan.startDate, start);
      expect(plan.deadlineDate, deadline);
    });

    test('US32: Daily time-availability settings', () {
      final plan = LearningPlan(
        id: 'plan-32',
        title: 'Daily Reading',
        description: '30 mins per day',
        dailyTimeMinutes: 45,
      );

      expect(plan.dailyTimeMinutes, 45);
      expect(plan.formattedDailyAvailability, '45 mins/day');

      final plan2 = LearningPlan(
        id: 'plan-32b',
        title: 'Deep Work',
        description: '2 hours per day',
        dailyTimeMinutes: 120,
      );

      expect(plan2.formattedDailyAvailability, '2 hrs/day');
    });

    test('US33: Public and private learning plans', () {
      final publicPlan = LearningPlan(
        id: 'pub-1',
        title: 'Public Data Science Plan',
        description: 'Shared with everyone',
        isPrivate: false,
      );

      final privatePlan = LearningPlan(
        id: 'priv-1',
        title: 'Private Study Group Plan',
        description: 'Only for 5 members',
        isPrivate: true,
        sharedWithCount: 5,
      );

      expect(publicPlan.isPrivate, isFalse);
      expect(privatePlan.isPrivate, isTrue);
      expect(privatePlan.sharedWithCount, 5);
    });

    test('US23: Category filtering', () {
      final planTech = LearningPlan(
        id: 'p-tech',
        title: 'Flutter Basics',
        description: 'Tech plan',
        category: 'Technology',
      );

      final planFitness = LearningPlan(
        id: 'p-fit',
        title: '5K Running Plan',
        description: 'Fitness plan',
        category: 'Fitness',
      );

      LearningPlanRepository.publishPlan(planTech);
      LearningPlanRepository.publishPlan(planFitness);

      expect(LearningPlanRepository.filterByCategory('Technology'), [planTech]);
      expect(LearningPlanRepository.filterByCategory('Fitness'), [planFitness]);
      expect(LearningPlanRepository.filterByCategory('All'), hasLength(2));
    });

    test('US25 & US26: Public activity participation & Plan reuse', () {
      final original = LearningPlan(
        id: 'orig-1',
        title: 'Python for Beginners',
        description: 'Learn Python in 10 days',
        category: 'Technology',
        tasks: [
          PlanTask(id: 't1', title: 'Day 1: Variables', estimatedMinutes: 30),
        ],
      );

      LearningPlanRepository.publishPlan(original);

      // US26: Reuse public plan
      final cloned = LearningPlanRepository.reusePublicPlan(original);
      expect(cloned.title, 'Python for Beginners (Reused)');
      expect(cloned.tasks.single.title, 'Day 1: Variables');
      expect(cloned.tasks.single.isCompleted, isFalse);
    });

    test('US37: Task due dates and time estimates formatting', () {
      final task1 = PlanTask(
        id: 't1',
        title: 'Learn Flutter Widgets',
        dueDate: DateTime(2026, 11, 28),
        estimatedMinutes: 45,
      );

      final task2 = PlanTask(
        id: 't2',
        title: 'Master State Management',
        dueDate: DateTime(2026, 12, 1),
        estimatedMinutes: 150, // 2h 30m
      );

      expect(task1.formattedTimeEstimate, '45m');
      expect(task1.dueDate, DateTime(2026, 11, 28));

      expect(task2.formattedTimeEstimate, '2h 30m');
      expect(task2.dueDate, DateTime(2026, 12, 1));
    });

    test('US39: Learning progress tracking calculation', () {
      final plan = LearningPlan(
        id: 'plan-1',
        title: '30 Days of Code',
        description: 'Daily coding challenge',
        tasks: [
          PlanTask(id: '1', title: 'Day 1', isCompleted: true),
          PlanTask(id: '2', title: 'Day 2', isCompleted: true),
          PlanTask(id: '3', title: 'Day 3', isCompleted: false),
          PlanTask(id: '4', title: 'Day 4', isCompleted: false),
        ],
      );

      expect(plan.totalTaskCount, 4);
      expect(plan.completedTaskCount, 2);
      expect(plan.progressPercentage, 0.5); // 50%

      plan.tasks[2].isCompleted = true;
      expect(plan.completedTaskCount, 3);
      expect(plan.progressPercentage, 0.75); // 75%
    });

    test('US40: Draft plan saving and publishing lifecycle', () {
      final draftPlan = LearningPlan(
        id: 'draft-1',
        title: 'Draft Flutter Masterclass',
        description: 'Unfinished learning plan',
        isDraft: true,
        tasks: [
          PlanTask(id: '1', title: 'Install Flutter', isCompleted: true),
        ],
      );

      // Save draft
      LearningPlanRepository.saveDraft(draftPlan);
      expect(LearningPlanRepository.draftPlans, hasLength(1));
      expect(LearningPlanRepository.publishedPlans, isEmpty);
      expect(LearningPlanRepository.draftPlans.first.isDraft, isTrue);

      // Publish draft
      LearningPlanRepository.publishPlan(draftPlan);
      expect(LearningPlanRepository.draftPlans, isEmpty);
      expect(LearningPlanRepository.publishedPlans, hasLength(1));
      expect(LearningPlanRepository.publishedPlans.first.isDraft, isFalse);
    });
  });
}
