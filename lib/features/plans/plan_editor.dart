import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../posts/post_widgets.dart';
import '../posts/posts_feature.dart';
import 'plan.dart';
import 'plan_detail.dart';

class LearningPlanEditor extends StatefulWidget {
  const LearningPlanEditor({
    super.key,
    this.initialType = PlanType.personal,
    this.existingPlan,
  });

  final PlanType initialType;
  final LearningPlan? existingPlan;

  bool get isEditing => existingPlan != null;

  @override
  State<LearningPlanEditor> createState() => _LearningPlanEditorState();
}

class _LearningPlanEditorState extends State<LearningPlanEditor> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController goalController;
  late final TextEditingController descriptionController;

  late PlanType selectedType;
  bool working = false;
  bool attempted = false;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    titleController = TextEditingController(text: plan?.title ?? '');
    goalController = TextEditingController(
      text: plan != null
          ? (plan.goal.isNotEmpty ? plan.goal : plan.title)
          : '',
    );
    descriptionController = TextEditingController(text: plan?.description ?? '');
    selectedType = plan?.type ?? widget.initialType;
  }

  @override
  void dispose() {
    titleController.dispose();
    goalController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final plan = widget.existingPlan;
    if (plan != null) {
      final initialGoal = plan.goal.isNotEmpty ? plan.goal : plan.title;
      return titleController.text != plan.title ||
          goalController.text != initialGoal ||
          descriptionController.text != plan.description;
    }
    return titleController.text.trim().isNotEmpty ||
        goalController.text.trim().isNotEmpty ||
        descriptionController.text.trim().isNotEmpty;
  }

  Future<bool> _onWillPop() async {
    if (working) return false;
    if (!_hasChanges) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. Are you sure you want to discard them?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> submit() async {
    if (working) return;
    setState(() => attempted = true);
    if (!formKey.currentState!.validate()) return;
    setState(() => working = true);
    try {
      final controller = PostsScope.of(context).controller;
      if (widget.isEditing) {
        final updatedPlan = await controller.updatePlan(
          id: widget.existingPlan!.id,
          title: titleController.text,
          goal: goalController.text,
          description: descriptionController.text,
        );
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        final savedPlan = await controller.createPlan(
          type: selectedType,
          title: titleController.text,
          goal: goalController.text,
          description: descriptionController.text,
        );
        final scope = PostsScope.of(context);
        if (mounted) {
          Navigator.pop(context, true);
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PostsScope(
                controller: scope.controller,
                media: scope.media,
                sharing: scope.sharing,
                child: LearningPlanDetailScreen(planId: savedPlan.id),
              ),
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) showPostMessage(context, postError(error));
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PostsScope.of(context).controller;
    final disabled = working || controller.saving;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing
                ? 'Edit Learning Plan'
                : (selectedType == PlanType.personal
                    ? 'Create Personal Plan'
                    : 'Create Group Plan'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: formKey,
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
                            Text(
                              selectedType == PlanType.personal
                                  ? 'Personal plan owner'
                                  : 'Group plan creator',
                              style: const TextStyle(
                                fontSize: 12,
                                color: LoopColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Plan Type',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<PlanType>(
                    key: const Key('plan-type-toggle'),
                    segments: const [
                      ButtonSegment<PlanType>(
                        value: PlanType.personal,
                        label: Text('Personal Plan'),
                        icon: Icon(Icons.person_outlined),
                      ),
                      ButtonSegment<PlanType>(
                        value: PlanType.group,
                        label: Text('Group Plan'),
                        icon: Icon(Icons.group_outlined),
                      ),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: disabled || widget.isEditing
                        ? null
                        : (selection) {
                            setState(() => selectedType = selection.first);
                          },
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selectedType == PlanType.group
                          ? LoopColors.lime.withValues(alpha: .5)
                          : LoopColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: LoopColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selectedType == PlanType.group
                              ? Icons.group
                              : Icons.lock_outline,
                          size: 20,
                          color: LoopColors.green,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selectedType == PlanType.personal
                                ? 'Personal plan for your own goals. Visible in your personal plan list.'
                                : 'Group learning plan created by you. You are the initial member.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('plan-title'),
                    controller: titleController,
                    enabled: !disabled,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Plan title *',
                      hintText: 'Name your plan (e.g. Learn Dart Basics)',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter a title.'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('plan-goal'),
                    controller: goalController,
                    enabled: !disabled,
                    maxLength: 200,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Learning goal *',
                      hintText: 'What do you want to learn or achieve?',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter a learning goal.'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('plan-description'),
                    controller: descriptionController,
                    enabled: !disabled,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      alignLabelWithHint: true,
                      hintText: 'Describe your goals or learning roadmap…',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            key: const Key('save-plan'),
            onPressed: disabled ? null : submit,
            icon: disabled
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    widget.isEditing ? Icons.check : Icons.check,
                    size: 18,
                  ),
            label: Text(
              disabled
                  ? 'Please wait…'
                  : (widget.isEditing ? 'Save changes' : 'Create plan'),
            ),
          ),
        ),
      ),
    );
  }
}
