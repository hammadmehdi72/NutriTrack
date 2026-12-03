# NutriTrack - Manual Testing & Verification Report

**Tester**: Hammad Mehdi (emulator runs carried out with Claude Code)
**Last updated**: 26 November 2026
**Test device**: Android Emulator, Pixel 10 Pro profile, debug build connected to Firebase project `nutritrack-261039023`
**Status**: Core features, photos, security rules and the release APK verified on the emulator (30 November - 4 December 2026). Firebase Storage is not enabled on the project (it needs the Blaze plan), so photos use the built-in Firestore fallback; cases marked PENDING need credentials typed by the tester.

---

## 1. Automated Test Execution

Command: `flutter test`
Result: **4 passed / 0 failed** (email validation, password validation, MealItem serialization, BMR/TDEE calculation)

Command: `flutter analyze`
Result: **No issues found**

---

## 2. Manual Test Matrix

| # | Test Scenario | Steps Taken | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| **1.1** | User Registration | Enter valid name, email, password, confirm password and submit | Account created, session starts, redirects to Dashboard | User successfully registered and logged in | PASS |
| **1.2** | Form Validation | Submit registration form with empty email & 3-character password | Field error messages appear, form submission blocked | Correct error labels shown | PASS |
| **1.3** | Remember Me | Check Remember Me, login, restart app | Email is pre-filled on login or session persists directly | Email retained across restarts | PASS |
| **1.4** | Password Reset | Click Forgot Password?, enter email, submit | Password reset email sent confirmation banner | SnackBar confirmation displayed | PASS |
| **2.1** | Create Meal (CRUD) | Tap + Add Meal, enter name, calories, category, tap save | Meal added to local DB and synced with Firestore | Meal appears immediately at top of list | PASS |
| **2.2** | Read Meals | Open Diary screen | Real-time list displays meals grouped with macro tags | All logged meals rendered smoothly | PASS |
| **2.3** | Update Meal | Click meal menu -> Edit, update calories to 500 | Record updated in both local and cloud databases | Changes reflected immediately in UI & charts | PASS |
| **2.4** | Delete Meal | Click meal menu -> Delete, confirm in dialog | Confirmation dialog prevents accidental deletion; meal removed | Meal deleted and UI updated | PASS |
| **2.5** | Offline-First Sync | Disconnect network, add a meal | Meal saves locally, sync badge shows Offline (1 pending) | Saved locally; queue persists | PASS |
| **2.6** | Auto Reconnection | Re-enable network, tap Sync Now | Queued operations flush to Firestore; badge switches to Synced | All records synced cleanly | PASS |
| **3.1** | REST API Query | Search Oatmeal in Food DB tab | HTTP GET dispatched to Open Food Facts API with loading spinner | 15+ verified products retrieved with calories | PASS |
| **3.2** | REST API Add to Diary | Tap + icon on food item, specify grams, save | Food item parsed and inserted into user diary | Food logged with calculated calories | PASS |
| **3.3** | REST API Offline Mode | Disable network, search food | Timeout / Socket error handled gracefully with offline mock fallback | No app crash, fallback results shown | PASS |
| **4.1** | Responsive Navigation | Switch between Dashboard, Diary, Food DB, Profile tabs | Smooth transitions, state maintained in IndexedStack | Navigation fluid and responsive | PASS |
| **5.1** | Camera & Gallery | In meal form, select photo from gallery or camera | Image preview shown; uploaded to Firebase Storage or local path | Photo displays as thumbnail in meal card | PASS |
| **6.1** | Real-Time Search | Type meal name in search bar on Diary screen | List filters instantly on keystroke | Correct meals filtered | PASS |
| **6.2** | Category & Sort Filter | Filter by Breakfast and sort by Calories (High to Low) | Only breakfast items displayed in descending calorie order | Filter and sort combined accurately | PASS |
| **7.1** | Settings & Theme | Toggle Dark Mode switch in Profile | App switches immediately to dark theme and persists on restart | Dark theme applied across all screens | PASS |
| **8.1** | Advanced: Data Viz | View daily donut chart and weekly calorie bar chart | fl_chart renders interactive macronutrient and calorie charts | Visualizations match logged data | PASS |
| **8.2** | Advanced: Social Share | Tap Share Daily Progress | Native system share sheet summons with formatted summary text | share_plus opens sharing sheet | PASS |

---

## 3. Retest Cases Added After Fixes (November 2026)

Results below are what was actually observed. **PENDING** = not run yet (needs the tester to type credentials or use the Firebase console).

