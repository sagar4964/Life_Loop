// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'core/theme.dart';
import 'features/plans/plan_store.dart';
import 'features/posts/post.dart';
import 'features/posts/post_services.dart';
import 'features/posts/post_store.dart';
import 'features/posts/post_widgets.dart';
import 'features/posts/posts_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (_) {
    debugPrint('Firebase unavailable. Local activities can still be used.');
  }
  runApp(const _Bootstrap());
}

/// A neutral local identity for testing, not an account or a Git author.
const localTestUser = PostAuthor(id: 'local_user', name: 'You');

class _Bootstrap extends StatefulWidget {
  const _Bootstrap();
  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  PostsController? controller;
  late Future<LifeLoopApp> loading = load();

  Future<LifeLoopApp> load() async {
    controller?.dispose();
    final store = await FilePostStore.open(
      currentUser: localTestUser,
      importPreviousDemo: true,
    );
    final planStore = await FilePlanStore.open(
      currentUser: localTestUser,
    );
    final next = PostsController(
      store: store,
      planStore: planStore,
      currentUser: localTestUser,
    );
    controller = next;
    await next.initialize(includeSamples: true);
    final media = PostMedia(store.mediaDirectory);
    var photos = <String>[];
    String? recoveryError;
    try {
      photos = await media.recover();
    } catch (error) {
      recoveryError = postError(error);
    }
    return LifeLoopApp(
      controller: next,
      media: media,
      sharing: PostSharing(media),
      recoveredPhotos: photos,
      recoveryError: recoveryError,
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<LifeLoopApp>(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasData) return snapshot.data!;
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: loopTheme(),
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: snapshot.hasError
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.folder_outlined,
                            size: 46,
                            color: LoopColors.green,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Your saved posts could not be opened.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your files have been kept. Check device storage and try again.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: () => setState(() => loading = load()),
                            child: const Text('Try again'),
                          ),
                        ],
                      )
                    : const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LifeLoopBrand(),
                          SizedBox(height: 24),
                          CircularProgressIndicator(),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
