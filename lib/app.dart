// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'features/posts/post_services.dart';
import 'features/posts/posts_controller.dart';
import 'features/posts/posts_feature.dart';

class LifeLoopApp extends StatelessWidget {
  const LifeLoopApp({
    super.key,
    required this.controller,
    required this.media,
    required this.sharing,
    this.recoveredPhotos = const [],
    this.recoveryError,
  });
  final PostsController controller;
  final PostMedia media;
  final PostSharing sharing;
  final List<String> recoveredPhotos;
  final String? recoveryError;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LifeLoop',
    theme: loopTheme(),
    debugShowCheckedModeBanner: false,
    home: PostsFeature(
      controller: controller,
      media: media,
      sharing: sharing,
      recoveredPhotos: recoveredPhotos,
      recoveryError: recoveryError,
    ),
  );
}
