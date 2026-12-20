// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'post.dart';
import 'post_widgets.dart';
import 'posts_feature.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key, required this.postId});
  final String postId;
  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  bool sending = false;
  String? errorMessage;
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (sending) return;
    final text = input.text.trim();
    if (text.isEmpty) {
      setState(() => errorMessage = 'Write a comment first.');
      return;
    }
    setState(() {
      sending = true;
      errorMessage = null;
    });
    try {
      await PostsScope.of(context).controller
          .addComment(widget.postId, input.text);
      input.clear();
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scroll.hasClients) {
            scroll.animateTo(
              scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (error) {
      if (mounted) setState(() => errorMessage = postError(error));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;
    final post = controller.byId(widget.postId);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Comments',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LoopColors.lime.withValues(alpha: .6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      post.title.isEmpty ? post.body : post.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: post.comments.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Start the conversation. Leave the first comment.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: LoopColors.muted),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: post.comments.length,
                        itemBuilder: (context, index) {
                          final comment = post.comments[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AuthorAvatar(comment.author, radius: 16),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(13),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: LoopColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comment.author.name,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(comment.text),
                                        const SizedBox(height: 6),
                                        Text(
                                          postDate(comment.createdAt.toLocal()),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const Divider(height: 1),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('comment-input'),
                        controller: input,
                        enabled: !sending,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) {
                          if (errorMessage != null) {
                            setState(() => errorMessage = null);
                          }
                        },
                        onSubmitted: (_) {
                          if (!sending &&
                              !PostsScope.of(context).controller.saving) {
                            send();
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Write a comment…',
                          counterText: '',
                          errorText: errorMessage,
                          errorMaxLines: 3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send comment',
                      onPressed: sending || controller.saving ? null : send,
                      icon: sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_outlined),
                    ),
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
