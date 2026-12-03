# NutriTrack — Requirements Checklist

Every requirement from *Mobile App Development — Project Guidelines & Requirements*, with **how to check it yourself**, **where it is in the code**, and the **test** that recorded it ([`TEST_REPORT.md`](TEST_REPORT.md)).

Status key: ✅ observed working on the emulator, or confirmed in the code where no test ID is given · ⚠️ done with a note · ⏳ needs you (a manual step or a test only you can run)

---

## How to verify, in three passes

**1. Automated checks (2 minutes).** From the project folder:

```bash
flutter pub get
flutter analyze   # expected: "No issues found!"
flutter test      # expected: "All tests passed!" (4 tests)
```

GitHub runs the same two commands, then builds the release APK, on every push to `main`: **Actions** tab → newest **NutriTrack CI** run → both jobs green → download **NutriTrack_v1.0** under *Artifacts*.

**2. In-app checks (about 20 minutes).** Install the APK (or `flutter run`), sign in, and walk down the *How to verify* column of each table below. Keep the Firebase console open on **Firestore → Data → users → (your uid) → meals** to watch cloud writes appear.

**3. Document checks (5 minutes).** Use the *Deliverables* table at the end: each item has a file name to look for.

---

## Feature 1 — Authentication & Authorization (10 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Email + password fields with validation | Create Account tab → submit empty / bad email | `lib/utils/validators.dart` (`validateEmail`, `validatePassword`) | R19 ✅ |
| Confirm password field | Create Account → type different passwords → "Passwords do not match" | `validators.dart` `validateConfirmPassword` | code only ⚠️ not tested |
| Firebase Auth integration | Register → account appears in Firebase console → Authentication → Users | `lib/services/auth_service.dart` `createUserWithEmailAndPassword` (l.115) | 1.1 ✅ |
| Loading indicator during signup | Button shows a spinner while waiting | `lib/screens/auth_screen.dart` | 1.1 ✅ |
| Success / error messages | Toast on success; dialog on failure | `auth_screen.dart` `_showToast`, `_showErrorDialog` | ✅ |
| Remember me | Tick it, log in, log out → email is pre-filled | `auth_service.dart` `_persistSession` | R7 ✅ |
| `signInWithEmailAndPassword` | Log in with a real account | `auth_service.dart` l.151 | R6 ✅ |
| Clear errors for invalid credentials | Wrong password / unknown email → readable message | `auth_service.dart` `_parseFirebaseError` (l.343+) | R1, R2 ✅ |
| Forgot password screen + reset email + confirmation | Forgot Password? → enter email → confirmation → email arrives | `auth_service.dart` `sendPasswordResetEmail` (l.175) | R4 ✅ |
| Auto-login / session persists across restarts | Log in, close app from recents, reopen → Dashboard | `auth_service.dart` `initialize` | R5, R6 ✅ |
| StreamBuilder for auth state | Log in/out switches screens without manual navigation | `lib/screens/auth_gate.dart` | R6, R7 ✅ |
| Logout | Profile → Log Out → Confirm | `auth_service.dart` `signOut` (l.251) | R7 ✅ |

## Feature 2 — Database Integration (15 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Local storage (shared_preferences) + data model | Turn off internet → meals still listed | `lib/services/database_service.dart` `_saveLocalMeals`; model `lib/models/meal_item.dart` | R10 ✅ |
| Cloud Firestore, user-specific collections | Console → `users/{uid}/meals` holds your meals | `database_service.dart` `_mealsRef()` | R8 ✅ |
| Real-time sync | Edit a meal in the console → app updates in seconds | `database_service.dart` `_listenToRemote` (snapshots) | R9 ✅ |
| Proper security rules | Rules tab shows per-user rules; outsider read/write → 403 | [`firestore.rules`](firestore.rules) | R18 ✅ |
| CREATE: local + cloud, validation, unique id, confirmation | Log Meal → empty name/calories rejected → save → "Meal added to diary!" | `database_service.dart` `addMeal` (l.233); `meal_form_screen.dart` validators; `uuid` ids | 2.1, R8 ✅ |
| READ: list, StreamBuilder, empty state | Diary tab; delete everything → empty-state message | `lib/screens/meal_list_screen.dart` (`StreamBuilder<List<MealItem>>`, `_buildEmptyState`) | 2.2, R16 ✅ |
| UPDATE: local + cloud, validation, immediate UI | ⋮ → Edit → change calories → card updates | `database_service.dart` `updateMeal` | R20 ✅ |
| DELETE: confirmation dialog, cascading delete, UI update | ⋮ → Delete → "Are you sure?" → removed | `meal_list_screen.dart` `_confirmDelete`; `deleteMeal` also deletes the photo | R21 ✅ · photo cascade R12 ⏳ |
| Offline-first, queue offline, auto-sync, sync indicator | Airplane mode → add meal (badge **Offline**) → internet on → badge **Synced** with no tap | `database_service.dart` `_enqueue`, `_startConnectivityWatch` (l.94), `syncData`; `lib/widgets/sync_status_chip.dart` | R10 ✅ |

