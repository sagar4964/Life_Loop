import 'package:flutter/material.dart';
import 'view/profile/profile_screen.dart';
import 'features/challenges/screens/posts_preview_page.dart';
import 'features/challenges/screens/create_post_page.dart';
import 'features/challenges/posts_controller.dart';
import 'features/challenges/data/post_storage.dart';
import 'features/challenges/services/post_sharer.dart';
import 'features/challenges/models/post.dart';
import 'features/learning_plans/screens/create_learning_plan_screen.dart';
import 'features/learning_plans/screens/draft_plans_screen.dart';
import 'models/post_model.dart';
import 'login_page.dart';

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final _captionController = TextEditingController();
  bool _hasPhoto = false;
  int _selectedChoiceIndex = 0; // 0: Photo Post, 1: Text Post, 2: Progress Challenge, 3: Learning Plan
  PostVisibility _photoPostVisibility = PostVisibility.public;

  final _postsController = PostsController(
    storage: const AndroidPostStorage(),
    currentUser: const PostAuthor(id: 'local_user', name: 'You'),
  );

  @override
  void dispose() {
    _captionController.dispose();
    _postsController.dispose();
    super.dispose();
  }

  void _publishPhotoPost() {
    if (_captionController.text.trim().isEmpty && !_hasPhoto) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a photo or caption before publishing.')),
      );
      return;
    }

    PostRepository.addPost(_captionController.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Photo post published (${_photoPostVisibility.label})!'),
      ),
    );
    _captionController.clear();
    setState(() {
      _hasPhoto = false;
    });
  }

  Future<void> _openComposer(PostKind kind) async {
    await _postsController.load();
    if (!mounted) return;
    if (!_postsController.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_postsController.loadError ?? 'Could not load posts.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostPage(controller: _postsController, initialKind: kind),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _selectedChoiceIndex = 0; // reset back to photo post view
        });
      }
    });
  }

  void _openLearningPlanCreator() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateLearningPlanScreen(),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _selectedChoiceIndex = 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1B5E20);
    const lime = Color(0xFFE9F7C6);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco, color: green, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              'LifeLoop',
              style: TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.drafts_outlined, color: green),
            tooltip: 'Draft Plans',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DraftPlansScreen()),
              );
            },
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            icon: const Icon(Icons.login, size: 16, color: green),
            label: const Text('Log In', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: TextButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.person, color: green),
              label: const Text('Profile', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(
                backgroundColor: lime,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              // Choices at top: Photo Post, Text Post, Progress Challenge, Learning Plan
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Photo Post'),
                      selected: _selectedChoiceIndex == 0,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedChoiceIndex = 0);
                      },
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selectedChoiceIndex == 0 ? green : Colors.black87,
                        fontWeight: _selectedChoiceIndex == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Text Post'),
                      selected: _selectedChoiceIndex == 1,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedChoiceIndex = 1);
                          _openComposer(PostKind.text);
                        }
                      },
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selectedChoiceIndex == 1 ? green : Colors.black87,
                        fontWeight: _selectedChoiceIndex == 1 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Progress Challenge'),
                      selected: _selectedChoiceIndex == 2,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedChoiceIndex = 2);
                          _openComposer(PostKind.progressUpdate);
                        }
                      },
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selectedChoiceIndex == 2 ? green : Colors.black87,
                        fontWeight: _selectedChoiceIndex == 2 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Learning Plan'),
                      selected: _selectedChoiceIndex == 3,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedChoiceIndex = 3);
                          _openLearningPlanCreator();
                        }
                      },
                      selectedColor: lime,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selectedChoiceIndex == 3 ? green : Colors.black87,
                        fontWeight: _selectedChoiceIndex == 3 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_a_photo_outlined,
                    size: 36,
                    color: green,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Create Photo Post',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Publish photos with captions to share visual updates with the community.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 20),

              // Visibility options directly on form
              const Text(
                'Who can view this post?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: green),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: PostVisibility.values.map((vis) {
                  final isSelected = _photoPostVisibility == vis;
                  return ChoiceChip(
                    avatar: Icon(
                      vis.icon,
                      size: 16,
                      color: isSelected ? green : Colors.grey,
                    ),
                    label: Text(vis.label),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _photoPostVisibility = vis);
                    },
                    selectedColor: lime,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? green : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Photo Picker Box
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE6E1D8)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      _hasPhoto = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Photo attached successfully!')),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _hasPhoto ? Icons.check_circle : Icons.add_a_photo_outlined,
                        size: 48,
                        color: _hasPhoto ? Colors.green : green,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _hasPhoto ? 'Photo Attached (Tap to change)' : 'Tap to select photo',
                        style: TextStyle(
                          color: _hasPhoto ? Colors.green.shade700 : green,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Caption input
              const Text(
                'Caption',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: green),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _captionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Share a visual update with the community...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE6E1D8)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: green, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Publish Button
              FilledButton(
                onPressed: _publishPhotoPost,
                style: FilledButton.styleFrom(
                  backgroundColor: green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text(
                  'Publish Post',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // 1 for Create
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PostsPreviewPage(
                  controller: PostsController(
                    storage: const AndroidPostStorage(),
                    currentUser: const PostAuthor(id: 'local_user', name: 'You'),
                  ),
                  sharer: const AndroidPostSharer(),
                ),
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.feed_outlined),
            activeIcon: Icon(Icons.feed),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_rounded),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
