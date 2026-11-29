import 'dart:async';
import 'dart:convert';

import 'package:life_loop/features/posts/post.dart';
import 'package:life_loop/features/posts/post_store.dart';
import 'package:life_loop/features/posts/posts_controller.dart';

const testUser = PostAuthor(id: 'local_user', name: 'You');

class MemoryPostStore implements PostStore {
  List<dynamic>? data;
  bool fail = false;
  Completer<void>? gate;
  @override
  String get mediaDirectory => '/tmp/lifeloop-test-media';
  @override
  Future<List<Post>?> read() async => data
      ?.map((p) => Post.fromJson(Map<String, dynamic>.from(p as Map)))
      .toList();
  @override
  Future<void> write(List<Post> posts) async {
    if (gate != null) await gate!.future;
    if (fail) throw Exception('Simulated full disk');
    data =
        jsonDecode(jsonEncode(posts.map((p) => p.toJson()).toList())) as List;
  }
}

Future<PostsController> makeController({
  MemoryPostStore? store,
  bool samples = false,
}) async {
  final controller = PostsController(
    store: store ?? MemoryPostStore(),
    currentUser: testUser,
  );
  await controller.initialize(includeSamples: samples);
  return controller;
}
