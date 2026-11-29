# LifeLoop — Aayush's Sprint 2 work only

This corrected download contains the five features discussed for Aayush's work: **text posts, personal experiences and event recaps, likes, comments, and sharing**. It is a standalone local test project for Pixel 7, using the green-and-white LifeLoop design.

The earlier download included additional LifeLoop modules. Those modules have been removed from the source and navigation. This version contains no registration/login, profile editor, bios/interests/statistics, activity planner, learning plans, invitations, rewards, gift planner, AI assistant, bookmarks or separate photo-post creation screen.

Optional photos are part of experiences and event recaps. The Flutter app shell, theme, Android folder and local storage support these five features; they are not extra project assignments.

## Open the corrected download

1. Stop the old running app in Android Studio.
2. Extract this ZIP into a **new folder**, for example `C:\Users\user\StudioProjects\LifeLoop_Aayush_Only\`.
3. In Android Studio choose **File → Open**.
4. Open the inner **lifeloop_pixel7** folder that contains **pubspec.yaml**, **lib** and **android**. Open the whole Flutter project, not just its android folder.
5. Open **View → Tool Windows → Terminal**, or press **Alt+F12**.
6. Run `flutter pub get` in that folder.
7. Start Pixel 7 in Device Manager, select it in the device selector, open `lib/main.dart`, and press Run.
8. The app opens directly to **Home feed**. Tap **Create** to test your work.

Do not extract on top of the earlier folder: ZIP extraction would leave removed modules behind. This corrected folder has the same inner project name, so check its README title when opening it.

Flutter **3.47.5 / Dart 3.13.4** is the verified toolchain for this source. No Flutter upgrade is required. A message saying newer packages are available does not mean dependency installation failed; look for **Got dependencies!**.

Terminal alternative after starting Pixel 7:

```powershell
flutter pub get
flutter devices
flutter run -d YOUR_PIXEL_DEVICE_ID
```

Replace `YOUR_PIXEL_DEVICE_ID` with the actual ID printed beside your Pixel 7, for example `emulator-5554`. If `flutter` is not recognised, use your installed path, for example `D:\develop\flutter\bin\flutter.bat pub get`.

## What each feature does

| Assigned work | Included behaviour | Main source files |
| --- | --- | --- |
| Text posts | Write a required text body and publish it to the feed | `lib/features/posts/post_editor.dart`, `posts_controller.dart` |
| Experiences and event recaps | Required title/event name and body; optional photos; optional recap date and location | `post_editor.dart`, `post.dart`, `post_widgets.dart` |
| Likes | Like/unlike once per user, with a persistent count | `posts_controller.dart`, `post_widgets.dart` |
| Comments | Read and add comments; reject blank input; preserve failed drafts | `comments_screen.dart`, `posts_controller.dart` |
| Sharing | Open Android's share chooser with the post text, event details and attached photos | `post_services.dart` |

Sharing sends the content to a chosen app. It does not generate a public URL or claim that a recipient received anything. The destination app decides how to accept text and photos.

## Why the name is “You”

The old demo used a sample account named Sagar. That was an in-app sample identity, not a GitHub branch or evidence of who was assigned a feature. This version has no login module: it uses the neutral local identity **You** from `lib/main.dart`. Sample posts by Riya and Aarav are clearly labelled **Sample post**.

When the posts feature is added to your team's app, `PostsController.currentUser` should receive the real signed-in user's ID and name. Do not hardcode a teammate's account. See `docs/ADD_TO_EXISTING_PROJECT.md`.

## Local test data

Posts, likes and comments save in the app's private `lifeloop/posts.json`; picked photos are copied into its `media` directory. These interactions are local to the device, not synced between classmates' phones. There is no server or authentication in this download.

When installed over the previous demo on the same emulator using the same development signing key, the app imports its visible posts once if `posts.json` does not exist. It maps the old active test identity to **You**, preserves post photos/likes/comments, excludes other accounts' private posts, and leaves the previous `lifeloop.json` untouched. This does not migrate accounts or plans. Uninstalling/clearing app data removes device-local data, so keep the existing installation when testing the update.

The Android application ID remains `com.lifeloop.pixel7demo`, separate from the original college repository. No GitHub repository or branch has been changed by creating this ZIP.

## Files to look at first

| File or folder | Purpose |
| --- | --- |
| `lib/main.dart` | Starts this local test app; supplies the “You” identity |
| `lib/features/posts/` | All five assigned features, including their models and local storage |
| `lib/core/theme.dart` | Green-and-white LifeLoop styling |
| `lib/app.dart` | Small test app wrapper |
| `pubspec.yaml` | Dependencies, images and font registration |
| `android/` | Android launcher/build support |
| `test/` | Behaviour and screen tests |
| `START_HERE.html` | Illustrated folder guide, opened in a web browser |

See `docs/TRY_ON_PIXEL_7.md` for the five-feature test checklist and `docs/VALIDATION.md` for what was checked here. Android's actual photo picker and share chooser still need a Pixel 7 test; no Android emulator was available in the build workspace.
