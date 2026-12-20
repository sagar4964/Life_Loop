import 'package:flutter/material.dart';
import '../../../models/learning_plan.dart';

class LearningPlanDetailScreen extends StatefulWidget {
  final LearningPlan plan;

  const LearningPlanDetailScreen({super.key, required this.plan});

  @override
  State<LearningPlanDetailScreen> createState() =>
      _LearningPlanDetailScreenState();
}

class _LearningPlanDetailScreenState
    extends State<LearningPlanDetailScreen> {
  static const green = Color(0xFF1B5E20);
  static const lime = Color(0xFFE9F7C6);

  bool _isParticipating = false;

  void _toggleParticipation() {
    setState(() {
      _isParticipating = !_isParticipating;
      if (_isParticipating) {
        widget.plan.participantCount++;
      } else {
        if (widget.plan.participantCount > 1) widget.plan.participantCount--;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isParticipating
              ? 'You joined "${widget.plan.title}"!'
              : 'You left the plan participation.',
        ),
      ),
    );
  }

  /// US26: Reuse public learning plan
  void _reusePlan() {
    final cloned = LearningPlanRepository.reusePublicPlan(widget.plan);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied "${cloned.title}" to your learning plans!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final progress = plan.progressPercentage;
    final completedCount = plan.completedTaskCount;
    final totalCount = plan.totalTaskCount;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: Text(
          plan.title,
          style: const TextStyle(color: green, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: green),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Plan Header Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E1D8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: lime,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.school, color: green, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: lime,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    plan.category,
                                    style: const TextStyle(
                                      color: green,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  plan.isPrivate
                                      ? 'Private · Shared with ${plan.sharedWithCount} people'
                                      : 'Public Plan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: plan.isPrivate
                                        ? Colors.orange.shade800
                                        : green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (plan.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      plan.description,
                      style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // US31 & US32: Scheduling & Daily Availability Info
                  Row(
                    children: [
                      if (plan.startDate != null) ...[
                        const Icon(Icons.play_circle_outline,
                            size: 14, color: green),
                        const SizedBox(width: 4),
                        Text(
                          'Start: ${plan.startDate!.month}/${plan.startDate!.day}/${plan.startDate!.year}',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade700),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (plan.deadlineDate != null) ...[
                        const Icon(Icons.flag_outlined,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'End: ${plan.deadlineDate!.month}/${plan.deadlineDate!.day}/${plan.deadlineDate!.year}',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade700),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: green),
                      const SizedBox(width: 4),
                      Text(
                        'Pacing: ${plan.formattedDailyAvailability}',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800),
                      ),
                      const Spacer(),
                      const Icon(Icons.groups, size: 14, color: green),
                      const SizedBox(width: 4),
                      Text(
                        '${plan.participantCount} participant${plan.participantCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: green),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // US39: Progress Bar & Tracker
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Learning Progress',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: green),
                      ),
                      Text(
                        '${(progress * 100).toInt()}% ($completedCount/$totalCount)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(green),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Action Buttons: US25 (Public Participation) & US26 (Public Reuse)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggleParticipation,
                          icon: Icon(
                            _isParticipating
                                ? Icons.check_circle
                                : Icons.group_add_outlined,
                            size: 16,
                            color: green,
                          ),
                          label: Text(_isParticipating ? 'Joined' : 'Join Plan'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: green,
                            side: const BorderSide(color: green),
                          ),
                        ),
                      ),
                      if (!plan.isPrivate) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _reusePlan,
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Reuse Plan'),
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Tasks & Milestones',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),
            const SizedBox(height: 12),

            if (plan.tasks.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE6E1D8)),
                ),
                child: const Text('No tasks added to this plan yet.'),
              )
            else
              for (final task in plan.tasks) ...[
                Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                  child: CheckboxListTile(
                    activeColor: green,
                    value: task.isCompleted,
                    onChanged: (val) {
                      setState(() {
                        task.isCompleted = val ?? false;
                      });
                    },
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration:
                            task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? Colors.grey : Colors.black87,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Row(
                        children: [
                          if (task.dueDate != null) ...[
                            const Icon(Icons.calendar_today,
                                size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              'Due: ${task.dueDate!.month}/${task.dueDate!.day}/${task.dueDate!.year}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          const Icon(Icons.timer_outlined,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Est: ${task.formattedTimeEstimate}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
