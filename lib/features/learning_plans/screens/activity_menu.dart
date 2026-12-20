import 'package:flutter/material.dart';

import '../../../models/learning_plan.dart';
import '../../../view/profile/profile_screen.dart';
import '../../challenges/data/post_storage.dart';
import '../../challenges/models/post.dart';
import '../../challenges/posts_controller.dart';
import '../../challenges/screens/posts_preview_page.dart';
import '../../challenges/services/post_sharer.dart';
import 'create_learning_plan_screen.dart';
import 'draft_plans_screen.dart';
import 'learning_plan_detail_screen.dart';

class ActivityMenu extends StatefulWidget {
  const ActivityMenu({super.key});

  @override
  State<ActivityMenu> createState() => _ActivityMenuState();
}

class _ActivityMenuState extends State<ActivityMenu> {
  String category = 'All';

  Future<void> open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<dynamic>(builder: (_) => page));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final categories = {'All', for (final p in LearningPlanRepository.publishedPlans) p.category};
    final selected = categories.contains(category) ? category : 'All';
    final plans = LearningPlanRepository.filterByCategory(selected);
    return Scaffold(
      appBar: AppBar(title: const Text('My activities')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () => open(const ProfileScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('Challenge feed'),
            subtitle: const Text('Post progress, share updates or join a challenge'),
            onTap: () => open(PostsPreviewPage(
              controller: PostsController(
                storage: const AndroidPostStorage(),
                currentUser: const PostAuthor(id: 'local_user', name: 'You'),
              ),
              sharer: const AndroidPostSharer(),
            )),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_task),
            title: const Text('New scheduled plan'),
            onTap: () => open(const CreateLearningPlanScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.drafts_outlined),
            title: Text('Drafts (${LearningPlanRepository.draftPlans.length})'),
            onTap: () => open(const DraftPlansScreen()),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Scheduled plans and drafts are kept for this session only.'),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final item in categories)
                ChoiceChip(
                  label: Text(item),
                  selected: selected == item,
                  onSelected: (_) => setState(() => category = item),
                ),
            ],
          ),
          for (final plan in plans)
            ListTile(
              leading: Icon(plan.isPrivate ? Icons.lock_outline : Icons.public),
              title: Text(plan.title),
              subtitle: Text('${plan.completedTaskCount} / ${plan.totalTaskCount} tasks'),
              onTap: () => open(LearningPlanDetailScreen(plan: plan)),
            ),
        ],
      ),
    );
  }
}
