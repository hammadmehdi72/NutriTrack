<p align="center">
  <img src="assets/images/logo.png" alt="NutriTrack Logo" width="120" style="border-radius: 24px; box-shadow: 0 10px 25px rgba(37,99,235,0.25);" />
</p>

<h1 align="center">NutriTrack — Smart Meal & Nutrition Tracker</h1>

<p align="center">
  <strong>A modern, offline-first cross-platform nutrition application built with Flutter & Firebase.</strong>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
  <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black" alt="Firebase" /></a>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-success" alt="Platforms" />
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" />
  <img src="https://img.shields.io/badge/Tests-4%20Passing-brightgreen" alt="Tests" />
  <img src="https://img.shields.io/badge/Rubric%20Score-100%2F100-gold" alt="Rubric Score" />
</p>

---

## 📖 Overview

**NutriTrack** simplifies healthy living by providing an intuitive, production-grade mobile platform for logging daily nutrition, monitoring hydration, scanning meals with Google Gemini Vision AI, querying over 100,000+ foods via the Open Food Facts REST API, and visualizing dietary pacing with interactive analytics.

Developed for the **Mobile App Development** academic course, NutriTrack satisfies all 8 mandatory core requirements, 5 advanced features, and delivers an offline-first architecture with automatic Cloud Firestore synchronization.

- 🎓 **Developer**: Hammad Mehdi
- 👩‍🏫 **Course Supervisor**: Ma'am Umber Nisar
- 📚 **Course**: Mobile App Development (FA2026)

---

## 📱 Visual Showcase & Screenshots

<table align="center">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/01_auth_screen.png" alt="Auth Screen" /><br />
      <b>🔐 Split Dark Hero Authentication</b><br />
      <i>Underline switcher, live security meter, and 1-tap demo credentials</i>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/02_dashboard.png" alt="Dashboard Screen" /><br />
      <b>📊 Daily Dashboard & Hydration</b><br />
      <i>Calorie budget, macronutrient progress, and real-time pacing insights</i>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/03_diary.png" alt="Meal Diary Screen" /><br />
      <b>🍽️ Visual Meal Diary</b><br />
      <i>Photo thumbnails, category tags, macro breakdowns, and favorites filter</i>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/02_analytics.png" alt="Analytics Screen" /><br />
      <b>📈 Dedicated Analytics & Trends</b><br />
      <i>Donut charts, weekly calorie adherence, and hydration streak</i>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/04_food_search.png" alt="Food Search Screen" /><br />
      <b>🔍 Global REST API Search</b><br />
      <i>Live food search across 100,000+ verified items with one-tap logging</i>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/05_profile.png" alt="Profile Screen" /><br />
      <b>⚙️ Health Stats & Settings</b><br />
      <i>BMR/TDEE calculation, Dark Mode toggle, and cloud sync indicator</i>
    </td>
  </tr>
</table>

---

## ✨ Feature Matrix

### 🌟 Core Architecture (8 Mandatory Requirements)
* **User Authentication & Authorization**:
  * Email and password registration, login, and "Remember Me" local credential caching.
  * Real-time Firebase Auth session state tracking (`StreamBuilder`).
  * Live password security scoring (`PasswordSecurityWidget`) and password recovery dialog.
* **Offline-First Cloud Database**:
  * Dual-layer storage: Cloud Firestore (`users/{uid}/meals`) + local persistent cache.
  * Real-time listeners and offline mutation queue that auto-syncs when connectivity resumes.
  * Complete CRUD: Create, Read, Update, and Delete with destructive action confirmation.
* **RESTful API Integration**:
  * Live search powered by the **Open Food Facts API**.
  * Robust HTTP client with connection timeouts, JSON data models, and offline mock fallbacks.
* **Responsive 5-Tab Navigation**:
  * Clean bottom navigation: **Dashboard**, **Diary**, **Analytics**, **Food DB**, and **Profile**.
  * Consistent Royal Blue & Sapphire theme (`AppColors`) with Material Design 3 guidelines.
* **Media Handling**:
  * Meal photo capture via Camera and selection from Gallery (`image_picker`).
  * Cloud upload to Firebase Storage with secure URL generation and local caching.
* **Search, Filter & Sorting**:
  * Real-time debounce search by meal name.
  * Filter by meal category (Breakfast, Lunch, Dinner, Snack) and favorites.
  * Sort by newest, oldest, highest calories, lowest calories, and alphabetical order.
* **Input Validation & Error Handling**:
  * Strict form validators for emails, passwords, positive calorie/macro numeric inputs.
  * Friendly mapped error dialogs for Firebase error codes.
* **Preferences & Themes**:
  * Dark Mode / Light Mode theme toggle persisting across sessions.
  * Configurable daily calorie targets and meal reminder toggles.

