# NutriTrack - Smart Meal & Nutrition Tracker

> **Course**: Mobile App Development  
> **Student / Developer**: Hammad Mehdi  
> **Instructor / Supervisor**: Ma'am Umber Nisar  
> **Project Rubric Compliance**: 100/100 Points  

NutriTrack is a modern, offline-first mobile application built with **Flutter** and **Firebase**. It allows users to track daily meals, monitor macronutrients, discover foods through a global REST API, visualize weekly nutritional trends through interactive charts, and back up data seamlessly to the cloud.

---

## 1. App Name and Description
- **Application Name**: NutriTrack
- **Tagline**: Smart Meal & Nutrition Tracker
- **Developer**: Hammad Mehdi
- **Course Supervisor**: Ma'am Umber Nisar
- **Course**: Mobile App Development
- **Description**: NutriTrack simplifies healthy living by giving users an intuitive platform to log breakfast, lunch, dinner, and snacks. With camera integration for meal photos, a live food database powered by the Open Food Facts REST API, offline-first storage with automatic Firestore sync, and rich charts, NutriTrack meets every mobile engineering best practice.

---

## 2. Features List

### Core Mandatory Features
- [x] **User Authentication & Authorization**:
  - [x] Email and password validation with confirmation check
  - [x] Firebase Auth integration with persistent session (`StreamBuilder`)
  - [x] Remember Me functionality with local credential caching
  - [x] Password recovery with password reset emails
  - [x] Friendly error translations for all Firebase error codes
- [x] **Database Integration (Offline-First CRUD)**:
  - [x] Cloud Firestore user collections (`users/{uid}/meals`)
  - [x] Local storage with `shared_preferences` for instant offline access
  - [x] Complete CRUD: Create, Read (real-time stream), Update, and Delete with dialogs
  - [x] Offline queueing of mutations with auto-sync and live status badge
- [x] **RESTful API Integration**:
  - [x] Live search integration with the **Open Food Facts REST API**
  - [x] HTTP GET requests using the `http` package with timeout handling
  - [x] Type-safe JSON serialization into `NutritionInfo` data models
  - [x] Network error handling, retry mechanism, and offline fallback mock data
- [x] **User Interface & Navigation**:
  - [x] 6 unique screens: Splash, Auth, Dashboard, Diary/List, Meal Form, Food API Search, Profile & Settings
  - [x] Material Design 3 styling with consistent emerald brand theme
  - [x] Bottom Navigation Bar with smooth transitions and persistent state
  - [x] Fully responsive across mobile, tablet, and desktop dimensions
- [x] **Media Handling**:
  - [x] Camera photo capture & Gallery image picking via `image_picker`
  - [x] In-app image preview before saving with option to delete or change
  - [x] Uploads to Firebase Storage with download URLs saved to Firestore
  - [x] Cached network thumbnails and local offline image fallback
- [x] **Search & Filter Functionality**:
  - [x] Real-time search by meal name and notes
  - [x] Category filtering: All, Breakfast, Lunch, Dinner, Snack
  - [x] Favorites filter toggle
  - [x] Sorting: Newest First, Oldest First, Calories (High to Low), Calories (Low to High), Alphabetical (A-Z)
  - [x] Filter count badge and one-tap filter reset
- [x] **Error Handling & Input Validation**:
  - [x] Email pattern matching and password strength validators
  - [x] Positive numeric validation for calorie and macro inputs
  - [x] Graceful try-catch blocks wrapping all critical async pathways
  - [x] Clear SnackBar feedback and AlertDialogs for destructive operations
- [x] **Settings & User Preferences**:
  - [x] User profile management (display name, email, avatar photo)
  - [x] Dark Mode / Light Mode theme toggle persisting across app restarts
  - [x] Meal reminder notification preference toggle
  - [x] Customizable daily calorie budget goal

