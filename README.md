<p align="center">
  <img src="assets/icon/splash_logo.png" alt="NutriTrack Logo" width="120" />
</p>

<h1 align="center">NutriTrack — Smart Meal & Nutrition Tracker</h1>

<p align="center">
  <strong>An offline-first meal and nutrition tracker built with Flutter & Firebase.</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
  <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black" alt="Firebase" /></a>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-success" alt="Platforms" />
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" />
  <img src="https://img.shields.io/badge/Tests-4%20Passing-brightgreen" alt="Tests" />
</p>

---

> **Course**: Mobile App Development (FA2026)  
> **Student / Developer**: Hammad Mehdi  
> **Course Supervisor**: Ma'am Umber Nisar  

---

## 1. App Name and Description

- **Application Name**: NutriTrack
- **Tagline**: Smart Meal & Nutrition Tracker
- **Developer**: Hammad Mehdi
- **Course Supervisor**: Ma'am Umber Nisar
- **Course**: Mobile App Development (FA2026)
- **Description**: NutriTrack helps users log breakfast, lunch, dinner and snacks and see how they track against their daily calorie and macro goals. With camera integration for meal photos, smart AI food recognition powered by Google Gemini Vision, a live food database powered by the Open Food Facts REST API, offline-first storage with automatic Cloud Firestore sync, hydration tracking, clinical BMR/TDEE calculations, and charts, it covers every core feature in the course project guidelines.

---

## 2. Features List (with checkmarks)

