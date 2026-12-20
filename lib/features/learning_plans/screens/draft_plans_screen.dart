import 'package:flutter/material.dart';
import '../../../models/learning_plan.dart';
import 'create_learning_plan_screen.dart';

class DraftPlansScreen extends StatefulWidget {
  const DraftPlansScreen({super.key});

  @override
  State<DraftPlansScreen> createState() => _DraftPlansScreenState();
}

class _DraftPlansScreenState extends State<DraftPlansScreen> {
  static const green = Color(0xFF1B5E20);
  static const lime = Color(0xFFE9F7C6);

  @override
  Widget build(BuildContext context) {
    final drafts = LearningPlanRepository.draftPlans;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          'Saved Draft Plans',
          style: TextStyle(color: green, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: green),
      ),
      body: SafeArea(
        child: drafts.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: lime,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.drafts_outlined,
                          size: 48, color: green),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No draft plans saved yet',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Save your unfinished plans as drafts to publish them later.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: drafts.length,
                itemBuilder: (context, index) {
                  final draft = drafts[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE6E1D8)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: lime,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit_document,
                                    size: 20, color: green),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      draft.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${draft.tasks.length} tasks · Draft',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.grey, size: 20),
                                onPressed: () {
                                  setState(() {
                                    LearningPlanRepository.deletePlan(draft.id);
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Draft deleted')),
                                  );
                                },
                              ),
                            ],
                          ),
                          if (draft.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              draft.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade700),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CreateLearningPlanScreen(
                                            existingPlan: draft),
                                      ),
                                    ).then((_) => setState(() {}));
                                  },
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 16, color: green),
                                  label: const Text('Edit Draft',
                                      style: TextStyle(color: green)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      LearningPlanRepository.publishPlan(draft);
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Draft published as plan!')),
                                    );
                                  },
                                  style: FilledButton.styleFrom(
                                      backgroundColor: green),
                                  icon: const Icon(Icons.publish_rounded,
                                      size: 16),
                                  label: const Text('Publish'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
