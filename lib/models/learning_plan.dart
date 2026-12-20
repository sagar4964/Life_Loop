/// US37: Task item with title, completion status, due date, and estimated time.
class PlanTask {
  PlanTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
    this.estimatedMinutes,
  });

  final String id;
  String title;
  bool isCompleted;
  DateTime? dueDate;
  int? estimatedMinutes; // in minutes

  String get formattedTimeEstimate {
    if (estimatedMinutes == null || estimatedMinutes! <= 0) return 'No est.';
    if (estimatedMinutes! < 60) return '${estimatedMinutes}m';
    final hours = estimatedMinutes! ~/ 60;
    final mins = estimatedMinutes! % 60;
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
    'dueDate': dueDate?.toIso8601String(),
    'estimatedMinutes': estimatedMinutes,
  };

  factory PlanTask.fromJson(Map<String, dynamic> json) => PlanTask(
    id: json['id'] as String,
    title: json['title'] as String,
    isCompleted: json['isCompleted'] as bool? ?? false,
    dueDate: json['dueDate'] == null ? null : DateTime.tryParse(json['dueDate'] as String),
    estimatedMinutes: json['estimatedMinutes'] as int?,
  );
}

/// US31, US32, US33, US39, US40: Learning Plan model supporting scheduling, availability, privacy, progress, and drafts.
class LearningPlan {
  LearningPlan({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'General',
    this.isDraft = false,
    this.isPrivate = false,
    this.sharedWithCount = 0,
    this.startDate,
    this.deadlineDate,
    this.dailyTimeMinutes = 30, // US32: Daily time availability (e.g. 30 mins/day)
    this.participantCount = 1,  // US25: Participation count
    List<PlanTask>? tasks,
    DateTime? createdAt,
  })  : tasks = tasks ?? [],
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String title;
  String description;
  String category;
  bool isDraft;
  bool isPrivate;
  int sharedWithCount;
  DateTime? startDate;      // US31: Start date
  DateTime? deadlineDate;   // US31: Deadline date
  int dailyTimeMinutes;    // US32: Daily time availability
  int participantCount;    // US25: Public activity participation
  List<PlanTask> tasks;
  DateTime createdAt;

  /// US39: Progress tracking calculation
  double get progressPercentage {
    if (tasks.isEmpty) return 0.0;
    final completed = tasks.where((t) => t.isCompleted).length;
    return completed / tasks.length;
  }

  int get completedTaskCount => tasks.where((t) => t.isCompleted).length;
  int get totalTaskCount => tasks.length;

  int get totalEstimatedMinutes {
    return tasks.fold(0, (sum, task) => sum + (task.estimatedMinutes ?? 0));
  }

  String get formattedDailyAvailability {
    if (dailyTimeMinutes < 60) return '$dailyTimeMinutes mins/day';
    final hours = dailyTimeMinutes ~/ 60;
    return '$hours hr${hours > 1 ? 's' : ''}/day';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'isDraft': isDraft,
    'isPrivate': isPrivate,
    'sharedWithCount': sharedWithCount,
    'startDate': startDate?.toIso8601String(),
    'deadlineDate': deadlineDate?.toIso8601String(),
    'dailyTimeMinutes': dailyTimeMinutes,
    'participantCount': participantCount,
    'tasks': tasks.map((t) => t.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory LearningPlan.fromJson(Map<String, dynamic> json) => LearningPlan(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    category: json['category'] as String? ?? 'General',
    isDraft: json['isDraft'] as bool? ?? false,
    isPrivate: json['isPrivate'] as bool? ?? false,
    sharedWithCount: json['sharedWithCount'] as int? ?? 0,
    startDate: json['startDate'] == null ? null : DateTime.tryParse(json['startDate'] as String),
    deadlineDate: json['deadlineDate'] == null ? null : DateTime.tryParse(json['deadlineDate'] as String),
    dailyTimeMinutes: json['dailyTimeMinutes'] as int? ?? 30,
    participantCount: json['participantCount'] as int? ?? 1,
    tasks: (json['tasks'] as List? ?? [])
        .map((t) => PlanTask.fromJson(t as Map<String, dynamic>))
        .toList(),
    createdAt: json['createdAt'] == null
        ? DateTime.now()
        : DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now(),
  );
}

/// In-memory & local store for learning plans, drafts, and public plan reuse.
class LearningPlanRepository {
  static final List<LearningPlan> _plans = [];

  static List<LearningPlan> get publishedPlans =>
      _plans.where((p) => !p.isDraft).toList();

  static List<LearningPlan> get draftPlans =>
      _plans.where((p) => p.isDraft).toList();

  static List<LearningPlan> get allPlans => _plans;

  /// US23: Filter by category
  static List<LearningPlan> filterByCategory(String category) {
    if (category == 'All') return publishedPlans;
    return publishedPlans.where((p) => p.category == category).toList();
  }

  static void saveDraft(LearningPlan plan) {
    plan.isDraft = true;
    _upsert(plan);
  }

  static void publishPlan(LearningPlan plan) {
    plan.isDraft = false;
    _upsert(plan);
  }

  /// US26: Public learning-plan reuse (Clone plan to personal plans)
  static LearningPlan reusePublicPlan(LearningPlan originalPlan) {
    final cloned = LearningPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${originalPlan.title} (Reused)',
      description: originalPlan.description,
      category: originalPlan.category,
      isDraft: false,
      isPrivate: false,
      startDate: DateTime.now(),
      deadlineDate: originalPlan.deadlineDate,
      dailyTimeMinutes: originalPlan.dailyTimeMinutes,
      tasks: originalPlan.tasks
          .map((t) => PlanTask(
                id: '${DateTime.now().millisecondsSinceEpoch}_${t.id}',
                title: t.title,
                isCompleted: false,
                dueDate: t.dueDate,
                estimatedMinutes: t.estimatedMinutes,
              ))
          .toList(),
    );
    _upsert(cloned);
    return cloned;
  }

  static void deletePlan(String id) {
    _plans.removeWhere((p) => p.id == id);
  }

  static LearningPlan? findPlan(String id) {
    try {
      return _plans.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static void _upsert(LearningPlan plan) {
    final index = _plans.indexWhere((p) => p.id == plan.id);
    if (index >= 0) {
      _plans[index] = plan;
    } else {
      _plans.insert(0, plan);
    }
  }
}
