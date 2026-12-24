# Habitrue for iOS

Open this folder as a separate copy in the Mac lab. The source is based on HabitrueiOS main at e1e2c09. Keep your current checkout and any local Firebase files until you have tested the update.

## Present the demo

After the normal Xcode setup below, tap **Try demo** on the login screen or in Settings. You can demonstrate the app without signing in or signing out. The demo starts with a fresh 60-day history ending on the device’s current day.

1. **Today** starts at 3 of 6 habits complete, with 208 check-ins and a 20-day reading streak.
2. Choose **Simulate arrival → Gym** to bring Strength training to the top. Switch to **Campus library** to bring back Read 10 pages. The places are simulated, so you can do this in the classroom without GPS.
3. Complete **Read 10 pages**. Today moves to 4 of 6 and the streak reaches 21 days. Open **Badges** to show the newly unlocked 21-Day Sprint.
4. In **Stats**, explore the seven-day chart, tap calendar cells and step back one month. Add or delete a sample habit if you want to show the controls.
5. **Reset** restores the sample history. **Exit** discards the session and takes you back to the screen you started from. The theme switch in the demo header is temporary.

Demo changes stay in memory. They do not update your real habits, profile, badges, reminders, Firebase account or widget. The normal build still needs the Firebase configuration file. The Mac check script includes checks for the sample dates and the 21-day milestone.

## Connect Firebase

1. Open your Habitrue project in the [Firebase console](https://console.firebase.google.com/). In Authentication → Sign-in method, enable Google, select a support email if prompted and save. Keep Email/Password enabled if you use it.
2. In Project settings → General → Your apps, select the **iOS app for Habitrue**. Download a fresh GoogleService-Info.plist with CLIENT_ID and REVERSED_CLIENT_ID. Place it next to Habitrue.xcodeproj, outside the inner Habitrue source folder. The project already includes the resource. Do not drag in a second reference or add it to the widget.
3. Open Habitrue.xcodeproj with Xcode 26 or later and let Swift packages resolve. The project uses com.example.Habitrue by default. If your Firebase iOS registration uses a different identifier, set HABITRUE_BUNDLE_ID under the blue **project** → Build Settings → User-Defined for both configurations. The widget appends .widget to this identifier.
4. Select the **Habitrue** scheme and an iPhone simulator running iOS 18.2 or later. Build and run. The Prepare URL schemes phase reads the local plist and registers the reversed client ID along with habitrue://stats. Keep the Firebase file out of Git. The extension receives only aggregate statistics.

## Enable sharing on an iPhone

Select the same signing team for Habitrue and HabitrueWidget. Both targets have the App Groups entitlement. Verify that the same group is registered and selected in Signing & Capabilities on both. The default is group.com.example.Habitrue.stats. If the group is unavailable, set HABITRUE_APP_GROUP in project Build Settings to an available group registered for your team. Keep the group identical in the two entitlements and the built Info.plist files. If your team cannot provision App Groups, use the simulator for the lab demo.

## Check the app

- Tap Continue with Google on the login screen without typing an email. Cancel and retry. Choose an account and check that it appears in Firebase Authentication → Users. Try the same account from Create Account. Existing Habitrue profile edits should survive a new sign-in.
- Create two habits and complete one. On the iPhone Home Screen, add Habitrue → Habit progress. Check both widget sizes. The small widget shows today's total and streak. The medium one adds the week. WidgetKit controls refresh timing. At midnight, stale totals are replaced by an invitation to refresh.
- Tap the widget with the app open, closed and signed out. Expect Statistics, after sign-in if needed. To test the route independently with a simulator running, use the command below.
- Check empty, partial, completed and future dates in Statistics in both Night Mode settings. Today has a dashed outline. Tap a past day for its percentage.
- Log out. The widget should stop showing account totals on its next refresh. If it always shows the sync prompt, check App Groups and run the app once while signed in.

```sh
xcrun simctl openurl booted 'habitrue://stats'
```

For an optional simulator build check, open Terminal in this folder and run `sh Config/check-mac.sh` after adding the plist. The script checks the built app and extension without installing them. An interactive sign-in still requires testing in the app.

[Firebase Google sign-in guide](https://firebase.google.com/docs/auth/ios/google-signin) · [Apple App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups)

## Try a location anchor

1. Open **New Habit → Add location anchor**. Search for a place, pan and zoom the map, or tap **Use current location**. You can search and set a pin even if location access is denied.
2. Name the place, select a radius from 50 to 500 metres, tap **Use this place**, then save the habit. You can also add, edit or remove an anchor from a habit’s three-dot menu on Today.
3. Allow While Using the App and Precise Location to see nearby unfinished habits first on Today. This never checks you in automatically. If you use the simulator, set a custom location in Features → Location and create an anchor at that point. Move the simulated point more than the selected radius away and back to test the Nearby badge.
4. Close and reopen the app while signed in. Check that the place remains. Reuse it on a second habit, then edit the first habit’s radius. The second habit should keep its original radius.
5. To try optional entry alerts, enable **Settings → Arrival reminders** in Habitrue and approve notifications. Test on an iPhone with the app in the background by leaving and then entering a saved area. iOS handles region events, so delivery can be delayed. This feature uses up to 20 distinct anchored places. Removing the last link to a place removes its reminder.
6. Saved coordinates and names are local to the signed-in session on this device. Logout clears them and cancels the alerts. They are excluded from Firebase and the widget. Address searches use Apple Maps.

The Mac check script also runs simulated distance and accuracy checks against the app’s LocationAnchor model.