## Feature 3 — RESTful API (10 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Relevant external API | Food DB tab → search "banana" | Open Food Facts, `lib/services/api_service.dart` | R22 ✅ |
| GET with `http`, headers, timeout | — | `api_service.dart` l.35-40 (`http.get`, headers, `.timeout`) | ✅ |
| JSON parsing, models, nested JSON, type-safe | Results show calories + macros | `lib/models/nutrition_info.dart` `fromJson` (nested `nutriments`) | R22 ✅ |
| HTTP errors (404, 500), timeout, friendly messages, retry | Airplane mode → search → message + sample results, no crash | `api_service.dart` l.55-70 (`SocketException` retry, `TimeoutException`) | 3.3 ⚠️ server error (503) only |
| Loading state | Spinner "Querying Open Food Facts API…" | `lib/screens/recipe_search_screen.dart` | R22 ✅ |

## Feature 4 — UI & Navigation (15 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| 5+ screens (Splash, Auth, Dashboard, List, Detail/Form, Profile) | 8 screens: Splash, Auth, Dashboard, Diary, Meal form, Analytics, Food DB, Profile | `lib/screens/` | ✅ |
| Bottom navigation, transitions, back handling | Switch tabs; Back on a half-filled form asks "Discard changes?" | `main_navigation_screen.dart` (`NavigationBar`); `meal_form_screen.dart` `PopScope` | 4.1, R23 ✅ |
| Material Design, consistent colours, typography | Light and dark themes | `lib/utils/theme.dart` | R24 ✅ |
| AppBar on every screen | All app screens have an AppBar | each screen's `Scaffold` | ⚠️ Splash and Login use a branded full-screen header instead |
| Responsive, no overflow | Different phone sizes | `ConstrainedBox(maxWidth: …)` layouts | ⚠️ landscape not tested |
| Cards, forms, buttons, dialogs, SnackBars, loaders | Seen throughout | `lib/widgets/` | ✅ |

## Feature 5 — Media Handling (10 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| image_picker: camera + gallery, preview before saving | Log Meal → Add Meal Photo → Camera / Gallery → preview shown in form | `lib/services/storage_service.dart` `pickImage` (l.30); `meal_form_screen.dart` `_buildImagePreview` | R11 gallery ✅ · camera ⏳ |
| Permissions | Android asks on first camera/gallery use | handled by `image_picker` | ⏳ camera not tested |
| Upload to Firebase Storage, naming, download URL, URL in Firestore | Console → Storage → `users/{uid}/meals/{mealId}_{timestamp}.jpg` | `storage_service.dart` `uploadMealImage` (`putFile`, l.73) | ⚠️ see note |
| Thumbnails, full-screen viewer, placeholder | Diary card thumbnail → tap → full-screen | `lib/widgets/meal_card.dart` `_showFullScreenImage`; `lib/widgets/app_image.dart` | R11 ✅ |
| Delete images, compression, large images | Delete meal → photo gone; photos resized before upload | `storage_service.dart` `deleteImage`, `_compressJpeg` | R12 ⏳ photo delete not tested |
| Profile picture | Profile → camera badge → pick photo | `profile_screen.dart` `_changeAvatar` (l.18) | R13 ✅ |

> **Note — Storage.** Firebase Storage needs the Blaze plan on new projects and is not enabled on `nutritrack-261039023`. The app tries Storage first; when it is unavailable it stores a compressed copy (≈30–60 KB) inside the Firestore document, so photos still sync to the cloud. Enabling Storage in the console switches uploads to Storage with no code change.

## Feature 6 — Search & Filter (8 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Search bar, real-time, clear button, empty state | Diary → type "oat" → filters; ✕ clears; nonsense → "No Matching Meals" | `meal_list_screen.dart` `_onSearchChanged` (debounced), `_filterAndSortMeals` | R16 ✅ |
| 2+ filters | Category chips + Favourites | `_filterAndSortMeals` | R17 ✅ |
| 1+ sort | Sort button: Newest, Oldest, Calories ↑ ↓, Name A–Z | `_filterAndSortMeals` | R17 ✅ |
| Combine, reset, active filters, count | Filter + search together; "Reset Filters"; badge count | `_activeFilterCount`, `_resetFilters` | 6.2 ⚠️ partial |

