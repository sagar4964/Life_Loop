import 'dart:math';

import 'package:flutter/foundation.dart';

import '../plans/plan.dart';
import '../plans/plan_store.dart';
import 'post.dart';
import 'post_store.dart';

class PostFailure implements Exception {
  const PostFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class PostsController extends ChangeNotifier {
  PostsController({
    required this.store,
    required this.currentUser,
    PlanStore? planStore,
  }) : planStore = planStore ?? MemoryPlanStore();

  final PostStore store;
  final PlanStore planStore;
  final PostAuthor currentUser;

  List<Post> _posts = [];
  List<LearningPlan> _plans = [];
  bool _saving = false;
  final Set<String> _pendingLikes = {};

  bool get saving => _saving || _pendingLikes.isNotEmpty;
  bool isLiking(String id) => _pendingLikes.contains(id);

  List<Post> get posts => List.unmodifiable(_posts);
  List<LearningPlan> get plans => List.unmodifiable(_plans);
  List<LearningPlan> get personalPlans =>
      List.unmodifiable(_plans.where((p) => p.isPersonal).toList());
  List<LearningPlan> get groupPlans =>
      List.unmodifiable(_plans.where((p) => p.isGroup).toList());

  Post byId(String id) => _posts.firstWhere((post) => post.id == id);
  LearningPlan planById(String id) =>
      _plans.firstWhere((plan) => plan.id == id);

  Future<void> initialize({bool includeSamples = false}) async {
    final saved = await store.read();
    _posts = saved ?? (includeSamples ? samplePosts() : []);
    _posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (saved == null) await store.write(_posts);

    final savedPlans = await planStore.read();
    _plans = savedPlans ?? [];
    _plans.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (savedPlans == null) await planStore.write(_plans);

    notifyListeners();
  }

  Future<LearningPlan> createPlan({
    required PlanType type,
    required String title,
    String goal = '',
    String description = '',
  }) async {
    title = title.trim();
    goal = goal.trim();
    description = description.trim();

    if (title.isEmpty) {
      throw const PostFailure('Enter a title.');
    }
    if (title.length > 100) {
      throw const PostFailure('Use 100 characters or fewer for the title.');
    }
    if (goal.isEmpty) {
      throw const PostFailure('Enter a learning goal.');
    }
    if (goal.length > 200) {
      throw const PostFailure(
        'Use 200 characters or fewer for the learning goal.',
      );
    }
    if (description.length > 1000) {
      throw const PostFailure(
        'Use 1,000 characters or fewer for the description.',
      );
    }
    if (_saving || _pendingLikes.isNotEmpty) {
      throw const PostFailure('Please wait for the current save.');
    }

    final now = DateTime.now();
    final plan = LearningPlan(
      id: '${now.microsecondsSinceEpoch}_${Random().nextInt(1 << 30)}',
      title: title,
      goal: goal,
      description: description,
      creator: currentUser,
      createdAt: now,
      type: type,
      status: 'not_started',
      tasks: const [],
      members: type == PlanType.group ? [currentUser.id] : const [],
    );

    _saving = true;
    notifyListeners();
    try {
      final nextPlans = [plan, ..._plans];
      await planStore.write(nextPlans);
      _plans = nextPlans;
    } catch (_) {
      throw const PostFailure(
        'Could not save plan. Check device storage and try again.',
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
    return plan;
  }

  Future<LearningPlan> updatePlan({
    required String id,
    required String title,
    required String goal,
    String description = '',
  }) async {
    final index = _plans.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw const PostFailure('This plan no longer exists.');
    }
    final existing = _plans[index];
    if (existing.creator.id != currentUser.id) {
      throw const PostFailure('You do not have permission to edit this plan.');
    }

    title = title.trim();
    goal = goal.trim();
    description = description.trim();

    if (title.isEmpty) {
      throw const PostFailure('Enter a title.');
    }
    if (title.length > 100) {
      throw const PostFailure('Use 100 characters or fewer for the title.');
    }
    if (goal.isEmpty) {
      throw const PostFailure('Enter a learning goal.');
    }
    if (goal.length > 200) {
      throw const PostFailure(
        'Use 200 characters or fewer for the learning goal.',
      );
    }
    if (description.length > 1000) {
      throw const PostFailure(
        'Use 1,000 characters or fewer for the description.',
      );
    }

    if (existing.title == title &&
        existing.goal == goal &&
        existing.description == description) {
      return existing;
    }

    if (_saving || _pendingLikes.isNotEmpty) {
      throw const PostFailure('Please wait for the current save.');
    }

    final updated = existing.copyWith(
      title: title,
      goal: goal,
      description: description,
      updatedAt: DateTime.now(),
    );

    _saving = true;
    notifyListeners();
    try {
      final nextPlans = List<LearningPlan>.from(_plans);
      nextPlans[index] = updated;
      await planStore.write(nextPlans);
      _plans = nextPlans;
    } catch (_) {
      throw const PostFailure(
        'Could not save plan. Check device storage and try again.',
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
    return updated;
  }

  Future<Post> create({
    required PostKind kind,
    required String body,
    String title = '',
    String location = '',
    DateTime? eventDate,
    List<String> photos = const [],
  }) async {
    body = body.trim();
    title = title.trim();
    location = location.trim();
    if (body.isEmpty) {
      throw const PostFailure('Write something before posting.');
    }
    if (kind != PostKind.text && title.isEmpty) {
      throw PostFailure(
        kind == PostKind.recap ? 'Enter the event name.' : 'Enter a title.',
      );
    }
    if (body.length > 3000 || title.length > 100 || location.length > 120) {
      throw const PostFailure(
        'Please shorten your text to fit the field limit.',
      );
    }
    if (photos.length > 5) throw const PostFailure('Choose up to 5 photos.');
    if (kind == PostKind.text && photos.isNotEmpty) {
      throw const PostFailure(
        'Add photos to a personal experience or event recap.',
      );
    }
    final now = DateTime.now();
    final post = Post(
      id: '${now.microsecondsSinceEpoch}_${Random().nextInt(1 << 30)}',
      author: currentUser,
      kind: kind,
      body: body,
      title: kind == PostKind.text ? '' : title,
      createdAt: now,
      photos: photos,
      location: kind == PostKind.recap ? location : '',
      eventDate: kind == PostKind.recap ? eventDate : null,
    );
    await _save([post, ..._posts]);
    return post;
  }

  Future<void> toggleLike(String id) async {
    if (_saving || _pendingLikes.contains(id)) {
      throw const PostFailure('Please wait for the current save.');
    }
    _pendingLikes.add(id);
    final previousPosts = List<Post>.from(_posts);
    final post = byId(id);
    final likes = {...post.likedBy};
    if (!likes.add(currentUser.id)) likes.remove(currentUser.id);
    final nextPost = post.withInteractions(likedBy: likes);
    _posts = [
      for (final p in _posts)
        if (p.id == id) nextPost else p,
    ];
    notifyListeners();
    try {
      await store.write(_posts);
    } catch (_) {
      _posts = previousPosts;
      notifyListeners();
      throw const PostFailure(
        'Could not save like. Check device storage and try again.',
      );
    } finally {
      _pendingLikes.remove(id);
      notifyListeners();
    }
  }

  Future<void> addComment(String id, String text) async {
    text = text.trim();
    if (text.isEmpty) throw const PostFailure('Write a comment first.');
    if (text.length > 1000) {
      throw const PostFailure('Use 1,000 characters or fewer.');
    }
    if (_saving || _pendingLikes.isNotEmpty) {
      throw const PostFailure('Please wait for the current save.');
    }
    _saving = true;
    final previousPosts = List<Post>.from(_posts);
    final post = byId(id);
    final nextPost = post.withInteractions(
      comments: [
        ...post.comments,
        PostComment(author: currentUser, text: text, createdAt: DateTime.now()),
      ],
    );
    _posts = [
      for (final p in _posts)
        if (p.id == id) nextPost else p,
    ];
    notifyListeners();
    try {
      await store.write(_posts);
    } catch (_) {
      _posts = previousPosts;
      notifyListeners();
      throw const PostFailure(
        'Could not save. Your draft is still here. Check device storage and try again.',
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> _save(List<Post> next) async {
    if (_saving) throw const PostFailure('Please wait for the current save.');
    _saving = true;
    notifyListeners();
    try {
      await store.write(next);
      _posts = next;
    } catch (_) {
      throw const PostFailure(
        'Could not save. Your draft is still here. Check device storage and try again.',
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}

List<Post> samplePosts() {
  final now = DateTime.now();
  return [
    Post(
      id: 'sample_birthday',
      author: const PostAuthor(id: 'riya', name: 'Riya'),
      kind: PostKind.experience,
      title: 'A little surprise, a lovely evening',
      body: 'We celebrated my friend’s birthday with a homemade cake and a few handwritten notes. The smallest things made the best memories.',
      createdAt: now.subtract(const Duration(hours: 2)),
      photos: ['assets/images/birthday.jpg'],
      likedBy: {'aarav'},
      comments: [
        PostComment(
          author: const PostAuthor(id: 'aarav', name: 'Aarav'),
          text: 'That sounds like a beautiful evening!',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
      ],
    ),
    Post(
      id: 'sample_walk',
      author: const PostAuthor(id: 'aarav', name: 'Aarav'),
      kind: PostKind.recap,
      title: 'Our weekend walk',
      body: 'Fresh air, good company and a new trail. We took it slowly and stopped for tea on the way back.',
      createdAt: now.subtract(const Duration(days: 1)),
      eventDate: DateTime(now.year, now.month, now.day - 1),
      location: 'Kathmandu',
      photos: ['assets/images/walking.jpg'],
    ),
  ];
}
