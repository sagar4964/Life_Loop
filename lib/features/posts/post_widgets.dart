// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'post.dart';
import 'posts_controller.dart';
import 'posts_feature.dart';
import 'comments_screen.dart';

void showPostMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String postError(Object error) => error is PostFailure
    ? error.message
    : 'Something went wrong. Please try again.';
IconData kindIcon(PostKind kind) => switch (kind) {
  PostKind.text => Icons.notes_outlined,
  PostKind.experience => Icons.auto_stories_outlined,
  PostKind.recap => Icons.event_outlined,
};

class LifeLoopBrand extends StatelessWidget {
  const LifeLoopBrand({super.key});
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.eco_outlined, color: LoopColors.green, size: 29),
      SizedBox(width: 5),
      Text(
        'LifeLoop',
        style: TextStyle(
          fontSize: 22,
          letterSpacing: -.8,
          color: LoopColors.green,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar(this.author, {super.key, this.radius = 19});
  final PostAuthor author;
  final double radius;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: LoopColors.lime,
    foregroundColor: LoopColors.green,
    child: Text(
      author.name.trim().isEmpty
          ? '?'
          : author.name.trim().characters.first.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        fontSize: radius * .8,
      ),
    ),
  );
}

class PostPhoto extends StatelessWidget {
  const PostPhoto(this.reference, {super.key, this.fit = BoxFit.cover});
  final String reference;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    Widget missing(BuildContext context, Object error, StackTrace? trace) =>
        const ColoredBox(
          color: LoopColors.lime,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined),
                SizedBox(height: 6),
                Text('Photo unavailable', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        );
    if (reference.startsWith('assets/images/')) {
      return Image.asset(
        reference,
        fit: fit,
        width: double.infinity,
        errorBuilder: missing,
      );
    }
    try {
      return Image.file(
        PostsScope.of(context).media.file(reference),
        fit: fit,
        width: double.infinity,
        errorBuilder: missing,
      );
    } catch (error) {
      return missing(context, error, null);
    }
  }
}

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});
  final Post post;
  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool sharing = false;
  bool expanded = false;
  int photoIndex = 0;
  @override
  Widget build(BuildContext context) {
    final scope = PostsScope.of(context);
    final controller = scope.controller;
    final post = widget.post;
    final liked = post.likedBy.contains(controller.currentUser.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LoopColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                AuthorAvatar(post.author),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${postDate(post.createdAt.toLocal())}${post.id.startsWith('sample_') ? ' · Sample post' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(kindIcon(post.kind), color: LoopColors.green, size: 21),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LoopColors.lime,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    post.kind.label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: LoopColors.green,
                    ),
                  ),
                ),
                if (post.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      post.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                const SizedBox(height: 7),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final painter = TextPainter(
                      text: TextSpan(
                        text: post.body,
                        style: DefaultTextStyle.of(context).style,
                      ),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 5,
                    )..layout(maxWidth: constraints.maxWidth);
                    final needsExpansion = painter.didExceedMaxLines;
                    painter.dispose();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.body,
                          maxLines: expanded ? null : 5,
                          overflow: expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                        ),
                        if (needsExpansion)
                          TextButton(
                            onPressed: () =>
                                setState(() => expanded = !expanded),
                            child: Text(expanded ? 'Show less' : 'Read more'),
                          ),
                      ],
                    );
                  },
                ),
                if (post.eventDate != null || post.location.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (post.eventDate != null)
                          Text(
                            postDate(post.eventDate!),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        if (post.location.isNotEmpty)
                          Text(
                            post.location,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (post.photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 190,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: post.photos.length,
                        onPageChanged: (index) =>
                            setState(() => photoIndex = index),
                        itemBuilder: (context, index) => GestureDetector(
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (_) => PostsScope(
                              controller: controller,
                              media: scope.media,
                              sharing: scope.sharing,
                              child: Dialog(
                                child: Stack(
                                  children: [
                                    InteractiveViewer(
                                      child: PostPhoto(
                                        post.photos[index],
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 4,
                                      child: IconButton.filledTonal(
                                        tooltip: 'Close photo',
                                        onPressed: () => Navigator.pop(context),
                                        icon: const Icon(Icons.close),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          child: Semantics(
                            label:
                                'Open photo ${index + 1} of ${post.photos.length}',
                            button: true,
                            child: PostPhoto(post.photos[index]),
                          ),
                        ),
                      ),
                      if (post.photos.length > 1)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${photoIndex + 1}/${post.photos.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Text(
              '${post.likedBy.length} ${post.likedBy.length == 1 ? 'like' : 'likes'}  ·  ${post.comments.length} ${post.comments.length == 1 ? 'comment' : 'comments'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const Divider(height: 12, indent: 12, endIndent: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 3, 5),
            child: Row(
              children: [
                Expanded(
                  child: _Action(
                    label: liked ? 'Liked' : 'Like',
                    icon: liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? LoopColors.green : null,
                    onTap: (controller.saving || controller.isLiking(post.id))
                        ? null
                        : () async {
                            try {
                              await controller.toggleLike(post.id);
                            } catch (error) {
                              if (context.mounted) {
                                showPostMessage(context, postError(error));
                              }
                            }
                          },
                  ),
                ),
                Expanded(
                  child: _Action(
                    label: 'Comment',
                    icon: Icons.chat_bubble_outline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => PostsScope(
                            controller: controller,
                            media: scope.media,
                            sharing: scope.sharing,
                            child: CommentsScreen(postId: post.id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _Action(
                    label: sharing ? 'Opening…' : 'Share',
                    icon: Icons.share_outlined,
                    onTap: sharing
                        ? null
                        : () async {
                            setState(() => sharing = true);
                            try {
                              final box =
                                  context.findRenderObject() as RenderBox?;
                              await scope.sharing.share(
                                post,
                                origin: box == null
                                    ? null
                                    : box.localToGlobal(Offset.zero) & box.size,
                              );
                            } catch (error) {
                              if (context.mounted) {
                                showPostMessage(context, postError(error));
                              }
                            } finally {
                              if (mounted) setState(() => sharing = false);
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.icon,
    this.onTap,
    this.color,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      minimumSize: const Size(0, 46),
      foregroundColor: color,
    ),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      children: [
        Icon(icon, size: 18, color: color),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: color,
            fontWeight: color != null ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ],
    ),
  );
}
