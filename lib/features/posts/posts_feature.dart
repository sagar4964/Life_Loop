// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../learning_plans/screens/activity_menu.dart';
import '../plans/plan.dart';
import '../plans/plan_editor.dart';
import '../plans/plan_widgets.dart';
import 'post.dart';
import 'post_editor.dart';
import 'post_services.dart';
import 'post_widgets.dart';
import 'posts_controller.dart';

class PostsScope extends InheritedNotifier<PostsController> {
  const PostsScope({
    super.key,
    required PostsController controller,
    required this.media,
    required this.sharing,
    required super.child,
  }) : super(notifier: controller);
  final PostMedia media;
  final PostSharing sharing;
  PostsController get controller => notifier!;
  static PostsScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PostsScope>()!;
}

/// Use inside the team's existing navigation with its signed-in user.
class PostsFeature extends StatefulWidget {
  const PostsFeature({
    super.key,
    required this.controller,
    required this.media,
    required this.sharing,
    this.recoveredPhotos = const [],
    this.recoveryError,
  });
  final PostsController controller;
  final PostMedia media;
  final PostSharing sharing;
  final List<String> recoveredPhotos;
  final String? recoveryError;
  @override
  State<PostsFeature> createState() => _PostsFeatureState();
}

class _PostsFeatureState extends State<PostsFeature> {
  int _tab = 0;
  bool _recovered = false;
  @override
  void initState() {
    super.initState();
    if (widget.recoveryError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showPostMessage(context, widget.recoveryError!);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PostsScope(
    controller: widget.controller,
    media: widget.media,
    sharing: widget.sharing,
    child: Builder(
      builder: (context) {
        Future<void> compose(
          PostKind kind, {
          List<String> photos = const [],
        }) async {
          final scope = PostsScope.of(context);
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => PostsScope(
                controller: scope.controller,
                media: scope.media,
                sharing: scope.sharing,
                child: PostEditor(kind: kind, initialPhotos: photos),
              ),
            ),
          );
          if (mounted && created == true) {
            setState(() {
              _tab = 0;
              _recovered = true;
            });
          }
        }

        Future<void> composePlan(PlanType type) async {
          final scope = PostsScope.of(context);
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => PostsScope(
                controller: scope.controller,
                media: scope.media,
                sharing: scope.sharing,
                child: LearningPlanEditor(initialType: type),
              ),
            ),
          );
          if (mounted && created == true) {
            setState(() {
              _tab = 0;
            });
          }
        }

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            title: const FittedBox(fit: BoxFit.scaleDown, child: LifeLoopBrand()),
            actions: [
              IconButton(
                tooltip: 'Plans, challenges and profile',
                icon: const Icon(Icons.menu),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ActivityMenu()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Tooltip(
                  message: 'Posting as ${widget.controller.currentUser.name}',
                  child: AuthorAvatar(
                    widget.controller.currentUser,
                    radius: 18,
                  ),
                ),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: _tab == 0
                  ? _Feed(
                      onCreate: () => setState(() => _tab = 1),
                      recoveredPhotos: _recovered
                          ? const []
                          : widget.recoveredPhotos,
                      onRecover: () => compose(
                        PostKind.experience,
                        photos: widget.recoveredPhotos,
                      ),
                    )
                  : _Create(
                      onSelectedPost: compose,
                      onSelectedPlan: composePlan,
                    ),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (value) => setState(() => _tab = value),
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: LoopColors.lime,
            height: 72,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_box_outlined),
                selectedIcon: Icon(Icons.add_box),
                label: 'Create',
              ),
            ],
          ),
        );
      },
    ),
  );
}

enum _FeedFilter { all, text, experience, recap, personalPlans, groupPlans }

class _Feed extends StatefulWidget {
  const _Feed({
    required this.onCreate,
    required this.recoveredPhotos,
    required this.onRecover,
  });
  final VoidCallback onCreate, onRecover;
  final List<String> recoveredPhotos;
  @override
  State<_Feed> createState() => _FeedState();
}

class _FeedState extends State<_Feed> {
  _FeedFilter filter = _FeedFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;

    final posts = switch (filter) {
      _FeedFilter.all => controller.posts,
      _FeedFilter.text => controller.posts.where((p) => p.kind == PostKind.text).toList(),
      _FeedFilter.experience => controller.posts.where((p) => p.kind == PostKind.experience).toList(),
      _FeedFilter.recap => controller.posts.where((p) => p.kind == PostKind.recap).toList(),
      _ => <Post>[],
    };

