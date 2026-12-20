import 'dart:io';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:life_loop/app.dart';
import 'package:life_loop/core/theme.dart';
import 'package:life_loop/features/posts/post.dart';
import 'package:life_loop/features/posts/post_editor.dart';
import 'package:life_loop/features/posts/comments_screen.dart';
import 'package:life_loop/features/posts/posts_feature.dart';
import 'package:life_loop/features/posts/post_services.dart';
import 'package:life_loop/features/posts/posts_controller.dart';

import 'test_support.dart';

const capture = bool.fromEnvironment('CAPTURE_PREVIEWS');
const boundaryKey = Key('preview');
bool fontsLoaded = false;
Future<void> prepare(
  WidgetTester tester, {
  double scale = 1,
  double width = 393,
}) async {
  tester.view.physicalSize = Size(width, 852);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (fontsLoaded) return;
  fontsLoaded = true;
  await (FontLoader(
    'Inter',
  )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  if (find.byType(Scaffold).evaluate().isNotEmpty) {
    final context = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      for (final name in ['birthday', 'walking']) {
        await precacheImage(AssetImage('assets/images/$name.jpg'), context);
      }
    });
    await tester.pumpAndSettle();
  }
}

Future<void> photo(WidgetTester tester, String name) async {
  if (!capture) return;
  await tester.runAsync(() async {
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final image = await render.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory('docs/previews').create(recursive: true);
    await File('docs/previews/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

PostSharing fakeSharing({void Function(ShareParams)? onShare}) => PostSharing(
  PostMedia('/tmp/photos'),
  dispatch: (p) async {
    onShare?.call(p);
    return const ShareResult('test', ShareResultStatus.success);
  },
);
Widget app(PostsController controller, {PostSharing? sharing}) =>
    RepaintBoundary(
      key: boundaryKey,
      child: LifeLoopApp(
        controller: controller,
        media: PostMedia('/tmp/photos'),
        sharing: sharing ?? fakeSharing(),
      ),
    );
Widget screen(PostsController controller, Widget child) => PostsScope(
  controller: controller,
  media: PostMedia('/tmp/photos'),
  sharing: fakeSharing(),
  child: RepaintBoundary(
    key: boundaryKey,
    child: MaterialApp(
      theme: loopTheme(),
      debugShowCheckedModeBanner: false,
      home: child,
    ),
  ),
);
Future<void> createTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Create'),
    ),
  );
  await settle(tester);
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  testWidgets('only Home and Create; only the three assigned post forms', (
    tester,
  ) async {
    await prepare(tester);
    final state = await makeController(samples: true);
    await tester.pumpWidget(app(state));
    await settle(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(2));
    for (final extra in ['AI', 'My Learnings', 'Explore', 'Profile', 'Login']) {
      expect(find.text(extra), findsNothing);
    }
    await photo(tester, 'home');
    await createTab(tester);
    expect(find.text('Text post'), findsOneWidget);
    expect(find.text('Personal experience'), findsOneWidget);
    expect(find.text('Event recap'), findsOneWidget);
    await photo(tester, 'create');
    expect(tester.takeException(), isNull);
  });
  for (final kind in PostKind.values) {
    testWidgets('${kind.label} can be composed and published to the feed', (
      tester,
    ) async {
      await prepare(tester);
      final state = await makeController();
      await tester.pumpWidget(app(state));
      await settle(tester);
      await createTab(tester);
      await tester.tap(find.text(kind.label));
      await settle(tester);
      await tester.tap(find.byKey(const Key('publish-post')));
      await settle(tester);
      expect(find.text('Write something before posting.'), findsOneWidget);
      if (kind != PostKind.text) {
        await tester.enterText(
          find.byKey(const Key('post-title')),
          'My first story',
        );
      }
      await tester.enterText(
        find.byKey(const Key('post-body')),
        'I tried something new with my friends.',
      );
      tester.testTextInput.hide();
      await settle(tester);
      expect(find.text('Write something before posting.'), findsNothing);
      expect(find.text('Enter a title.'), findsNothing);
      await photo(tester, kind.name);
      await tester.tap(find.byKey(const Key('publish-post')));
      await settle(tester);
      expect(state.posts.single.kind, kind);
      expect(find.text('Home feed'), findsOneWidget);
      expect(
        find.text('I tried something new with my friends.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('like, comment and share actions work from a card', (
    tester,
  ) async {
    await prepare(tester);
    final state = await makeController();
    await state.create(kind: PostKind.text, body: 'A thought for today.');
    ShareParams? sent;
    await tester.pumpWidget(
      app(state, sharing: fakeSharing(onShare: (p) => sent = p)),
    );
    await settle(tester);
    await tester.tap(find.text('Like'));
    await settle(tester);
    expect(find.text('Liked'), findsOneWidget);
    await tester.tap(find.text('Share'));
    await settle(tester);
    expect(sent!.text, contains('A thought for today.'));
    await tester.tap(find.text('Comment'));
    await settle(tester);
    await tester.tap(find.byTooltip('Send comment'));
    await settle(tester);
    expect(find.text('Write a comment first.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('comment-input')),
      'Thanks for sharing!',
    );
    await tester.tap(find.byTooltip('Send comment'));
    await settle(tester);
    expect(state.posts.single.comments.single.text, 'Thanks for sharing!');
    tester.testTextInput.hide();
    await settle(tester);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await photo(tester, 'comments');
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'US13: post card updates like icon, label, count and handles save failure gracefully',
    (tester) async {
      await prepare(tester);
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      await tester.pumpWidget(app(state));
      await settle(tester);

      // Verify initial state of sample post
      expect(find.text('1 like  ·  1 comment'), findsOneWidget);
      expect(find.text('Like'), findsNWidgets(2));

      // Tap Like on first post
      await tester.tap(find.text('Like').first);
      await settle(tester);

      // Count increases to 2 likes and label changes to Liked
      expect(find.text('2 likes  ·  1 comment'), findsOneWidget);
      expect(find.text('Liked'), findsOneWidget);

      // Tap Liked again to unlike
      await tester.tap(find.text('Liked'));
      await settle(tester);

      expect(find.text('1 like  ·  1 comment'), findsOneWidget);
      expect(find.text('Liked'), findsNothing);

      // Test save failure recovery in UI
      store.fail = true;
      await tester.tap(find.text('Like').first);
      await settle(tester);

      // Error snackbar shown, count remains 1 like, state reverted
      expect(
        find.text('Could not save like. Check device storage and try again.'),
        findsOneWidget,
      );
      expect(find.text('1 like  ·  1 comment'), findsOneWidget);
      expect(find.text('Liked'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'US14 & US15: comments screen rejects blank input inline and share dispatches payload',
    (tester) async {
      await prepare(tester);
      final state = await makeController(samples: true);
      ShareParams? sent;
      await tester.pumpWidget(
        app(state, sharing: fakeSharing(onShare: (p) => sent = p)),
      );
      await settle(tester);

      // Open comments for first post
      await tester.tap(find.text('Comment').first);
      await settle(tester);

      // Tap send with empty input
      await tester.tap(find.byTooltip('Send comment'));
      await settle(tester);
      expect(find.text('Write a comment first.'), findsOneWidget);

      // Enter valid comment and send
      await tester.enterText(
        find.byKey(const Key('comment-input')),
        '  Great update!  ',
      );
      await tester.tap(find.byTooltip('Send comment'));
      await settle(tester);

      expect(find.text('Great update!'), findsOneWidget);
      expect(state.posts.first.comments.last.text, 'Great update!');

      // Pop back to feed
      tester.binding.handlePopRoute();
      await settle(tester);

      // Share post
      await tester.tap(find.text('Share').first);
      await settle(tester);

      expect(sent, isNotNull);
      expect(sent!.text, contains('LifeLoop'));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'wrapped stories stay readable and longer posts can be expanded',
    (tester) async {
      await prepare(tester);
      final state = await makeController();
      final text = List.generate(8, (i) => 'Story line ${i + 1}').join('\n');
      await state.create(kind: PostKind.text, body: text);
      await tester.pumpWidget(app(state));
      await settle(tester);
      expect(find.text('Read more'), findsOneWidget);
      await tester.tap(find.text('Read more'));
      await settle(tester);
      final rendered = tester.widget<Text>(find.text(text));
      expect(rendered.maxLines, isNull);
      expect(rendered.overflow, TextOverflow.visible);
      expect(find.text('Show less'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'save failure leaves the written post and comment drafts in place',
    (tester) async {
      await prepare(tester);
      final store = MemoryPostStore();
      final state = await makeController(store: store, samples: true);
      await tester.pumpWidget(
        screen(state, const PostEditor(kind: PostKind.text)),
      );
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('post-body')),
        'Keep my draft',
      );
      store.fail = true;
      await tester.tap(find.byKey(const Key('publish-post')));
      await settle(tester);
      expect(find.text('Keep my draft'), findsOneWidget);
      expect(state.posts.length, 2);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      await tester.pumpWidget(
        screen(state, CommentsScreen(postId: state.posts.last.id)),
      );
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('comment-input')),
        'Keep my comment',
      );
      await tester.tap(find.byTooltip('Send comment'));
      await settle(tester);
      expect(find.text('Keep my comment'), findsOneWidget);
      expect(state.posts.last.comments, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('phone layouts remain usable at narrow width and larger text', (
    tester,
  ) async {
    await prepare(tester, scale: 1.3, width: 360);
    final state = await makeController(samples: true);
    await tester.pumpWidget(app(state));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await createTab(tester);
    expect(tester.takeException(), isNull);
    for (final kind in PostKind.values) {
      await tester.pumpWidget(
        screen(state, PostEditor(key: ValueKey(kind), kind: kind)),
      );
      await settle(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await settle(tester);
      expect(tester.takeException(), isNull);
    }
  });
}
