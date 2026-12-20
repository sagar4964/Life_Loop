import '../posts/post.dart';

enum PlanType {
  personal('Personal plan', 'An individual learning plan for your own goals.'),
  group('Group plan', 'A collaborative learning plan for shared goals.');

  const PlanType(this.label, this.description);
  final String label;
  final String description;
}

class LearningPlan {
  LearningPlan({
    required this.id,
    required this.title,
    required this.creator,
    required this.createdAt,
    required this.type,
    this.goal = '',
    this.description = '',
    this.status = 'not_started',
    this.updatedAt,
    List<String> tasks = const [],
    List<String> members = const [],
  })  : tasks = List.unmodifiable(tasks),
        members = List.unmodifiable(members);

  final String id;
  final String title;
  final String goal;
  final String description;
  final PostAuthor creator;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final PlanType type;
  final String status;
  final List<String> tasks;
  final List<String> members;

  bool get isPersonal => type == PlanType.personal;
  bool get isGroup => type == PlanType.group;

  LearningPlan copyWith({
    String? title,
    String? goal,
    String? description,
    DateTime? updatedAt,
  }) =>
      LearningPlan(
        id: id,
        title: title ?? this.title,
        goal: goal ?? this.goal,
        description: description ?? this.description,
        creator: creator,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        type: type,
        status: status,
        tasks: tasks,
        members: members,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'goal': goal,
        'description': description,
        'creator': creator.toJson(),
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
        'type': type.name,
        'status': status,
        'tasks': tasks,
        'members': members,
      };

  factory LearningPlan.fromJson(Map<String, dynamic> json) {
    final creatorMap = json['creator'] != null
        ? Map<String, dynamic>.from(json['creator'] as Map)
        : (json['author'] != null
            ? Map<String, dynamic>.from(json['author'] as Map)
            : {
                'id': json['creatorId'] as String? ?? '',
                'name': json['creatorName'] as String? ?? 'Member'
              });

    final rawType =
        json['type'] as String? ?? json['planType'] as String? ?? 'personal';
    final parsedType = rawType == 'group' ? PlanType.group : PlanType.personal;

    final rawMembers = json['members'] as List? ?? [];
    final membersList = List<String>.from(rawMembers);

    // Ensure group plan initialized with creator if members list is empty
    final finalMembers = parsedType == PlanType.group && membersList.isEmpty
        ? [creatorMap['id'] as String? ?? '']
        : membersList;

    return LearningPlan(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      goal: json['goal'] as String? ?? json['learningGoal'] as String? ?? '',
      description: json['description'] as String? ?? '',
      creator: PostAuthor.fromJson(creatorMap),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      type: parsedType,
      status: json['status'] as String? ?? 'not_started',
      tasks: List<String>.from(json['tasks'] as List? ?? []),
      members: finalMembers,
    );
  }
}
