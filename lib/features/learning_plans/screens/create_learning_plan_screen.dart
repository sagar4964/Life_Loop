import 'package:flutter/material.dart';
import '../../../models/learning_plan.dart';

class CreateLearningPlanScreen extends StatefulWidget {
  final LearningPlan? existingPlan;

  const CreateLearningPlanScreen({super.key, this.existingPlan});

  @override
  State<CreateLearningPlanScreen> createState() =>
      _CreateLearningPlanScreenState();
}

class _CreateLearningPlanScreenState
    extends State<CreateLearningPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _sharedWithController;
  String _category = 'Technology';
  bool _isPrivate = false;
  DateTime? _startDate;
  DateTime? _deadlineDate;
  int _dailyTimeMinutes = 30; // US32: Daily time-availability
  late List<PlanTask> _tasks;

  static const green = Color(0xFF1B5E20);
  static const lime = Color(0xFFE9F7C6);

  static const categories = [
    'Technology',
    'Fitness',
    'Art',
    'Music',
    'Cooking',
    'Business',
    'General'
  ];

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    _titleController = TextEditingController(text: plan?.title ?? '');
    _descriptionController =
        TextEditingController(text: plan?.description ?? '');
    _sharedWithController = TextEditingController(
      text: (plan?.sharedWithCount ?? 3).toString(),
    );
    _category = plan?.category ?? 'Technology';
    _isPrivate = plan?.isPrivate ?? false;
    _startDate = plan?.startDate ?? DateTime.now();
    _deadlineDate =
        plan?.deadlineDate ?? DateTime.now().add(const Duration(days: 30));
    _dailyTimeMinutes = plan?.dailyTimeMinutes ?? 30;
    _tasks = plan?.tasks != null
        ? List<PlanTask>.from(plan!.tasks)
        : [
            PlanTask(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: 'Complete initial setup',
              estimatedMinutes: 30,
              dueDate: DateTime.now().add(const Duration(days: 1)),
            ),
          ];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _sharedWithController.dispose();
    super.dispose();
  }

  void _addTask() {
    setState(() {
      _tasks.add(
        PlanTask(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: '',
          estimatedMinutes: 30,
          dueDate: DateTime.now().add(const Duration(days: 3)),
        ),
      );
    });
  }

  void _removeTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  // US31: Start date picker
  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  // US31: Deadline date picker
  Future<void> _pickDeadlineDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadlineDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        _deadlineDate = picked;
      });
    }
  }

  Future<void> _pickTaskDueDate(int index) async {
    final task = _tasks[index];
    final initialDate = task.dueDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        task.dueDate = picked;
      });
    }
  }

  /// US40: Save plan as Draft
  void _saveDraft() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title for your draft.')),
      );
      return;
    }

    final plan = LearningPlan(
      id: widget.existingPlan?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      isDraft: true,
      isPrivate: _isPrivate,
      sharedWithCount: _isPrivate
          ? (int.tryParse(_sharedWithController.text.trim()) ?? 0)
          : 0,
      startDate: _startDate,
      deadlineDate: _deadlineDate,
      dailyTimeMinutes: _dailyTimeMinutes,
      tasks: _tasks.where((t) => t.title.trim().isNotEmpty).toList(),
    );

    LearningPlanRepository.saveDraft(plan);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draft plan saved successfully!')),
    );
    Navigator.pop(context, true);
  }

  /// Publish Learning Plan
  void _publishPlan() {
    if (!_formKey.currentState!.validate()) return;

    final validTasks = _tasks.where((t) => t.title.trim().isNotEmpty).toList();
    if (validTasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one task to publish.')),
      );
      return;
    }

    final plan = LearningPlan(
      id: widget.existingPlan?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      isDraft: false,
      isPrivate: _isPrivate,
      sharedWithCount: _isPrivate
          ? (int.tryParse(_sharedWithController.text.trim()) ?? 0)
          : 0,
      startDate: _startDate,
      deadlineDate: _deadlineDate,
      dailyTimeMinutes: _dailyTimeMinutes,
      tasks: validTasks,
    );

    LearningPlanRepository.publishPlan(plan);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Learning plan published successfully!')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: Text(
          widget.existingPlan?.isDraft == true
              ? 'Edit Draft Plan'
              : 'Create Learning Plan',
          style: const TextStyle(color: green, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: green),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Plan Title',
                  hintText: 'e.g., 30 Days of Flutter Mastery',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.menu_book, color: green),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a plan title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description / Objectives',
                  hintText: 'Describe your learning goals and milestones...',
                  filled: true,
                  fillColor: Colors.white,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Category Selection (US23)
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Plan Category',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.category_outlined, color: green),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                ),
                items: categories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
              const SizedBox(height: 20),

              // US31: Start-Date and Deadline Scheduling
              const Text(
                'Scheduling (US31)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: green),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickStartDate,
                      icon: const Icon(Icons.play_circle_outline, color: green, size: 16),
                      label: Text(
                        _startDate == null
                            ? 'Start Date'
                            : 'Start: ${_startDate!.month}/${_startDate!.day}/${_startDate!.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDeadlineDate,
                      icon: const Icon(Icons.flag_outlined, color: green, size: 16),
                      label: Text(
                        _deadlineDate == null
                            ? 'Deadline'
                            : 'End: ${_deadlineDate!.month}/${_deadlineDate!.day}/${_deadlineDate!.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // US32: Daily Time-Availability Settings
              const Text(
                'Daily Time Availability (US32)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: green),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _dailyTimeMinutes,
                decoration: InputDecoration(
                  labelText: 'How much time can you dedicate per day?',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.schedule, color: green),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 15, child: Text('15 mins / day')),
                  DropdownMenuItem(value: 30, child: Text('30 mins / day')),
                  DropdownMenuItem(value: 45, child: Text('45 mins / day')),
                  DropdownMenuItem(value: 60, child: Text('1 hour / day')),
                  DropdownMenuItem(value: 90, child: Text('1.5 hours / day')),
                  DropdownMenuItem(value: 120, child: Text('2 hours / day')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _dailyTimeMinutes = val);
                },
              ),
              const SizedBox(height: 20),

              // Privacy Controls (US33)
              const Text(
                'Plan Privacy (US33)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: green),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      avatar: const Icon(Icons.public, size: 18),
                      label: const Text('Public Plan'),
                      selected: !_isPrivate,
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: !_isPrivate ? green : Colors.black87,
                        fontWeight: !_isPrivate ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _isPrivate = false);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      avatar: const Icon(Icons.lock_outline, size: 18),
                      label: const Text('Private Plan'),
                      selected: _isPrivate,
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _isPrivate ? green : Colors.black87,
                        fontWeight: _isPrivate ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _isPrivate = true);
                      },
                    ),
                  ),
                ],
              ),
              if (_isPrivate) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sharedWithController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Shared with (number of people)',
                    hintText: 'e.g. 3',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.people_outline, color: green),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // US37: Tasks with Due Dates and Time Estimates
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Plan Tasks & Milestones',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: green,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addTask,
                    icon: const Icon(Icons.add_task, color: green, size: 18),
                    label: const Text('Add Task', style: TextStyle(color: green)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              for (int i = 0; i < _tasks.length; i++) ...[
                Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: _tasks[i].title,
                                onChanged: (val) => _tasks[i].title = val.trim(),
                                decoration: InputDecoration(
                                  hintText: 'Task #${i + 1} Title',
                                  isDense: true,
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_tasks.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 20),
                                onPressed: () => _removeTask(i),
                              ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          children: [
                            // US37: Due Date picker button
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickTaskDueDate(i),
                                icon: const Icon(Icons.calendar_today,
                                    size: 14, color: green),
                                label: Text(
                                  _tasks[i].dueDate == null
                                      ? 'Due Date'
                                      : '${_tasks[i].dueDate!.month}/${_tasks[i].dueDate!.day}/${_tasks[i].dueDate!.year}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // US37: Time estimate selector
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: [15, 30, 45, 60, 90, 120, 180].contains(_tasks[i].estimatedMinutes)
                                    ? _tasks[i].estimatedMinutes
                                    : 30,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 15, child: Text('Est: 15m')),
                                  DropdownMenuItem(value: 30, child: Text('Est: 30m')),
                                  DropdownMenuItem(value: 45, child: Text('Est: 45m')),
                                  DropdownMenuItem(value: 60, child: Text('Est: 1 hour')),
                                  DropdownMenuItem(value: 90, child: Text('Est: 1.5 hrs')),
                                  DropdownMenuItem(value: 120, child: Text('Est: 2 hours')),
                                  DropdownMenuItem(value: 180, child: Text('Est: 3 hours')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _tasks[i].estimatedMinutes = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Action Buttons: Save Draft (US40) & Publish Plan
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saveDraft,
                      icon: const Icon(Icons.save_as_outlined, color: green),
                      label: const Text('Save Draft'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: green,
                        side: const BorderSide(color: green),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _publishPlan,
                      icon: const Icon(Icons.publish_rounded),
                      label: const Text('Publish Plan'),
                      style: FilledButton.styleFrom(
                        backgroundColor: green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const StadiumBorder(),
                      ),
                    ),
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