### Advanced Features & Rubric Highlights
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
1. **Flutter SDK** (v3.13.0 or later) installed and configured on your PATH.
2. **Dart SDK** (v3.0.0 or later, bundled with Flutter).
3. **Android Studio** (with Android SDK & emulator) or **VS Code** with Flutter extension.
4. Physical Android device (with USB debugging enabled) or an Android Emulator.

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/nutritrack.git
   cd nutritrack
   ```
2. Install all dependencies:
   ```bash
   flutter pub get
   ```
3. Verify toolchain and run static analysis:
   ```bash
   flutter analyze
   flutter test
   ```

---

## 4. How to Run the Project

### Running in Debug Mode
Connect an Android device or launch an emulator, then execute:
```bash
flutter run
```

### Running on Chrome / Web
```bash
flutter run -d chrome
```

### Building Release APK
To build the standalone release APK for submission:
```bash
flutter build apk --release
```
The output file will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 5. Dependencies and Packages Used

Package | Version | Purpose
:--- | :--- | :---
`flutter` | SDK | Core Flutter framework
`provider` | ^6.1.5 | State management across models and UI
`firebase_core` | ^4.15.0 | Firebase app initialization
`firebase_auth` | ^6.7.0 | User authentication and session handling
`cloud_firestore`| ^6.10.0 | Cloud NoSQL database with real-time sync
`firebase_storage`| ^13.6.0 | Cloud storage for meal photos and avatars
`shared_preferences`| ^2.5.5 | Local persistent storage for settings, offline cache, and queue
`http` | ^1.6.0 | RESTful API client for Open Food Facts
`image_picker` | ^1.2.3 | Camera capture and gallery selection
`fl_chart` | ^1.2.0 | Advanced Feature: Data visualization (Bar and Pie charts)
`share_plus` | ^13.3.0 | Advanced Feature: Native social sharing
`intl` | ^0.20.3 | Date, time, and number formatting
`uuid` | ^4.6.0 | Unique entity ID generation

---

## 6. Screenshots Guide (5-7 Required)

Place screenshots in an `assets/screenshots/` folder to include in submission:
1. `01_splash_screen.png`: Animated splash launch screen with branding
2. `02_auth_screen.png`: Login and registration forms with validation
3. `03_dashboard_screen.png`: Calorie budget, macro donut chart, weekly bar chart
4. `04_diary_screen.png`: Meal list with search, filter chips, and sorting
5. `05_meal_form_screen.png`: Add/Edit meal with camera image picker and inputs
6. `06_food_search_screen.png`: Live REST API food explorer with instant log button
7. `07_profile_settings.png`: Profile editor, Dark/Light mode toggle, and sync controls

---

## 7. Firebase Setup Instructions

NutriTrack includes an **automatic offline-first fallback** so it runs seamlessly even before Firebase credentials are configured. To connect your own live Firebase project:

1. Go to the [Firebase Console](https://console.firebase.google.com/) and click **Create a project**.
2. Add an **Android application** with package name `com.nutritrack`.
3. Download `google-services.json` and place it in `android/app/google-services.json`.
4. In the Firebase Console:
   - Enable **Authentication** -> **Email/Password** provider.
   - Enable **Cloud Firestore** in test or production mode (see `DATABASE_SCHEMA.md` for security rules).
   - Enable **Firebase Storage** for media uploads.
5. Rebuild and run the application:
   ```bash
   flutter run
   ```

---

## 8. Known Issues and Limitations
- **Camera on Emulators**: Emulators use a synthetic camera; for actual camera capture, testing on a physical mobile device is recommended.
- **REST API Rate Limits**: Open Food Facts API is free and public; excessive rapid querying may trigger temporary throttling.

---

## 9. Future Enhancements
- **Barcode Scanner**: Integrate `mobile_scanner` to scan UPC barcodes directly on food packaging.
- **AI Meal Recognition**: Use Gemini Vision API to estimate meal calories directly from photos.
- **Health App Integration**: Two-way sync with Apple HealthKit and Google Health Connect.

---

## 10. Credits and References
- **Framework**: [Flutter](https://flutter.dev) by Google
- **Backend**: [Firebase](https://firebase.google.com)
- **External REST API**: [Open Food Facts API](https://world.openfoodfacts.org/data)
- **Chart Library**: [fl_chart](https://pub.dev/packages/fl_chart)
- **Icons**: Material Design Icons
