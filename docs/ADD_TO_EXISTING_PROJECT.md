# Add only the posts module to your existing team project

The ZIP is a separate test project. It has **not** been merged into your college repository. First run it on Pixel 7. Do not replace the team's entire `lib` or Android folder with this download.

## Files to copy after the standalone test

1. Copy `lib/features/posts/` into the team's `lib/features/posts/`.
2. Copy `lib/core/theme.dart` only if that path is not already used. If the team already has its own theme, adapt the relative theme imports to it; do not overwrite another person's file blindly.
3. Copy the bundled assets needed for the sample posts and font, or use the team's assets. The standalone sample images are `assets/images/birthday.jpg` and `walking.jpg`.
4. Merge these dependencies into the team's existing `pubspec.yaml`, then run `flutter pub get`:

```yaml
image_picker: ^1.2.0
path_provider: ^2.1.5
share_plus: ^13.3.1
```

The standalone project's `pubspec.yaml` also shows the optional Inter font/assets registration. Keep the team's other dependencies and package name. Avoid copying the standalone `main.dart`, `app.dart`, Android build configuration or app ID over the team's files.

## Connect the existing signed-in user

The host app must obtain the real user's ID and display name from its existing authentication. Initialize once per signed-in user, not inside a widget's `build` method:

```dart
import 'features/posts/post.dart';
import 'features/posts/post_store.dart';
import 'features/posts/post_services.dart';
import 'features/posts/posts_controller.dart';
import 'features/posts/posts_feature.dart';

final author = PostAuthor(id: signedInUserId, name: signedInDisplayName);
final store = await FilePostStore.open(currentUser: author);
final controller = PostsController(store: store, currentUser: author);
await controller.initialize(); // No sample posts by default.
final media = PostMedia(store.mediaDirectory);
final feature = PostsFeature(
  controller: controller,
  media: media,
  sharing: PostSharing(media),
);
```

`signedInUserId` and `signedInDisplayName` are placeholders for the team's actual authentication values. Put `feature` in the existing navigation and dispose `controller` when its owning screen/session ends. Leave `importPreviousDemo` false in the team app; it is a compatibility option for the standalone download only.

This local store is for prototype testing. If the team needs shared posts across phones, implement `PostStore` with the team's backend and enforce authentication/permissions there. Supplying a name alone is not authentication.

## Keep attribution separate

A display name in the app is not the Git author, GitHub owner or branch name. These features correspond to Aayush's five-part assignment discussed in the conversation. Commit only the intended files on the branch your group has agreed upon. No branch switch, commit or push is performed by opening this ZIP.

The sharing dependency's requirements are listed at https://pub.dev/packages/share_plus. This standalone Android folder is aligned with Flutter 3.47.5; compare the team's build setup before changing it.