### Core Mandatory Features (8/8 Implemented)
- [x] **Feature 1: User Authentication & Authorization**:
  - [x] Email and password validation with confirmation check
  - [x] Firebase Auth (`createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `sendPasswordResetEmail`)
  - [x] `AuthGate` uses a `StreamBuilder` on the auth state stream: login, logout and auto-login switch screens automatically
  - [x] Session persistence: users stay signed in across app restarts until they log out (auto-login for returning users)
  - [x] Remember Me: pre-fills the saved email on the login screen
  - [x] Password recovery with password reset emails
  - [x] Live password security strength meter (`PasswordSecurityWidget`)
  - [x] Friendly messages for Firebase error codes (user-not-found, wrong-password, invalid-credential, email-already-in-use, weak-password, too-many-requests, network-request-failed)
  - [x] Offline fallback (only if Firebase is not configured): local accounts with SHA-256 salted password hashes, so wrong passwords are still rejected
- [x] **Feature 2: Database Integration (Offline-First CRUD)**:
  - [x] Cloud Firestore user collections (`users/{uid}/meals`)
  - [x] Local storage with `shared_preferences` for instant offline access
  - [x] Settings, water intake and body stats are also saved to Firestore (`users/{uid}.settings`) and restored on login / new phone
  - [x] Complete CRUD: Create, Read (real-time `StreamBuilder` + Firestore `snapshots()` listener), Update, and Delete with confirmation dialog
  - [x] Cascading delete: deleting a meal also deletes its photo from Firebase Storage
  - [x] Firestore security rules in [`firestore.rules`](firestore.rules): users can only access `users/{their uid}`
  - [x] Offline-first writes: every add/edit/delete is saved locally and returns instantly; the cloud write runs in the background
  - [x] Offline queue with **automatic sync when the connection returns** (`connectivity_plus`), plus a tappable sync badge (Synced / Syncing / Offline) with a **Sync now** retry
- [x] **Feature 3: RESTful API Integration**:
  - [x] Live search integration with the **Open Food Facts REST API**
  - [x] HTTP GET requests using the `http` package with 10-second timeout handling
  - [x] Type-safe JSON serialization into `NutritionInfo` data models
  - [x] Handles 404, 5xx, timeouts and no-internet (`SocketException`) with automatic retry, a Retry button and offline sample data
- [x] **Feature 4: User Interface & Navigation**:
  - [x] 8 unique screens: Splash, Auth, Dashboard, Diary, Analytics, Food DB Search, Meal Form, Profile & Settings
  - [x] Material Design 3 styling with a consistent blue brand theme, full light and dark mode
  - [x] One compact AppBar on every screen, branded launcher icon and native splash screen
  - [x] Back-button handling: leaving a half-filled meal form asks before discarding changes
  - [x] Persistent Bottom Navigation Bar with smooth transitions and state retention
  - [x] Fully responsive across mobile, tablet, and desktop dimensions with zero layout overflow errors
- [x] **Feature 5: Media Handling**:
  - [x] Camera photo capture & Gallery image picking via `image_picker`
  - [x] In-app image preview before saving with option to delete or change
  - [x] Uploads to Firebase Storage at `users/{uid}/meals/{mealId}_{timestamp}.jpg`; download URL saved in the meal document in Firestore
  - [x] Fallback when Storage is unavailable: a compressed JPEG (480 px, ~30-60 KB; 256 px for avatars) is stored in the Firestore document as a `data:` URL, so photos still sync to the cloud (see Known Issues)
  - [x] Compression before upload (max 1200px, 85% JPEG quality) via `image_picker`
  - [x] Thumbnails with loading progress and error placeholders, plus a full-screen Hero image viewer
  - [x] Replacing or deleting a meal photo removes the old file from Firebase Storage (rules in [`storage.rules`](storage.rules))
- [x] **Feature 6: Search & Filter Functionality**:
  - [x] Real-time search by meal name and notes (350 ms debounce) with a clear button
  - [x] Category filtering: All, Breakfast, Lunch, Dinner, Snack
  - [x] Favorites filter toggle
  - [x] Sorting: Newest First, Oldest First, Calories (High to Low), Calories (Low to High), Alphabetical (A-Z)
  - [x] Active filter count badge, combined search + filters, and one-tap reset
- [x] **Feature 7: Error Handling & Input Validation**:
  - [x] Email pattern matching and password strength validators
  - [x] Positive numeric validation for calorie and macro inputs
  - [x] Graceful try-catch blocks wrapping all critical async pathways
  - [x] Clear SnackBar feedback and AlertDialogs for destructive operations
- [x] **Feature 8: Settings & User Preferences**:
  - [x] Profile management: edit display name (Firebase Auth + Firestore), change email (Firebase verification link), avatar photo uploaded to Storage with URL saved in Firestore, body stats
  - [x] Dark Mode / Light Mode theme toggle persisting across app restarts
  - [x] Meal reminder notification preference toggle (saved preference)
  - [x] Customizable daily calorie budget goal and daily water target

### Advanced Features & Rubric Highlights (5 Implemented - Minimum 2 Required)
- [x] **Advanced Feature 1: Data Visualization (`fl_chart`)**:
  - [x] Dedicated 5th Navigation Tab: Analytics Screen
  - [x] Interactive Daily Macronutrient Distribution Donut Chart (Protein, Carbs, Fat)
  - [x] Weekly Calorie Intake Bar Chart with daily goal comparison indicator
- [x] **Advanced Feature 2: Social Sharing (`share_plus`)**:
  - [x] One-tap native sharing of individual meal logs
  - [x] Full daily nutrition progress report export to messaging and social media apps
- [x] **Bonus Advanced Feature 3: AI Food Scanner**:
  - [x] Smart camera food recognition powered by Google Gemini Vision API
  - [x] Instant automated calorie, protein, carb, and fat estimation
  - [x] Manual confirmation & fallback nutrition catalog
- [x] **Bonus Advanced Feature 4: Interactive Water Intake Tracker**:
  - [x] Dynamic hydration goal with 1-tap increment / decrement logging
  - [x] Real-time hydration percentage indicator
- [x] **Bonus Advanced Feature 5: Clinical BMR & TDEE Calculator**:
  - [x] Mifflin-St Jeor scientific formula based on user age, height, weight & activity level
  - [x] Automatic daily calorie recommendation adjustment

---

## UI Design (Figma)

[NutriTrack - UI Design on Figma](https://www.figma.com/design/4jkMswTk0K65P02uKwH5jC): colour and type style guide plus the eight main screens as editable layers. It documents the finished app's interface.

---

## Project Structure

```
lib/
├── main.dart                 App entry point, Firebase init, Provider setup
├── firebase_options.dart     Generated Firebase configuration
├── models/                   Data models: meal_item, nutrition_info, user_profile
├── screens/                  splash, auth_gate, auth, main_navigation, dashboard,
│                             meal_list (diary), meal_form, analytics,
│                             recipe_search (food database), profile
├── widgets/                  Reusable UI: meal_card, nutrition_chart, search_filter_bar,
│                             sync_status_chip, app_image, brand_logo, custom_button,
│                             custom_text_field, password_security_widget,
│                             ai_food_scanner_dialog
├── services/                 auth, database (offline-first sync), storage, api, preference
└── utils/                    constants, theme, validators
test/                         Unit tests
assets/                       Logo, app icon and screenshots
scripts/                      Icon and video generators
firestore.rules, storage.rules    Firebase security rules
```

State management is **Provider**: screens read `ChangeNotifier` services, and services are the only layer that talks to Firebase or the food API.

---

## 3. Installation Instructions

### Prerequisites
1. **Flutter SDK** (v3.47.2, the version used to build the app) installed and on your PATH.
2. **Dart SDK** (v3.13 or later, bundled with Flutter).
3. **Android Studio** (with Android SDK & emulator) or **VS Code** with Flutter extension.
4. Physical Android device (with USB debugging enabled) or an Android Emulator (e.g., Pixel 10 Pro).

### Setup Steps
1. Clone the repository:
   ```bash
   git clone https://github.com/hammadmehdi72/NutriTrack.git
   cd NutriTrack
   ```
2. Install all dependencies:
   ```bash
   flutter pub get
   ```
3. Verify static analysis and run unit tests:
   ```bash
   flutter analyze
   flutter test
   ```

---

## 4. How to Run the Project

### Running in Debug Mode (Android Emulator)
```bash
flutter run
```

### Running on Chrome / Web
```bash
flutter run -d chrome
```

### Building Standalone Release APK
```bash
flutter build apk --release
```
The compiled APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

The release APK is also built automatically by GitHub Actions ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) on every push to `main`: open the run in the **Actions** tab and download the **NutriTrack_v1.0** artifact.

---

## 5. Dependencies and Packages Used

| Package | Version | Purpose in NutriTrack |
|:---|:---|:---|
| `flutter` | SDK | Core Flutter UI framework |
| `provider` | ^6.1.5 | State management across models and UI |
| `firebase_core` | ^4.15.0 | Firebase app initialization & lifecycle |
| `firebase_auth` | ^6.7.0 | User authentication and session persistence |
| `cloud_firestore` | ^6.10.0 | Cloud NoSQL database with real-time sync |
| `firebase_storage` | ^13.6.0 | Cloud storage for meal photos and avatars |
| `shared_preferences` | ^2.5.5 | Local persistent storage for offline cache & queue |
| `http` | ^1.6.0 | RESTful API client for Open Food Facts |
| `image_picker` | ^1.2.3 | Camera capture and gallery selection |
| `fl_chart` | ^1.2.0 | Advanced Feature 1: Donut & Bar charts |
| `share_plus` | ^13.3.0 | Advanced Feature 2: Native social sharing |
| `intl` | ^0.20.3 | Date, time, and number formatting |
| `uuid` | ^4.6.0 | Unique entity ID generation |
| `connectivity_plus` | ^7.3.2 | Detects when the device goes offline / back online to auto-sync |
| `crypto` | ^3.0.7 | SHA-256 password hashing for the offline fallback accounts |
| `image` | ^4.13.1 | Compresses photos for the Firestore fallback |
| `flutter_launcher_icons` (dev) | ^0.14.4 | Generates the Android/iOS launcher icons |
| `flutter_native_splash` (dev) | ^2.4.8 | Generates the native launch screen |

---

## 6. Screenshots (12 screenshots, captured on an Android emulator)

<table align="center">
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshots/00_splash_screen.png" alt="Splash Screen" /><br />
      <b>1. Splash Screen</b><br />
      <i>Branded launch screen</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/01_auth_screen.png" alt="Authentication" /><br />
      <b>2. Authentication</b><br />
      <i>Sign in / create account, password reset</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/02_dashboard.png" alt="Home / Dashboard" /><br />
      <b>3. Home / Dashboard</b><br />
      <i>Calorie budget, macros & water</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/01_dashboard.png" alt="Dashboard (cont.)" /><br />
      <b>4. Dashboard (cont.)</b><br />
      <i>Meals by category & insights</i>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshots/03_diary.png" alt="Meal Diary (CRUD)" /><br />
      <b>5. Meal Diary (CRUD)</b><br />
      <i>Search, category filters & sort</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/06_meal_form.png" alt="Detail / Form Screen" /><br />
      <b>6. Detail / Form Screen</b><br />
      <i>Photo, category & macros</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/04_food_search.png" alt="REST API Food DB" /><br />
      <b>7. REST API Food DB</b><br />
      <i>Open Food Facts live search</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/02_analytics.png" alt="Analytics (fl_chart)" /><br />
      <b>8. Analytics (fl_chart)</b><br />
      <i>Macro donut & weekly pacing</i>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshots/05_profile.png" alt="Profile & Settings" /><br />
      <b>9. Profile & Settings</b><br />
      <i>Body stats, dark mode, sync</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/07_dark_mode.png" alt="Dark Mode" /><br />
      <b>10. Dark Mode</b><br />
      <i>Full dark theme</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/08_photo_viewer.png" alt="Photo Viewer" /><br />
      <b>11. Photo Viewer</b><br />
      <i>Full-screen meal photo</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/09_meal_photo_form.png" alt="Meal with Photo" /><br />
      <b>12. Meal with Photo</b><br />
      <i>Edit form showing the photo</i>
    </td>
  </tr>
</table>

---

## 7. Firebase Setup Instructions

The app is already connected to the Firebase project **`nutritrack-261039023`** (`lib/firebase_options.dart`, `android/app/google-services.json`). To connect your own project instead:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. **Authentication → Sign-in method → Email/Password → Enable.**
   Optional: **Authentication → Settings → User actions →** untick *Email enumeration protection* so the app can show separate "wrong password" and "no user found" messages.
3. **Firestore Database → Create database** (production mode).
4. **Storage → Get started** (needed for meal and profile photo uploads; new projects may need the Blaze plan, which has a free allowance).
5. Connect the app with the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure --project=<your-project-id> --platforms=android --android-package-name=com.nutritrack.nutritrack
   ```
6. Publish the security rules in this repo ([`firestore.rules`](firestore.rules), [`storage.rules`](storage.rules)):
   ```bash
   firebase deploy --only firestore:rules,storage --project <your-project-id>
   ```
7. Run the app: `flutter run`.

If Firebase is not configured at all, the app still runs in an offline local mode (see Known Issues).

---

## 8. Known Issues and Limitations

- **Camera on Emulators**: Android emulators use a synthetic camera texture; physical device testing is recommended for actual food photo capture.
- **REST API Rate Limits**: Open Food Facts is a free, publicly accessible community API; rapid consecutive queries without debounce may experience temporary rate throttling.
- **Firebase Storage not enabled yet**: Storage needs the Blaze plan on new Firebase projects and has not been set up on `nutritrack-261039023`. Until it is, the app stores a compressed copy of each photo inside its Firestore document instead (tested and working). As soon as Storage is enabled the app uploads there first, with no code change.
- **Offline local mode**: if Firebase is not configured the app still runs, but accounts, meals and photos stay on the device and password-reset emails cannot be sent.
- **Email change** needs the user to click the verification link Firebase sends to the new address; Firebase may ask for a recent login first.
- **Notifications**: the reminder toggle saves the preference, but scheduled push notifications are not implemented yet (see Future Enhancements).
- **AI Food Scanner** needs the user to paste their own Google Gemini API key in Profile settings.
- **Sync conflicts**: last write wins; there is no merge if the same meal is edited on two offline devices.

---

## 9. Future Enhancements

- **Barcode Scanner**: Integrate `mobile_scanner` to scan UPC/EAN barcodes directly on packaged food items.
- **Health Platform Sync**: Integrate two-way synchronization with Google Health Connect and Apple HealthKit.
- **Push Notifications via FCM**: Scheduled daily meal reminders and hydration alerts.

---

## 10. Credits and References

- **Framework**: [Flutter](https://flutter.dev) by Google
- **Backend**: [Firebase](https://firebase.google.com) (Auth, Firestore, Storage)
- **External REST API**: [Open Food Facts](https://world.openfoodfacts.org)
- **Charts Library**: [fl_chart](https://pub.dev/packages/fl_chart)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Icons**: Material Design Icons
- **Academic Supervision**: Ma'am Umber Nisar, Department of Computer Science

---

<p align="center">
  <b>NutriTrack</b> • Developed with ❤️ by <b>Hammad Mehdi</b><br />
  Supervised by <b>Ma'am Umber Nisar</b> • Mobile App Development (FA2026)
</p>