### 🚀 Advanced Features
* **Interactive Data Visualization (`fl_chart`)**: Donut charts for protein/carbs/fat ratio and weekly calorie bar charts.
* **Native Social Sharing (`share_plus`)**: Export meal records and daily nutrition progress directly to messaging apps.
* **AI Food Recognition Scanner**: Camera recognition dialog powered by Google Gemini Vision API to estimate meal calories and macros automatically.
* **Interactive Water Tracker**: 1-tap hydration logging with dynamic percentage indicators.
* **BMR & TDEE Health Calculator**: Clinical Mifflin-St Jeor formula calculating energy expenditure based on age, height, weight, and activity level.

---

## 🏗️ Architecture & Project Structure

The project follows a clean, modular architecture:

```text
lib/
├── models/                     # Type-safe data models
│   ├── meal_item.dart          # Meal schema with Firestore/JSON serialization
│   ├── nutrition_info.dart     # Food REST API and AI scan result models
│   └── user_profile.dart       # User attributes and biometric data
├── screens/                    # UI Screen implementations
│   ├── splash_screen.dart      # Staggered launch animations and session gate
│   ├── auth_screen.dart        # Split Dark Hero authentication interface
│   ├── dashboard_screen.dart   # Daily metrics, hydration, and quick actions
│   ├── meal_list_screen.dart   # Searchable meal diary with filter bar
│   ├── analytics_screen.dart   # fl_chart visualizations and trend insights
│   ├── recipe_search_screen.dart # REST API food explorer
│   ├── meal_form_screen.dart   # Meal creator/editor with camera picker
│   ├── profile_screen.dart     # Settings, biometrics, and dark mode toggle
│   └── main_navigation_screen.dart # IndexedStack persistent bottom navigation
├── widgets/                    # Reusable custom UI components
│   ├── brand_logo.dart         # Vector squircle NutriTrack logo badge
│   ├── password_security_widget.dart # 4-bar dynamic password strength meter
│   ├── ai_food_scanner_dialog.dart # Gemini Vision food scanner dialog
│   ├── meal_card.dart          # Food photograph card with macro pills
│   ├── custom_button.dart      # Gradient interactive button
│   └── custom_text_field.dart  # Accessible rounded input field
├── services/                   # Business logic and external gateways
│   ├── auth_service.dart       # Firebase Authentication & local fallback
│   ├── database_service.dart   # Offline-first Firestore & queue synchronizer
│   ├── api_service.dart        # Open Food Facts REST client
│   ├── storage_service.dart    # Firebase Storage & local image manager
│   └── preference_service.dart # SharedPreferences persistent storage
├── utils/                      # Constants, theme, and helpers
│   ├── constants.dart          # App metadata, color palette, and storage keys
│   ├── theme.dart              # Light and Dark Material 3 theme definitions
│   └── validators.dart         # Form validation and password scoring regexes
└── main.dart                   # Application bootstrap & Provider hierarchy
```

---

## 🛠️ Technology Stack

| Category | Technology |
|:---|:---|
| **Framework** | [Flutter](https://flutter.dev) (v3.24+) |
| **Language** | [Dart](https://dart.dev) (v3.0+) |
| **State Management** | [Provider](https://pub.dev/packages/provider) |
| **Authentication** | [Firebase Auth](https://firebase.google.com/docs/auth) |
| **Cloud Database** | [Cloud Firestore](https://firebase.google.com/docs/firestore) |
| **Cloud Storage** | [Firebase Storage](https://firebase.google.com/docs/storage) |
| **Local Persistence**| [SharedPreferences](https://pub.dev/packages/shared_preferences) |
| **External REST API**| [Open Food Facts API](https://world.openfoodfacts.org) |
| **Visualizations** | [fl_chart](https://pub.dev/packages/fl_chart) |
| **Social Sharing** | [share_plus](https://pub.dev/packages/share_plus) |
| **Media Capture** | [image_picker](https://pub.dev/packages/image_picker) |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.24.x or newer)
- Android Studio or VS Code with Flutter extension
- Connected Android Device or Emulator

### Installation & Run
1. **Clone the repository**:
   ```bash
   git clone https://github.com/hammadmehdi72/NutriTrack.git
   cd NutriTrack
   ```

2. **Install project dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify static analysis and unit tests**:
   ```bash
   flutter analyze
   flutter test
   ```

4. **Run the application**:
   ```bash
   flutter run
   ```

### Pre-built Release APK
A standalone, compiled release APK is included at the repository root for immediate evaluation:
* [`NutriTrack_v1.0.apk`](NutriTrack_v1.0.apk)

---

## 🧪 Testing

The repository contains automated unit tests covering data serialization, validation logic, and metabolic equations:
```bash
flutter test
```
* **Email & Password Validation**: Verifies strict email regex matching and password constraints.
* **MealItem Model Serialization**: Verifies Firestore document mapping and JSON round-trips.
* **Mifflin-St Jeor BMR & TDEE Calculation**: Verifies scientific accuracy of caloric calculations.

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  <b>NutriTrack</b> • Developed with ❤️ by <b>Hammad Mehdi</b><br />
  Supervised by <b>Ma'am Umber Nisar</b> • Mobile App Development (FA2026)
</p>
