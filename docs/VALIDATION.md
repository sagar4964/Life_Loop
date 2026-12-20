# Validation — posts-only correction

Toolchain: Flutter 3.47.5 stable / Dart 3.13.4. Source version: 1.1.0+3.

Final results: **18 tests passed** and **Flutter analyze found no issues**.

The automated checks cover:

- Creating and reloading text posts, experiences and event recaps, including their event details/photo references.
- Required fields, whitespace, content limits and photo-count limits.
- Persistent like/unlike behaviour and comments with the current author.
- Failed writes keeping the previous saved state and retaining written drafts.
- Duplicate-submit protection while a save is pending.
- Actual JSON file reopening and preserving unreadable files.
- One-time import from the earlier demo, preserving its source file and excluding other users' private posts.
- Share payload text, date, location and attachments; missing-photo handling.
- Exactly two navigation destinations and exactly three create-post options.
- Publishing each kind through its form; like/comment/share actions through cards.
- Layout at a 393 × 852 logical viewport, and a narrower 360-wide viewport with 130% text.

See `analyze_output.txt` and `test_output.txt` for the final command results. The preview PNG files are rendered from the real Flutter widgets, not design mockups.

No Android SDK/emulator is available in this workspace, so an APK build, installation, actual gallery selection and the native Android chooser were not executed here. Run the steps in `TRY_ON_PIXEL_7.md` on the user's Pixel 7. Share dispatch is intercepted in automated tests; those tests do not prove delivery to an external app.

This is a local prototype, with no online accounts, multi-device social service or AI. It does not touch the user's existing GitHub repository.
