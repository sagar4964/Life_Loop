import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:life_loop/features/posts/post.dart';
import 'package:life_loop/features/posts/post_store.dart';
import 'package:life_loop/features/posts/post_services.dart';
import 'package:life_loop/features/posts/posts_controller.dart';

import 'test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all three post formats survive a reload, with trimmed content and photos',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store);
      for (final kind in PostKind.values) {
        await state.create(
          kind: kind,
          title: ' My story ',
          body: ' My first post ',
          location: ' Kathmandu ',
          eventDate: DateTime(2026, 11, 20),
          photos: kind == PostKind.text ? [] : ['media/saved.png'],
        );
      }
      final reloaded = await makeController(store: store);
      expect(reloaded.posts.length, 3);
      expect(reloaded.posts.every((p) => p.body == 'My first post'), isTrue);
      expect(
        reloaded.posts.map((p) => p.kind).toSet(),
        PostKind.values.toSet(),
      );
      final recap = reloaded.posts.firstWhere((p) => p.kind == PostKind.recap);
      expect(recap.location, 'Kathmandu');
      expect(recap.eventDate, DateTime(2026, 11, 20));
      expect(recap.photos, ['media/saved.png']);
      expect(reloaded.posts.last.author.name, 'You');
    },
  );
  test('blank and oversized content never changes stored posts', () async {
    final state = await makeController();
    for (final kind in PostKind.values) {
      await expectLater(
        state.create(kind: kind, title: 'Title', body: ' \n '),
        throwsA(isA<PostFailure>()),
      );
    }
    await expectLater(
      state.create(kind: PostKind.experience, body: 'Body', title: ' '),
      throwsA(isA<PostFailure>()),
    );
    await expectLater(
      state.create(kind: PostKind.recap, body: 'Body'),
      throwsA(isA<PostFailure>()),
    );
    await expectLater(
      state.create(kind: PostKind.text, body: 'x' * 3001),
      throwsA(isA<PostFailure>()),
    );
    await expectLater(
      state.create(
        kind: PostKind.experience,
        title: 'Title',
        body: 'Body',
        photos: List.filled(6, 'media/photo.jpg'),
      ),
      throwsA(isA<PostFailure>()),
    );
    await expectLater(
      state.create(
        kind: PostKind.text,
        body: 'Body',
        photos: ['media/photo.jpg'],
      ),
      throwsA(isA<PostFailure>()),
    );
    expect(state.posts, isEmpty);
  });
  test('likes are one per user, reversible and persistent', () async {
    final store = MemoryPostStore();
    final state = await makeController(store: store, samples: true);
    final id = state.posts.first.id;
    await state.toggleLike(id);
    expect(state.byId(id).likedBy, contains(testUser.id));
    expect(
      (await makeController(store: store)).byId(id).likedBy,
      contains(testUser.id),
    );
    await state.toggleLike(id);
    expect(state.byId(id).likedBy, isNot(contains(testUser.id)));
    expect(state.byId(id).likedBy, {'aarav'});
  });

  test(
    'US13: like and unlike toggles current-user identity and updates count',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post = state.posts.first;
      final initialCount = post.likedBy.length;
      expect(post.likedBy.contains(testUser.id), isFalse);

      // Like
      await state.toggleLike(post.id);
      expect(state.byId(post.id).likedBy.contains(testUser.id), isTrue);
      expect(state.byId(post.id).likedBy.length, initialCount + 1);

      // Unlike
      await state.toggleLike(post.id);
      expect(state.byId(post.id).likedBy.contains(testUser.id), isFalse);
      expect(state.byId(post.id).likedBy.length, initialCount);
    },
  );

  test(
    'US13: independent posts maintain separate likedBy sets and counts',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post1 = state.posts[0];
      final post2 = state.posts[1];
      final p1Count = post1.likedBy.length;
      final p2Count = post2.likedBy.length;

      await state.toggleLike(post1.id);
      expect(state.byId(post1.id).likedBy.length, p1Count + 1);
      expect(state.byId(post2.id).likedBy.length, p2Count);
      expect(state.byId(post2.id).likedBy.contains(testUser.id), isFalse);
    },
  );

  test(
    'US13: repeated taps on like while pending block duplicate writes',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post = state.posts.first;
      store.gate = Completer<void>();

      final firstLike = state.toggleLike(post.id);
      expect(state.isLiking(post.id), isTrue);

      await expectLater(state.toggleLike(post.id), throwsA(isA<PostFailure>()));

      store.gate!.complete();
      await firstLike;
      expect(state.isLiking(post.id), isFalse);
      expect(state.byId(post.id).likedBy.contains(testUser.id), isTrue);
    },
  );

  test('US13: older post records without likedBy default to unliked with zero likes', () async {
    final jsonWithoutLikes = {
      'id': 'legacy_1',
      'author': {'id': 'friend', 'name': 'Friend'},
      'kind': 'text',
      'body': 'Legacy text post',
      'createdAt': '2026-01-01T10:00:00.000Z',
    };
    final post = Post.fromJson(jsonWithoutLikes);
    expect(post.likedBy, isEmpty);
    expect(post.likedBy.length, 0);
  });

  test(
    'US13: failure recovery restores previous like state upon save failure',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post = state.posts.first;
      final initialLikes = Set<String>.from(post.likedBy);

      store.fail = true;
      await expectLater(state.toggleLike(post.id), throwsA(isA<PostFailure>()));

      expect(state.byId(post.id).likedBy, equals(initialLikes));
      expect(state.isLiking(post.id), isFalse);
    },
  );
  test('comments validate and persist with the current author', () async {
    final store = MemoryPostStore();
    final state = await makeController(store: store, samples: true);
    final id = state.posts.last.id;
    await expectLater(state.addComment(id, '  '), throwsA(isA<PostFailure>()));
    await expectLater(
      state.addComment(id, 'x' * 1001),
      throwsA(isA<PostFailure>()),
    );
    await state.addComment(id, ' Lovely story! ');
    final comment = (await makeController(store: store))
        .byId(id)
        .comments
        .single;
    expect(comment.text, 'Lovely story!');
    expect(comment.author.id, testUser.id);
  });

  test('US14: empty and whitespace-only comments are rejected', () async {
    final state = await makeController(samples: true);
    final id = state.posts.first.id;
    await expectLater(state.addComment(id, ''), throwsA(isA<PostFailure>()));
    await expectLater(
      state.addComment(id, '   \n\t  '),
      throwsA(isA<PostFailure>()),
    );
    await expectLater(
      state.addComment(id, 'a' * 1001),
      throwsA(isA<PostFailure>()),
    );
  });

  test(
    'US14: comments associate with correct post and current user identity',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post1 = state.posts[0];
      final post2 = state.posts[1];

      await state.addComment(post1.id, 'Comment on post 1');
      expect(state.byId(post1.id).comments.last.text, 'Comment on post 1');
      expect(state.byId(post1.id).comments.last.author.id, testUser.id);
      expect(
        state.byId(post2.id).comments.any((c) => c.text == 'Comment on post 1'),
        isFalse,
      );
    },
  );

  test('US14: saving, reloading and older records without comments', () async {
    final store = MemoryPostStore();
    final state = await makeController(store: store, samples: true);
    final post = state.posts.first;

    await state.addComment(post.id, 'Persisted comment');

    final reloaded = await makeController(store: store);
    expect(
      reloaded.byId(post.id).comments.any((c) => c.text == 'Persisted comment'),
      isTrue,
    );

    final legacyJson = {
      'id': 'legacy_2',
      'author': {'id': 'aarav', 'name': 'Aarav'},
      'kind': 'text',
      'body': 'Old post without comments field',
      'createdAt': '2026-01-01T12:00:00Z',
    };
    final legacyPost = Post.fromJson(legacyJson);
    expect(legacyPost.comments, isEmpty);
  });

  test(
    'US14/US13: comments and pending likes preserve each other\'s changes',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final post = state.posts.first;

      await state.toggleLike(post.id);
      expect(state.byId(post.id).likedBy, contains(testUser.id));

      await state.addComment(post.id, 'Comment after like');
      expect(state.byId(post.id).likedBy, contains(testUser.id));
      expect(state.byId(post.id).comments.last.text, 'Comment after like');
    },
  );

  test('US15: share text payload includes kind, author, title, body, date and location', () async {
    final post = Post(
      id: 'recap_1',
      author: const PostAuthor(id: 'aayush', name: 'Aayush'),
      kind: PostKind.recap,
      title: 'Graduation Ceremony',
      body: 'Celebrated with classmates!',
      createdAt: DateTime(2026, 11, 20),
      eventDate: DateTime(2026, 11, 19),
      location: 'Kathmandu',
    );
    final shareText = postShareText(post);
    expect(shareText, contains('Event recap · LifeLoop'));
    expect(shareText, contains('By Aayush'));
    expect(shareText, contains('Graduation Ceremony'));
    expect(shareText, contains('Celebrated with classmates!'));
    expect(shareText, contains('19 Nov 2026'));
    expect(shareText, contains('Kathmandu'));
  });

  test('US15: share cancellation or dismissal does not mutate post, likes, or comments', () async {
    final store = MemoryPostStore();
    final state = await makeController(store: store, samples: true);
    final postBefore = jsonEncode(state.posts.first.toJson());

    final service = PostSharing(
      PostMedia('/tmp'),
      dispatch: (_) async => const ShareResult('', ShareResultStatus.dismissed),
    );

    await service.share(state.posts.first);
    expect(jsonEncode(state.posts.first.toJson()), equals(postBefore));
  });
  test(
    'failed writes retain the previous post, like and comment state',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      final before = jsonEncode(state.posts.map((p) => p.toJson()).toList());
      store.fail = true;
      await expectLater(
        state.create(kind: PostKind.text, body: 'Draft'),
        throwsA(isA<PostFailure>()),
      );
      await expectLater(
        state.toggleLike(state.posts.first.id),
        throwsA(isA<PostFailure>()),
      );
      await expectLater(
        state.addComment(state.posts.first.id, 'Draft comment'),
        throwsA(isA<PostFailure>()),
      );
      expect(jsonEncode(state.posts.map((p) => p.toJson()).toList()), before);
      expect(state.saving, isFalse);
    },
  );
  test(
    'a repeated publish during a pending write does not create duplicates',
    () async {
      final store = MemoryPostStore();
      final state = await makeController(store: store);
      store.gate = Completer<void>();
      final first = state.create(kind: PostKind.text, body: 'First');
      await expectLater(
        state.create(kind: PostKind.text, body: 'Duplicate'),
        throwsA(isA<PostFailure>()),
      );
      store.gate!.complete();
      await first;
      expect(state.posts.length, 1);
      expect(state.posts.single.body, 'First');
    },
  );
  test(
    'file store survives reopening and leaves malformed data untouched',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeloop-posts-');
      addTearDown(() => dir.delete(recursive: true));
      final store = FilePostStore(dir, currentUser: testUser);
      final state = PostsController(store: store, currentUser: testUser);
      await state.initialize();
      await state.create(kind: PostKind.text, body: 'Saved on disk');
      final restored = PostsController(
        store: FilePostStore(dir, currentUser: testUser),
        currentUser: testUser,
      );
      await restored.initialize();
      expect(restored.posts.single.body, 'Saved on disk');
      final json = File('${dir.path}/posts.json');
      await json.writeAsString('broken JSON');
      await expectLater(store.read(), throwsFormatException);
      expect(await json.readAsString(), 'broken JSON');
    },
  );
  test('previous demo migration imports visible posts once without modifying its data', () async {
    final dir = await Directory.systemTemp.createTemp('lifeloop-legacy-');
    addTearDown(() => dir.delete(recursive: true));
    final old = File('${dir.path}/lifeloop.json');
    final data = {
      'sessionId': 'demo',
      'users': [
        {'id': 'demo', 'name': 'Old test user'},
        {'id': 'friend', 'name': 'Friend'},
      ],
      'activities': [
        {'id': 'leave-this-alone'},
      ],
      'posts': [
        {
          'id': 'own',
          'authorId': 'demo',
          'kind': 'experience',
          'title': 'My trip',
          'body': 'Body',
          'createdAt': '2026-11-20T10:00:00Z',
          'isPublic': false,
          'photos': ['media/old.jpg'],
          'likedBy': ['demo', 'friend'],
          'comments': [
            {
              'authorId': 'demo',
              'text': 'Comment',
              'createdAt': '2026-11-20T10:00:00Z',
            },
          ],
        },
        {
          'id': 'public',
          'authorId': 'friend',
          'kind': 'text',
          'body': 'Hello',
          'createdAt': '2026-11-20T10:00:00Z',
          'isPublic': true,
        },
        {
          'id': 'private',
          'authorId': 'friend',
          'kind': 'text',
          'body': 'Private',
          'createdAt': '2026-11-20T10:00:00Z',
          'isPublic': false,
        },
      ],
    };
    final before = jsonEncode(data);
    await old.writeAsString(before);
    final store = FilePostStore(
      dir,
      currentUser: testUser,
      importPreviousDemo: true,
    );
    final posts = (await store.read())!;
    expect(posts.map((p) => p.id), ['own', 'public']);
    expect(posts.first.author.name, 'You');
    expect(posts.first.comments.single.author.id, testUser.id);
    expect(posts.first.likedBy, {'local_user', 'friend'});
    expect(posts.first.photos, ['media/old.jpg']);
    expect((await store.read())!.length, 2);
    expect(await old.readAsString(), before);
  });
  test(
    'share dispatch gets the full recap, metadata and attached local photo',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeloop-share-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/photo.png');
      await file.writeAsBytes([1, 2, 3]);
      ShareParams? sent;
      final service = PostSharing(
        PostMedia(dir.path),
        dispatch: (params) async {
          sent = params;
          return const ShareResult('test', ShareResultStatus.success);
        },
      );
      final post = Post(
        id: 'one',
        author: testUser,
        kind: PostKind.recap,
        title: 'College event',
        body: 'We made it!',
        createdAt: DateTime(2026, 11, 24),
        eventDate: DateTime(2026, 11, 23),
        location: 'Kathmandu',
        photos: ['media/photo.png'],
      );
      await service.share(post);
      expect(sent!.text, contains('College event'));
      expect(sent!.text, contains('23 Nov 2026'));
      expect(sent!.text, contains('Kathmandu'));
      expect(sent!.files!.single.path, file.path);
      expect(sent!.fileNameOverrides, ['photo.png']);
      expect(sent!.text, isNot(contains('https://')));
    },
  );
  test('share opens no chooser if an attachment is missing; path escape is rejected', () async {
    var dispatched = false;
    final media = PostMedia('/missing/lifeloop-test');
    final service = PostSharing(
      media,
      dispatch: (_) async {
        dispatched = true;
        return const ShareResult('', ShareResultStatus.dismissed);
      },
    );
    final post = Post(
      id: 'one',
      author: testUser,
      kind: PostKind.experience,
      title: 'Story',
      body: 'Body',
      createdAt: DateTime.now(),
      photos: ['media/missing.jpg'],
    );
    await expectLater(service.share(post), throwsA(isA<PostFailure>()));
    expect(dispatched, isFalse);
    expect(
      () => media.file('media/../private.json'),
      throwsA(isA<PostFailure>()),
    );
  });
}
