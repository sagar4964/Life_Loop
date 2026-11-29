// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'post.dart';
import 'post_services.dart';
import 'posts_controller.dart';
import 'post_editor.dart';
import 'post_widgets.dart';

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

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            title: const LifeLoopBrand(),
            actions: [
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
                  : _Create(onSelected: compose),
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
  PostKind? filter;
  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;
    final posts = controller.posts
        .where((p) => filter == null || p.kind == filter)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text('Home feed', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 5),
        const Text(
          'Small moments. Shared stories.',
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
                      'What would you like to share?',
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
              for (final entry in <(PostKind?, String)>[
                (null, 'All'),
                (PostKind.text, 'Text'),
                (PostKind.experience, 'Experiences'),
                (PostKind.recap, 'Event recaps'),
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
        if (posts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 50),
            child: Column(
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 40,
                  color: LoopColors.green,
                ),
                SizedBox(height: 14),
                Text('No posts here yet.'),
                SizedBox(height: 6),
                Text(
                  'Create a post to start the conversation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: LoopColors.muted),
                ),
              ],
            ),
          ),
        for (final post in posts)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PostCard(key: ValueKey(post.id), post: post),
          ),
      ],
    );
  }
}

class _Create extends StatelessWidget {
  const _Create({required this.onSelected});
  final void Function(PostKind) onSelected;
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
        'Create a post',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'A thought, a memory or a moment together.',
        textAlign: TextAlign.center,
        style: TextStyle(color: LoopColors.muted, fontSize: 13),
      ),
      const SizedBox(height: 30),
      for (final kind in PostKind.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: LoopColors.border),
            ),
            child: InkWell(
              onTap: () => onSelected(kind),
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
    ],
  );
}
