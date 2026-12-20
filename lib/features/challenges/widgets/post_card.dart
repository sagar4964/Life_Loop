// Retain compatibility with the Flutter SDK used by the original project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/post.dart';

/// Reusable by the community feed owner. Visibility decisions belong to US19;
/// pass canShare: false for posts that the user must not export.
class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    this.busy = false,
    this.canShare = true,
  });

  final CommunityPost post;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final bool busy;
  final bool canShare;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _joinedChallenge = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final post = widget.post;
    final liked = post.isLikedBy(widget.currentUserId);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    post.author.name.trim().isEmpty
                        ? '?'
                        : post.author.name
                              .trim()
                              .characters
                              .first
                              .toUpperCase(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(post.createdAt.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: (post.kind == PostKind.progressUpdate || post.kind == PostKind.learningPlan)
                        ? const Color(0xFFEAF6D8)
                        : colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Text(
                      post.kind.label,
                      style: TextStyle(
                        color: (post.kind == PostKind.progressUpdate || post.kind == PostKind.learningPlan)
                            ? const Color(0xFF075D35)
                            : colors.onSecondaryContainer,
                        fontWeight: (post.kind == PostKind.progressUpdate || post.kind == PostKind.learningPlan)
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(post.visibility.icon, size: 14, color: colors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          post.visibility.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (post.title != null) ...[
              const SizedBox(height: 14),
              Text(post.title!, style: Theme.of(context).textTheme.titleLarge),
            ],
            if (post.kind == PostKind.learningPlan) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: post.isPrivatePlan ? const Color(0xFFFFF3E0) : const Color(0xFFEAF6D8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: post.isPrivatePlan ? const Color(0xFFE65100) : const Color(0x4D075D35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      post.isPrivatePlan ? Icons.lock_outline : Icons.public,
                      color: post.isPrivatePlan ? const Color(0xFFE65100) : const Color(0xFF075D35),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        post.isPrivatePlan
                            ? 'Private Learning Plan · Shared with ${post.sharedWithCount} ${post.sharedWithCount == 1 ? 'person' : 'people'}'
                            : 'Public Learning Plan',
                        style: TextStyle(
                          color: post.isPrivatePlan ? const Color(0xFFE65100) : const Color(0xFF075D35),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (post.kind == PostKind.progressUpdate) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6D8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x4D075D35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.flag_rounded, color: Color(0xFF075D35), size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Learning Challenge',
                          style: TextStyle(
                            color: Color(0xFF075D35),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    if (post.location != null && post.location!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Milestone: ${post.location}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (post.eventDate != null || (post.location != null && post.kind != PostKind.progressUpdate)) ...[
              const SizedBox(height: 8),
              if (post.eventDate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Event date: ${calendarDate(post.eventDate!)}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              if (post.location != null && post.kind != PostKind.progressUpdate)
                Text(
                  'Location: ${post.location!}',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
            ],
            if (post.body.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(post.body, style: const TextStyle(height: 1.5)),
            ],
            if (post.photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final photo in post.photos)
                        SizedBox(
                          width: post.photos.length == 1
                              ? constraints.maxWidth
                              : (constraints.maxWidth - 8) / 2,
                          height: 160,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              photo,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: colors.surfaceContainerHighest,
                                    alignment: Alignment.center,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.image_outlined,
                                          size: 32,
                                          color: colors.onSurfaceVariant,
                                        ),
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            photo,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 14),
            Text(
              '${post.likedUserIds.length} '
              '${post.likedUserIds.length == 1 ? 'like' : 'likes'} · '
              '${post.comments.length} '
              '${post.comments.length == 1 ? 'comment' : 'comments'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 24),
            // Actions
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                Semantics(
                  toggled: liked,
                  child: TextButton.icon(
                    key: ValueKey('like-${post.id}'),
                    onPressed: widget.busy ? null : widget.onLike,
                    icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
                    label: Text(liked ? 'Liked' : 'Like'),
                  ),
                ),
                TextButton.icon(
                  key: ValueKey('comments-${post.id}'),
                  onPressed: widget.onComment,
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Comment'),
                ),
                if (widget.canShare)
                  TextButton.icon(
                    key: ValueKey('share-${post.id}'),
                    onPressed: widget.busy ? null : widget.onShare,
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Share'),
                  ),
                if (post.kind == PostKind.progressUpdate)
                  TextButton.icon(
                    key: ValueKey('join-${post.id}'),
                    onPressed: () {
                      setState(() {
                        _joinedChallenge = !_joinedChallenge;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _joinedChallenge
                                ? 'You joined "${post.title ?? 'Challenge'}"! Track your progress from Create.'
                                : 'You left the challenge.',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      _joinedChallenge ? Icons.check_circle : Icons.group_add_outlined,
                      color: const Color(0xFF075D35),
                    ),
                    label: Text(
                      _joinedChallenge ? 'Joined Challenge' : 'Join Challenge',
                      style: const TextStyle(
                        color: Color(0xFF075D35),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
