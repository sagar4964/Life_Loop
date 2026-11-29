# Test only Aayush's five features on Pixel 7

Open the corrected `lifeloop_pixel7` folder, run `flutter pub get`, select Pixel 7 and Run. This version opens directly to Home feed as **You**. Only **Home** and **Create** appear in the bottom bar.

1. **Text posts:** Create → Text post. Try publishing an empty or spaces-only body; it should explain what is missing. Write a sentence and publish. It should appear at the top of Home feed under You.
2. **Experiences and recaps:** Create a Personal experience with a title, body and optional gallery photo. Create an Event recap with event name, recap, optional past date, location and photos. Open a photo from its card. Swipe sideways through multiple photos. Up to five photos are allowed. There is no standalone Photo post option.
3. **Likes:** Like a post, then tap Liked to undo it. The count should increase/decrease by one. Close and reopen the app to check the final choice remains.
4. **Comments:** Open Comment on a post. Try a blank comment, then send a real one. The error should not cover Send. Reopen the app and check that the comment remains with the correct post.
5. **Sharing:** Tap Share on a text post and on a recap with a photo. Android's chooser should open. Choose an installed destination that supports the content. Check that the post text and, where supported by that destination, the photos arrive. Cancel once and check the app stays usable. The app does not claim that a message was delivered.

For gallery testing, put a test photo in the emulator's Photos/Files app first; an empty emulator may have no pictures. The actual picker and chooser need this device test; automated tests verify data/dispatch but cannot prove another app accepted a message.

Data is saved only on this emulator/phone. Clearing storage or uninstalling deletes local data. Regular Stop/Run and closing/reopening preserve it.

If there is an error, copy the **first red error text** from Run or Terminal. The message that newer dependency versions are available is not itself a failure.
