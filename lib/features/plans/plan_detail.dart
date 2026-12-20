import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../posts/post.dart';
import '../posts/post_widgets.dart';
import '../posts/posts_feature.dart';
import 'plan.dart';
import 'plan_editor.dart';

class LearningPlanDetailScreen extends StatefulWidget {
  const LearningPlanDetailScreen({
    super.key,
    required this.planId,
    this.initialPlan,
  });

  final String planId;
  final LearningPlan? initialPlan;

  @override
  State<LearningPlanDetailScreen> createState() =>
      _LearningPlanDetailScreenState();
}

class _LearningPlanDetailScreenState extends State<LearningPlanDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;
    final plan = controller.plans.firstWhere(
      (p) => p.id == widget.planId,
      orElse: () => widget.initialPlan ?? LearningPlan(
        id: widget.planId,
        title: 'Plan Not Found',
        creator: const PostAuthor(id: '', name: ''),
        createdAt: DateTime.now(),
        type: PlanType.personal,
      ),
    );

    final isGroup = plan.isGroup;
    final isOwner = plan.creator.id == controller.currentUser.id;
    final displayGoal = plan.goal.isNotEmpty ? plan.goal : plan.title;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isGroup ? 'Group Learning Plan' : 'Personal Learning Plan',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (isOwner)
            IconButton(
              key: const Key('edit-plan-icon'),
              tooltip: 'Edit goal and description',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final scope = PostsScope.of(context);
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PostsScope(
                      controller: scope.controller,
                      media: scope.media,
                      sharing: scope.sharing,
                      child: LearningPlanEditor(existingPlan: plan),
                    ),
                  ),
                );
                if (mounted && updated == true) {
                  setState(() {});
                }
              },
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  AuthorAvatar(plan.creator),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.creator.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Created on ${postDate(plan.createdAt.toLocal())}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isGroup ? LoopColors.green : LoopColors.lime,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isGroup ? 'Group Plan' : 'Personal Plan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isGroup ? Colors.white : LoopColors.green,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: LoopColors.border),
                    ),
                    child: const Text(
                      'Not started',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: LoopColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                plan.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LoopColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: LoopColors.green,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Learning Goal',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      displayGoal,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              if (plan.description.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: LoopColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 18,
                            color: LoopColors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
              if (isOwner) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  key: const Key('edit-plan'),
                  onPressed: () async {
                    final scope = PostsScope.of(context);
                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostsScope(
                          controller: scope.controller,
                          media: scope.media,
                          sharing: scope.sharing,
                          child: LearningPlanEditor(existingPlan: plan),
                        ),
                      ),
                    );
                    if (mounted && updated == true) {
                      setState(() {});
                    }
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit goal and description'),
                ),
              ],
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                isGroup ? 'Group Details' : 'Plan Details',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LoopColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      icon: Icons.person_outlined,
                      label: 'Creator',
                      value: plan.creator.name,
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: isGroup ? Icons.group_outlined : Icons.lock_outline,
                      label: 'Type',
                      value: isGroup ? 'Group Plan' : 'Personal Plan (Individual)',
                    ),
                    if (isGroup) ...[
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.people_outline,
                        label: 'Members',
                        value: '${plan.members.length} member (${plan.creator.name})',
                      ),
                    ],
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.flag_outlined,
                      label: 'Status',
                      value: 'Not started',
                    ),
                    if (plan.updatedAt != null) ...[
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.update_outlined,
                        label: 'Last edited',
                        value: postDate(plan.updatedAt!.toLocal()),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: LoopColors.green),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: LoopColors.dark, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
