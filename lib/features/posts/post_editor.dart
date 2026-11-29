// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'post.dart';
import 'post_widgets.dart';
import 'posts_feature.dart';

class PostEditor extends StatefulWidget {
  const PostEditor({
    super.key,
    required this.kind,
    this.initialPhotos = const [],
  });
  final PostKind kind;
  final List<String> initialPhotos;
  @override
  State<PostEditor> createState() => _PostEditorState();
}

class _PostEditorState extends State<PostEditor> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final body = TextEditingController();
  final location = TextEditingController();
  late final List<String> photos = [...widget.initialPhotos];
  DateTime? eventDate;
  bool working = false;
  bool attempted = false;
  @override
  void dispose() {
    title.dispose();
    body.dispose();
    location.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (working) return;
    setState(() => attempted = true);
    if (!form.currentState!.validate()) return;
    setState(() => working = true);
    try {
      await PostsScope.of(context).controller.create(
        kind: widget.kind,
        body: body.text,
        title: title.text,
        location: location.text,
        eventDate: eventDate,
        photos: photos,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showPostMessage(context, postError(error));
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  Future<void> pick() async {
    if (working) return;
    setState(() => working = true);
    try {
      final selected = await PostsScope.of(context).media
          .pick(5 - photos.length);
      if (mounted) setState(() => photos.addAll(selected));
    } catch (error) {
      if (mounted) showPostMessage(context, postError(error));
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;
    final kind = widget.kind;
    final disabled = working || controller.saving;
    return PopScope(
      canPop: !disabled,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            kind.label,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: form,
              autovalidateMode: attempted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      AuthorAvatar(controller.currentUser),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.currentUser.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const Text(
                              'Share with the feed',
                              style: TextStyle(
                                fontSize: 12,
                                color: LoopColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 23),
                  Text(
                    kind.description,
                    style: const TextStyle(color: LoopColors.muted),
                  ),
                  const SizedBox(height: 18),
                  if (kind != PostKind.text)
                    TextFormField(
                      key: const Key('post-title'),
                      controller: title,
                      enabled: !disabled,
                      maxLength: 100,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: kind == PostKind.recap
                            ? 'Event name *'
                            : 'Title *',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? kind == PostKind.recap
                                ? 'Enter the event name.'
                                : 'Enter a title.'
                          : null,
                    ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('post-body'),
                    controller: body,
                    enabled: !disabled,
                    minLines: 6,
                    maxLines: 12,
                    maxLength: 3000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: switch (kind) {
                        PostKind.text => 'Your post *',
                        PostKind.experience => 'Your experience *',
                        PostKind.recap => 'Your recap *',
                      },
                      alignLabelWithHint: true,
                      hintText: 'Write your story here…',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Write something before posting.'
                        : null,
                  ),
                  if (kind == PostKind.recap) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('post-location'),
                      controller: location,
                      enabled: !disabled,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        labelText: 'Location (optional)',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                            ),
                            label: Text(
                              eventDate == null
                                  ? 'Event date (optional)'
                                  : postDate(eventDate!),
                            ),
                            onPressed: disabled
                                ? null
                                : () async {
                                    final now = DateTime.now();
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: eventDate ?? now,
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime(
                                        now.year,
                                        now.month,
                                        now.day,
                                      ),
                                    );
                                    if (mounted && date != null) {
                                      setState(() => eventDate = date);
                                    }
                                  },
                          ),
                        ),
                        if (eventDate != null)
                          IconButton(
                            tooltip: 'Clear date',
                            onPressed: disabled
                                ? null
                                : () => setState(() => eventDate = null),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                  ],
                  if (kind != PostKind.text) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Photos (optional)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Add up to 5 photos to your story.',
                      style: TextStyle(color: LoopColors.muted, fontSize: 12),
                    ),
                    if (photos.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final photo in photos)
                              SizedBox(
                                width: 96,
                                height: 96,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      PostPhoto(photo),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: IconButton.filledTonal(
                                          tooltip: 'Remove photo',
                                          iconSize: 18,
                                          visualDensity: VisualDensity.compact,
                                          onPressed: disabled
                                              ? null
                                              : () => setState(
                                                  () => photos.remove(photo),
                                                ),
                                          icon: const Icon(Icons.close),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: disabled || photos.length >= 5 ? null : pick,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text('Add photos (${photos.length}/5)'),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            key: const Key('publish-post'),
            onPressed: disabled ? null : submit,
            icon: disabled
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined, size: 18),
            label: Text(disabled ? 'Please wait…' : 'Publish post'),
          ),
        ),
      ),
    );
  }
}
