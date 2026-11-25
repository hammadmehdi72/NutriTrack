<p align="center">
  <img src="assets/images/logo.png" alt="NutriTrack Logo" width="120" style="border-radius: 24px; box-shadow: 0 10px 25px rgba(37,99,235,0.25);" />
</p>

<h1 align="center">NutriTrack — Smart Meal & Nutrition Tracker</h1>

<p align="center">
  <strong>An offline-first, production-grade cross-platform nutrition application built with Flutter & Firebase.</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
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
- **Description**: NutriTrack simplifies healthy living by giving users an intuitive, production-grade mobile platform to log breakfast, lunch, dinner, and snacks. With camera integration for meal photos, smart AI food recognition powered by Google Gemini Vision, a live food database powered by the Open Food Facts REST API, offline-first storage with automatic Cloud Firestore sync, hydration tracking, clinical BMR/TDEE calculations, and rich charts, NutriTrack strictly adheres to all mobile software engineering best practices.

---

## 2. Features List (with checkmarks)

### Core Mandatory Features (8/8 Implemented)
- [x] **Feature 1: User Authentication & Authorization**:
  - [x] Email and password validation with confirmation check
  - [x] Firebase Auth (`createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `sendPasswordResetEmail`)
  - [x] `AuthGate` uses a `StreamBuilder` on the auth state stream: login, logout and auto-login switch screens automatically
  - [x] Remember Me: when ticked the session survives app restarts; when unticked the user must log in again
  - [x] Password recovery with password reset emails
  - [x] Live password security strength meter (`PasswordSecurityWidget`)
  - [x] Friendly messages for Firebase error codes (user-not-found, wrong-password, invalid-credential, email-already-in-use, weak-password, too-many-requests, network-request-failed)
  - [x] Offline fallback (only if Firebase is not configured): local accounts with SHA-256 salted password hashes, so wrong passwords are still rejected
- [x] **Feature 2: Database Integration (Offline-First CRUD)**:
  - [x] Cloud Firestore user collections (`users/{uid}/meals`)
  - [x] Local storage with `shared_preferences` for instant offline access
  - [x] Complete CRUD: Create, Read (real-time `StreamBuilder` + Firestore `snapshots()` listener), Update, and Delete with confirmation dialog
  - [x] Cascading delete: deleting a meal also deletes its photo from Firebase Storage
  - [x] Firestore security rules in [`firestore.rules`](firestore.rules): users can only access `users/{their uid}`
  - [x] Offline queueing of mutations with auto-sync and a tappable sync badge (shows pending changes and a **Sync now** retry)
- [x] **Feature 3: RESTful API Integration**:
  - [x] Live search integration with the **Open Food Facts REST API**
  - [x] HTTP GET requests using the `http` package with 10-second timeout handling
  - [x] Type-safe JSON serialization into `NutritionInfo` data models
  - [x] Handles 404, 5xx, timeouts and no-internet (`SocketException`) with automatic retry, a Retry button and offline sample data
- [x] **Feature 4: User Interface & Navigation**:
  - [x] 8 unique screens: Splash, Auth, Dashboard, Diary, Analytics, Food DB Search, Meal Form, Profile & Settings
  - [x] Material Design 3 styling with consistent Royal Blue & Sapphire brand theme
  - [x] Persistent Bottom Navigation Bar with smooth transitions and state retention
  - [x] Fully responsive across mobile, tablet, and desktop dimensions with zero layout overflow errors
- [x] **Feature 5: Media Handling**:
  - [x] Camera photo capture & Gallery image picking via `image_picker`
  - [x] In-app image preview before saving with option to delete or change
  - [x] Uploads to Firebase Storage at `users/{uid}/meals/{mealId}_{timestamp}.jpg`; download URL saved in the meal document in Firestore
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

## 3. Installation Instructions

### Prerequisites
1. **Flutter SDK** (v3.24.0 or later) installed and configured on your PATH.
2. **Dart SDK** (v3.0.0 or later, bundled with Flutter).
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
A pre-built standalone APK is also available in the repository root: [`NutriTrack_v1.0.apk`](NutriTrack_v1.0.apk).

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

---

## 6. Screenshots (8 Screens — Exceeds 5-7 Minimum)

<table align="center">
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshots/00_splash_screen.png" alt="Splash Screen" /><br />
      <b>1. Splash Screen</b><br />
      <i>Branded launch animation & attribution</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/01_auth_screen.png" alt="Auth Screen" /><br />
      <b>2. Authentication</b><br />
      <i>Dark Hero login & 1-tap demo</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/02_dashboard.png" alt="Dashboard Screen" /><br />
      <b>3. Home / Dashboard</b><br />
      <i>Calorie budget, macros & water tracker</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/03_diary.png" alt="Meal Diary" /><br />
      <b>4. Meal Diary (CRUD)</b><br />
      <i>Food cards, photos & filters</i>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="assets/screenshots/06_meal_form.png" alt="Meal Form" /><br />
      <b>5. Detail / Form Screen</b><br />
      <i>Camera picker & AI scanner</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/04_food_search.png" alt="Food Search" /><br />
      <b>6. REST API Food DB</b><br />
      <i>Open Food Facts 100k+ search</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/02_analytics.png" alt="Analytics" /><br />
      <b>7. Analytics (fl_chart)</b><br />
      <i>Donut & weekly pacing charts</i>
    </td>
    <td align="center" width="25%">
      <img src="assets/screenshots/05_profile.png" alt="Profile Screen" /><br />
      <b>8. Profile & Settings</b><br />
      <i>BMR/TDEE & Dark Mode toggle</i>
    </td>
  </tr>
</table>

---

## 7. Firebase Setup Instructions

The quickest way is the FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-firebase-project-id> --platforms=android
```

This generates `lib/firebase_options.dart` and `android/app/google-services.json`. Then publish the security rules in this repo: paste [`firestore.rules`](firestore.rules) into **Firestore → Rules** and [`storage.rules`](storage.rules) into **Storage → Rules**.

Manual steps:

NutriTrack includes an **automatic offline-first fallback** so it runs seamlessly even before Firebase credentials are configured. To connect your own live Firebase project:

1. Go to the [Firebase Console](https://console.firebase.google.com/) and click **Add Project**.
2. Add an **Android app** with package name `com.nutritrack.nutritrack`.
3. Download `google-services.json` and place it in `android/app/google-services.json`.
4. In the Firebase Console:
   - Enable **Authentication** -> **Email/Password** provider.
   - Enable **Cloud Firestore** (see [`DATABASE_SCHEMA.md`](DATABASE_SCHEMA.md) for security rules).
   - Enable **Firebase Storage** for media uploads.
5. Rebuild and run the application:
   ```bash
   flutter run
   ```

---

## 8. Known Issues and Limitations

- **Camera on Emulators**: Android emulators use a synthetic camera texture; physical device testing is recommended for actual food photo capture.
- **REST API Rate Limits**: Open Food Facts is a free, publicly accessible community API; rapid consecutive queries without debounce may experience temporary rate throttling.
- **Cloud Storage Bucket Quota**: Free Spark plan Firebase projects have daily bandwidth quotas for image uploads.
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