    final plans = switch (filter) {
      _FeedFilter.all => controller.plans,
      _FeedFilter.personalPlans => controller.personalPlans,
      _FeedFilter.groupPlans => controller.groupPlans,
      _ => <LearningPlan>[],
    };

    final showPostsOnly = filter == _FeedFilter.text || filter == _FeedFilter.experience || filter == _FeedFilter.recap;
    final showPlansOnly = filter == _FeedFilter.personalPlans || filter == _FeedFilter.groupPlans;

    // Combine posts and plans when in 'all' view sorted by creation date
    final items = <dynamic>[];
    if (showPostsOnly) {
      items.addAll(posts);
    } else if (showPlansOnly) {
      items.addAll(plans);
    } else {
      items.addAll(posts);
      items.addAll(plans);
      items.sort((a, b) {
        final dateA = a is Post ? a.createdAt : (a as LearningPlan).createdAt;
        final dateB = b is Post ? b.createdAt : (b as LearningPlan).createdAt;
        return dateB.compareTo(dateA);
      });
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text('Home feed', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 5),
        const Text(
          'Small moments. Shared stories and learning plans.',
          style: TextStyle(color: LoopColors.muted),
        ),
        const SizedBox(height: 20),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: LoopColors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onCreate,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  AuthorAvatar(controller.currentUser, radius: 18),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'What would you like to share or learn?',
                      style: TextStyle(color: LoopColors.muted, fontSize: 13),
                    ),
                  ),
                  const Icon(
                    Icons.edit_outlined,
                    color: LoopColors.green,
                    size: 21,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.recoveredPhotos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: OutlinedButton.icon(
              onPressed: widget.onRecover,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Continue with recovered photos'),
            ),
          ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in <(_FeedFilter, String)>[
                (_FeedFilter.all, 'All'),
                (_FeedFilter.text, 'Text'),
                (_FeedFilter.experience, 'Experiences'),
                (_FeedFilter.recap, 'Event recaps'),
                (_FeedFilter.personalPlans, 'Personal Plans'),
                (_FeedFilter.groupPlans, 'Group Plans'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(entry.$2),
                    selected: filter == entry.$1,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => filter = entry.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 50),
            child: Column(
              children: [
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 40,
                  color: LoopColors.green,
                ),
                const SizedBox(height: 14),
                Text(
                  showPlansOnly
                      ? 'No learning plans here yet.'
                      : 'No posts here yet.',
                ),
                const SizedBox(height: 6),
                Text(
                  showPlansOnly
                      ? 'Create a plan to start learning.'
                      : 'Create a post or plan to start the conversation.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: LoopColors.muted),
                ),
              ],
            ),
          ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: item is Post
                ? PostCard(key: ValueKey(item.id), post: item)
                : LearningPlanCard(
                    key: ValueKey((item as LearningPlan).id),
                    plan: item,
                  ),
          ),
      ],
    );
  }
}

class _Create extends StatelessWidget {
  const _Create({
    required this.onSelectedPost,
    required this.onSelectedPlan,
  });

  final void Function(PostKind) onSelectedPost;
  final void Function(PlanType) onSelectedPlan;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const SizedBox(height: 18),
      Center(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: LoopColors.lime,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, color: LoopColors.green, size: 32),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'Create something new',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'Share a post or create a learning plan.',
        textAlign: TextAlign.center,
        style: TextStyle(color: LoopColors.muted, fontSize: 13),
      ),
      const SizedBox(height: 24),
      Text(
        'Posts',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      for (final kind in PostKind.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: LoopColors.border),
            ),
            child: InkWell(
              onTap: () => onSelectedPost(kind),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: LoopColors.lime.withValues(alpha: .6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        kindIcon(kind),
                        color: LoopColors.green,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kind.label,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            kind.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.chevron_right,
                      color: LoopColors.muted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      const SizedBox(height: 16),
      Text(
        'Learning Plans',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      for (final type in PlanType.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: LoopColors.border),
            ),
            child: InkWell(
              onTap: () => onSelectedPlan(type),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: LoopColors.lime.withValues(alpha: .6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        type == PlanType.personal
                            ? Icons.school_outlined
                            : Icons.groups_outlined,
                        color: LoopColors.green,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type == PlanType.personal
                                ? 'Personal learning plan'
                                : 'Group learning plan',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            type.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.chevron_right,
                      color: LoopColors.muted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
