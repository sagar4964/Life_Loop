import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'post.dart';
import 'posts_controller.dart';

class PostMedia {
  PostMedia(this.directory);
  final String directory;
  final ImagePicker _picker = ImagePicker();

  File file(String reference) {
    if (!reference.startsWith('media/') ||
        reference.contains('..') ||
        reference.substring(6).contains('/') ||
        reference.contains('\\')) {
      throw const PostFailure('This photo could not be opened.');
    }
    return File('$directory/${reference.substring(6)}');
  }

  Future<List<String>> pick(int remaining) async {
    if (remaining <= 0) return [];
    final selected = await _picker.pickMultiImage(
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (selected.length > remaining) {
      throw PostFailure('Choose up to $remaining more photos.');
    }
    return _keep(selected);
  }

  Future<List<String>> recover() async {
    final lost = await _picker.retrieveLostData();
    if (lost.exception != null) {
      throw const PostFailure(
        'The interrupted photo selection could not be recovered.',
      );
    }
    return _keep((lost.files ?? []).take(5).toList());
  }

  Future<List<String>> _keep(List<XFile> files) async {
    final created = <File>[];
    try {
      await Directory(directory).create(recursive: true);
      for (final picked in files) {
        if (await picked.length() > 10 * 1024 * 1024) {
          throw const PostFailure('Choose a photo smaller than 10 MB.');
        }
        final extension = picked.path.split('.').last.toLowerCase();
        final safeExtension =
            [
              'jpg',
              'jpeg',
              'png',
              'webp',
              'heic',
              'heif',
              'gif',
            ].contains(extension)
            ? extension
            : 'jpg';
        final name =
            '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 30)}.$safeExtension';
        final destination = File('$directory/$name');
        created.add(destination);
        await picked.saveTo(destination.path);
      }
      return created.map((f) => 'media/${f.uri.pathSegments.last}').toList();
    } catch (_) {
      for (final file in created) {
        if (await file.exists()) await file.delete();
      }
      rethrow;
    }
  }
}

typedef ShareDispatch = Future<ShareResult> Function(ShareParams parameters);

/// Shares content through Android's chooser; never invents a public post URL.
class PostSharing {
  PostSharing(this.media, {ShareDispatch? dispatch})
    : dispatch = dispatch ?? SharePlus.instance.share;
  final PostMedia media;
  final ShareDispatch dispatch;

  Future<void> share(Post post, {Rect? origin}) async {
    final files = <XFile>[];
    final names = <String>[];
    for (var index = 0; index < post.photos.length; index++) {
      final path = post.photos[index];
      if (path.startsWith('assets/images/')) {
        final data = await rootBundle.load(path);
        files.add(
          XFile.fromData(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            mimeType: 'image/jpeg',
          ),
        );
        names.add('lifeloop_${index + 1}.jpg');
      } else {
        final file = media.file(path);
        if (!await file.exists()) {
          throw const PostFailure(
            'A photo is missing. Sharing was not opened.',
          );
        }
        files.add(XFile(file.path));
        names.add(file.uri.pathSegments.last);
      }
    }
    await dispatch(
      ShareParams(
        text: postShareText(post),
        title: 'Share LifeLoop post',
        subject: post.title.isEmpty ? 'LifeLoop post' : post.title,
        files: files.isEmpty ? null : files,
        fileNameOverrides: files.isEmpty ? null : names,
        sharePositionOrigin: origin,
      ),
    );
    // Selecting an app does not prove that its message was sent.
  }
}