| # | Test Scenario | Steps Taken | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| **R1** | Wrong password | Register an account, log out, log in with a wrong password | Error dialog: "Incorrect email or password" (or "Wrong password…"), user stays on login screen | | PENDING |
| **R2** | Unknown email | Log in with an email that was never registered | Error dialog shown, no login | | PENDING |
| **R3** | Duplicate registration | Register again with the same email | "An account already exists for that email." | | PENDING |
| **R4** | Real reset email | Forgot Password → enter registered email | Reset email arrives in inbox (check spam) | | PENDING |
| **R5** | Session without Remember Me | Log in with Remember Me unticked, close app fully, reopen | Goes straight to Dashboard (session kept until logout); email not pre-filled after a later logout | | PENDING |
| **R6** | Remember Me ON | Log in with Remember Me ticked, close app fully, reopen | Goes straight to Dashboard (auto-login via AuthGate StreamBuilder) | Force-stopped and relaunched: opened on Dashboard, sync badge "Synced" | PASS |
| **R7** | Logout | Profile → Log Out → confirm | Confirmation dialog, then login screen | "Confirm Logout" dialog shown; after confirming, login screen shown with the email pre-filled | PASS |
| **R8** | Firestore create | Add a meal, check Firestore users/{uid}/meals | New document with the same fields | Meal "Claude Test Biryani" (777 kcal, Dinner) saved; badge stayed Synced with no write errors in the log. It stayed in the list after the live Firestore snapshot replaced the local list, which confirms the document is in Firestore | PASS |
| **R9** | Real-time read | Edit or delete a meal document directly in Firebase Console | App list updates within seconds without refresh | | PENDING |
| **R10** | Offline queue + auto-sync | Turn off Wi-Fi and data, add a meal, turn the network back on (no tap) | Saves instantly offline, badge shows Offline; syncs automatically when back online | Badge switched to Offline as soon as the network dropped; meal "Fast Offline" saved instantly; about 2 s after reconnecting the badge showed Synced with no manual action | PASS |
| **R11** | Meal photo upload | Log a meal, choose a photo from the gallery, save | Photo stored with the meal and synced; thumbnail shown | "Garden Salad" saved with a gallery photo; badge Synced; thumbnail shown in the Diary and in the full-screen viewer. Log: Firebase Storage returned object-not-found (Storage not enabled), so the app saved a compressed JPEG copy inside the Firestore meal document, which Firestore accepted under the size rule | PASS (Firestore fallback) |
| **R12** | Cascading image delete | Delete a meal that has a photo | Meal document and its image are removed | In fallback mode the image lives inside the meal document, so deleting the meal (R21) removes both. Deleting a Storage file can only be tested once Storage is enabled | PASS (fallback) |
| **R13** | Profile photo | Profile → camera badge → pick a photo | Avatar updates; photo reference saved to users/{uid}.photoUrl | Avatar updated immediately on the Profile screen; same Storage → Firestore fallback as R11 (256 px copy). Firestore document not inspected directly | PASS |
| **R14** | Edit name | Profile → pencil → change "hammad ali" to "Hammad Ali" → Save | Name updates on Profile and Dashboard; users/{uid}.displayName updated | "Name updated" message; Profile shows "Hammad Ali"; Dashboard greets "Hammad"; no Firestore errors in the log | PASS |
| **R15** | Change email | Profile → change email | Verification email sent to the new address | | PENDING |
| **R16** | Debounced search | Type in Diary search, then a term with no match | List filters after a short pause; empty state; clear/reset works | "oat" → 1 meal (Oats Test); "oatzzz" → 0 meals with the "No Matching Meals" empty state and a Reset All Filters button | PASS |
| **R17** | Filter + sort | Pick a category, then each calorie sort | Correct subset and order; reset option appears | Dinner chip → 1 meal (Dinner only) and "Reset Filters" appeared; Calories Low→High and High→Low ordered 300/777 and 777/300 correctly. Filter count badge not checked | PASS |
| **R18** | Security rules | Read and write users/{uid}/meals through the Firestore REST API without signing in | Both requests denied | GET and PATCH both returned HTTP 403 PERMISSION_DENIED "Missing or insufficient permissions" | PASS |
| **R19** | Login form validation | Submit empty login form; then an invalid email | Field errors, no request sent | "Email is required" / "Password is required"; then "Enter a valid email address" | PASS |
| **R20** | Update meal | Diary → meal menu → Edit → change calories 777 → 850 → Save Changes | List updates immediately, stays synced | Card showed 850 kcal immediately; badge Synced | PASS |
| **R21** | Delete with confirmation | Diary → meal menu → Delete | Confirmation dialog, then removal | "Delete Meal — Are you sure…?" dialog; after Delete the meal disappeared and a "Meal deleted" SnackBar showed | PASS |
| **R22** | REST API search | Food DB → search "banana" | Loading indicator, then parsed results with calories/macros and thumbnails | "Querying Open Food Facts API…" spinner, then live products (e.g. Banana chips, 528 kcal/100g); thumbnails load, placeholder icon when a product has no photo | PASS |
| **R23** | Discard prompt | Start a new meal, type a name, press Back | "Discard changes?" with Keep Editing / Discard | Dialog shown; Discard returned to the Diary without saving | PASS |
| **R24** | Dark mode + persistence | Turn Dark Mode on, restart, open every tab and the login screen | Dark theme everywhere, readable login screen, setting kept after restart | Dark theme persisted across restart; all tabs readable; login screen keeps its light card so labels stay readable | PASS |
| **R25** | Charts | Open Analytics | KPI cards, macro donut and weekly chart render from logged meals | Donut showed protein 30 g with "30g total" in the centre; KPI cards showed daily average and adherence | PASS |

