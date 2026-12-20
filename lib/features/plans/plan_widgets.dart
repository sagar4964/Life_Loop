import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../posts/post.dart';
import '../posts/post_widgets.dart';
import '../posts/posts_feature.dart';
import 'plan.dart';
import 'plan_detail.dart';

class LearningPlanCard extends StatelessWidget {
  const LearningPlanCard({super.key, required this.plan});

  final LearningPlan plan;

  @override
  Widget build(BuildContext context) {
    final isGroup = plan.isGroup;
    final displayGoal = plan.goal.isNotEmpty ? plan.goal : plan.title;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LoopColors.border),
      ),
      child: InkWell(
        onTap: () {
          final scope = PostsScope.of(context);
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PostsScope(
                controller: scope.controller,
                media: scope.media,
                sharing: scope.sharing,
                child: LearningPlanDetailScreen(
                  planId: plan.id,
                  initialPlan: plan,
                ),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AuthorAvatar(plan.creator, radius: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.creator.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          postDate(plan.createdAt.toLocal()),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isGroup ? LoopColors.green : LoopColors.lime,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isGroup ? 'Group Plan' : 'Personal Plan',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isGroup ? Colors.white : LoopColors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                plan.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (displayGoal != plan.title) ...[
                const SizedBox(height: 4),
                Text(
                  'Goal: $displayGoal',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: LoopColors.green,
                  ),
                ),
              ],
              if (plan.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  plan.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: LoopColors.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: LoopColors.border),
                    ),
                    child: const Text(
                      'Not started',
                      style: TextStyle(
                        fontSize: 11,
                        color: LoopColors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isGroup)
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 15,
                          color: LoopColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${plan.members.length} member',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
