import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'post.dart';

abstract class PostStore {
  Future<List<Post>?> read();
  Future<void> write(List<Post> posts);
  String get mediaDirectory;
}

/// Local test storage. A team backend can implement PostStore later.
class FilePostStore implements PostStore {
  FilePostStore(
    this.directory, {
    required this.currentUser,
    this.importPreviousDemo = false,
  });
  final Directory directory;
  final PostAuthor currentUser;
  final bool importPreviousDemo;
  static Future<FilePostStore> open({
    required PostAuthor currentUser,
    bool importPreviousDemo = false,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/lifeloop');
    await Directory('${directory.path}/media').create(recursive: true);
    return FilePostStore(
      directory,
      currentUser: currentUser,
      importPreviousDemo: importPreviousDemo,
    );
  }

  File get _file => File('${directory.path}/posts.json');
  @override
  String get mediaDirectory => '${directory.path}/media';
  @override
  Future<List<Post>?> read() async {
    if (await _file.exists()) {
      final data = jsonDecode(await _file.readAsString()) as Map;
      if (data['schemaVersion'] != 1) {
        throw const FormatException('Unsupported posts format');
      }
      return (data['posts'] as List)
          .map((p) => Post.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList();
    }
    final previous = File('${directory.path}/lifeloop.json');
    if (!importPreviousDemo || !await previous.exists()) return null;
    // Read the old demo once; never overwrite its accounts or activity data.
    final posts = importLegacyPosts(
      Map<String, dynamic>.from(
        jsonDecode(await previous.readAsString()) as Map,
      ),
      currentUser,
    );
    await write(posts);
    return posts;
  }

  @override
  Future<void> write(List<Post> posts) async {
    await directory.create(recursive: true);
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'schemaVersion': 1,
        'posts': posts.map((p) => p.toJson()).toList(),
      }),
      flush: true,
    );
    // Atomic on Android: an incomplete write cannot replace the previous JSON.
    await temporary.rename(_file.path);
  }
}

/// Compatibility only, not an account/profile feature.
List<Post> importLegacyPosts(
  Map<String, dynamic> data,
  PostAuthor currentUser,
) {
  final session = data['sessionId'] as String? ?? 'demo';
  final names = <String, String>{
    for (final u in data['users'] as List? ?? [])
      u['id'] as String: u['name'] as String,
  };
  String mapId(String id) => id == session ? currentUser.id : id;
  PostAuthor author(String id) => id == session
      ? currentUser
      : PostAuthor(id: id, name: names[id] ?? 'Member');
  return (data['posts'] as List? ?? [])
      .where((p) => p['isPublic'] != false || p['authorId'] == session)
      .map(
        (p) => Post(
          id: p['id'] as String,
          author: author(p['authorId'] as String),
          kind: switch (p['kind']) {
            'experience' => PostKind.experience,
            'recap' => PostKind.recap,
            _ => PostKind.text,
          },
          title: p['title'] as String? ?? '',
          body: p['body'] as String? ?? '',
          createdAt: DateTime.parse(p['createdAt'] as String),
          eventDate: p['eventDate'] == null
              ? null
              : DateTime.parse(p['eventDate'] as String),
          location: p['location'] as String? ?? '',
          photos: List<String>.from(p['photos'] as List? ?? []),
          likedBy: (p['likedBy'] as List? ?? [])
              .map((id) => mapId(id as String))
              .toSet(),
          comments: (p['comments'] as List? ?? [])
              .map(
                (c) => PostComment(
                  author: author(c['authorId'] as String),
                  text: c['text'] as String,
                  createdAt: DateTime.parse(c['createdAt'] as String),
                ),
              )
              .toList(),
        ),
      )
      .toList();
}