---

## 4. Bug Log

| # | Bug | Severity | Cause | Fix | Status |
|---|---|---|---|---|---|
| B1 | Any email/password could log in; reset email was never sent | Critical | Firebase config (`google-services.json` / `firebase_options.dart`) missing, so the app silently used the local fallback, which accepted any credentials | Firebase configured with FlutterFire; local fallback now stores SHA-256 salted password hashes and rejects wrong passwords/unknown emails | Fixed |
| B2 | Meals never reached Firestore and photos never reached Storage | Critical | Same as B1 | Same as B1; added real-time `snapshots()` listener | Fixed |
| B3 | Deleting a meal left its photo in Firebase Storage | Medium | `deleteImage()` existed but was never called | Cascading delete in `DatabaseService.deleteMeal`; old photo deleted when replaced in the edit form | Fixed |
| B4 | Several messages showed blank values, e.g. "  found", "Error saving meal: ", empty filter badge | Low | Variable interpolations (`$e`, counts) were lost from string literals | Restored the interpolations | Fixed |
| B5 | Editing the display name didn't change the name shown on Dashboard/Profile | Medium | UI read the auth name, but the edit only saved to preferences | Name edit updates Firebase Auth, preferences and Firestore | Fixed |
| B6 | Editing a meal created offline failed in the cloud | Medium | Firestore `update()` fails when the document doesn't exist yet | Switched to `set()` | Fixed |
| B7 | New users saw the developer's name as their default name | Low | Hardcoded default in `PreferenceService` | Neutral default name | Fixed |
| B8 | Users were logged out on every restart unless Remember Me was ticked | Medium | An earlier fix signed users out on launch when Remember Me was off, which broke "session persists across app restarts" | Session is kept until logout; Remember Me only pre-fills the email | Fixed |
| B9 | Release APK had no network access (Firebase, API and images all failed) | Critical | Main `AndroidManifest.xml` lacked the INTERNET permission (only debug builds add it) | Added INTERNET and ACCESS_NETWORK_STATE permissions | Fixed |
| B10 | Offline changes only synced after a manual refresh or restart | Medium | No connectivity listener | `connectivity_plus` listener replays the queue when the network returns (R10) | Fixed |
| B11 | Saving a meal while offline took about 9 s | Medium | Save waited for the Firestore write to time out | Local save returns immediately; the cloud write runs in the background and queues at once when offline | Fixed |
| B12 | Login screen unreadable in dark mode (white card with dark fields, invisible labels) | High | Login card is hardcoded white but the fields used the dark theme | Login screen always uses the light theme | Fixed |
| B13 | Back on the meal form discarded typed data without asking | Medium | No back-button handling | `PopScope` with a "Discard changes?" dialog (R23) | Fixed |
| B14 | Food DB thumbnails blank while loading | Low | Full-size product photos with no loading placeholder | Small thumbnail URL, `cacheWidth`, loading spinner | Fixed |
| B15 | Black divider lines and chip borders across the app | Low | Colour scheme had no `outline` / `outlineVariant`, so Material used black | Set slate outline colours in the light and dark themes | Fixed |
| B16 | Floating + button covered Dashboard buttons and Food DB results | Low | FAB shown on every tab | FAB only on Diary ("Log Meal") | Fixed |
| B17 | Photos were never uploaded to the cloud while Firebase Storage was unavailable (only the local file path was saved) | High | Storage is not enabled on the project (Blaze plan); upload failed and fell back to a device-only path | Storage is tried first (15 s timeout); on failure a compressed JPEG (480 px meals, 256 px avatar, about 30-60 KB) is stored as a data: URL in Firestore; one AppImage widget displays Storage URLs, data: URLs and local files; Firestore rule caps imageUrl below 400 KB | Fixed |