## Feature 7 — Error Handling & Validation (8 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Required, email, password strength, min length, numbers | Submit forms with bad input | `lib/utils/validators.dart`; strength meter `widgets/password_security_widget.dart` | R19 ✅ |
| No-internet detection, timeouts, 500/404, retry | Airplane mode → badge Offline; API errors handled | `sync_status_chip.dart`; `api_service.dart` | R10 ✅ · 3.3 ⚠️ partial |
| Firebase errors (user-not-found, wrong-password, email-already-in-use, weak-password, permission-denied) | Try each case | `auth_service.dart` `_parseFirebaseError`; `database_service.dart` `firestoreErrorMessage` | R1–R3 ✅ |
| SnackBars, dialogs, try-catch, no crashes | Seen throughout testing | all services | ✅ |

## Feature 8 — Settings & Profile (8 pts)

| Requirement | How to verify | Code | Test |
|---|---|---|---|
| Display / edit name and email, profile picture, saved to Firestore | Profile → pencil icons; camera badge | `profile_screen.dart` `_showEditNameDialog`, `_changeAvatar`; `database_service.dart` `saveUserProfile` | R13, R14 ✅, R15 ✅ |
| 3+ settings: dark mode, notifications preference, calorie goal | Profile toggles | `lib/services/preference_service.dart` (`setDarkMode`, `setDailyCalorieGoal`, …) | R24 ✅ |
| shared_preferences, load on start, apply immediately | Toggle dark mode → instant; restart → kept | `preference_service.dart` | R24 ✅ |
| About, version, logout | Profile → About NutriTrack; Log Out | `profile_screen.dart` `_showAboutDialog` | ✅ |

## Advanced features — need 2 (10 pts)

| Feature | How to verify | Code | Test |
|---|---|---|---|
| **Data Visualization** (fl_chart) | Analytics tab: macro donut, weekly calorie bars, KPI cards | `lib/widgets/nutrition_chart.dart`; `analytics_screen.dart` | R25 ✅ donut · weekly chart not checked |
| **Social Sharing** (share_plus) | Meal ⋮ → Share; Profile → Share Daily Progress | `meal_card.dart` l.32; `profile_screen.dart` | 8.2 ⏳ not tested |
| Extra: Offline Mode | See Feature 2 offline row | `database_service.dart` | R10 ✅ |

## Code quality, docs, testing

| Requirement | How to verify | Evidence |
|---|---|---|
| Folder structure `models/ screens/ widgets/ services/ utils/ main.dart` | Open `lib/` | ✅ |
| Constants file, naming, comments | `lib/utils/constants.dart` | ✅ |
| State management (one approach) | Provider + ChangeNotifier services | `lib/main.dart` `MultiProvider` ✅ |
| README with the 10 required sections | Open README — sections 1–10 | [`README.md`](README.md) ✅ |
| Manual testing + bug documentation | Results and bug log B1–B17 | [`TEST_REPORT.md`](TEST_REPORT.md) ✅ (some rows still ⏳) |

---

## Deliverables (section 6)

| # | Item | Required name / place | Status |
|---|---|---|---|
| 1 | Source code on GitHub | Repo named `261039023_NutriTrack`, **public** or instructor added | ⏳ rename + make public |
| 2 | APK | `NutriTrack_v1.0.apk` in the repo root (release build, also built by GitHub Actions) | ✅ |
| 3 | README.md | repo root | ✅ |
| 4 | Screenshots (7+) | `assets/screenshots/` (12 files) | ✅ |
| 5 | Demo video 2–5 min, MP4 | `261039023_AppDemo.mp4` (3:08) | ✅ |
| 6 | Database schema | [`DATABASE_SCHEMA.md`](DATABASE_SCHEMA.md) | ✅ |
| 7 | Test report | [`TEST_REPORT.md`](TEST_REPORT.md) | ✅ (finish the ⏳ rows) |
| 8 | Presentation 10–15 slides, PDF | `261039023_Presentation.pdf` (14 slides) | ✅ |

## What is left for you (⏳)

1. Run the rows still marked NOT TESTED or PARTIAL in `TEST_REPORT.md`: **1.2, 3.2, 3.3, 5.1 (camera), 6.2, 8.1, 8.2, R12**.
2. GitHub: **Settings → Repository name** → `261039023_NutriTrack`; **Settings → Change visibility → Public** (or add your instructor as a collaborator).
3. Upload `NutriTrack_v1.0.apk`, `261039023_AppDemo.mp4`, `261039023_Presentation.pdf` and the repo link to the Google Drive folder.
4. Optional: enable Firebase Storage (Blaze plan) so photos go to Storage instead of the Firestore fallback.
