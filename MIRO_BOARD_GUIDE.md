# NutriTrack — Miro Board Structure & Presentation Guide

> **Course**: Mobile App Development (FA2026)  
> **Student / Candidate**: Hammad Mehdi  
> **Supervisor**: Ma'am Umber Nisar  
> **Live Interactive Board**: [`miro_board.html`](miro_board.html) *(Double-click to open in any web browser)*  

This document provides the structured layout, sticky note content, and presentation narrative to set up your board on [Miro.com](https://miro.com) or to present directly using the interactive [`miro_board.html`](miro_board.html) canvas.

---

## 🎨 Miro Board Color Code Legend

| Color | Meaning / Category |
|:---|:---|
| 🟨 **Yellow Sticky** | Core Concepts, App Vision & Primary Q&A |
| 🟦 **Blue Sticky** | Architecture Layers, Academic Metadata & Navigation Hub |
| 🟩 **Green Sticky** | Problem Statement & Solution Highlights |
| 🟪 **Purple Sticky** | User Persona & Advanced Features |
| 🟥 **Rose / Pink Sticky** | Cloud Backend, Security Rules & Fallback Handling |

---

## 📐 Frame-by-Frame Miro Structure

### Frame 1: Project Identity & Viva Goals
- **Sticky 1 (Yellow)**: `🥗 App Title`: NutriTrack — Smart Meal & Nutrition Tracker. Intelligent, offline-first healthtech Flutter app engineered for real-time calorie budget tracking, Gemini Vision AI food recognition, and cloud synchronisation.
- **Sticky 2 (Blue)**: `🎓 Course Credentials`: Student: Hammad Mehdi • Supervisor: Ma'am Umber Nisar • Course: Mobile App Development (FA2026) • Platform: Flutter 3.24+ • Target: 100/100 Rubric Compliance.
- **Sticky 3 (Green)**: `🎯 Problem Solved`: Most nutrition apps are bloated, lose data without cellular service, and manual logging is slow and error-prone.
- **Sticky 4 (Purple)**: `👤 Persona`: "Alex", 24 y/o student wanting to track daily protein, stay hydrated, and discover recipes without complicated paywalls.

---

### Frame 2: User Journey & App Flow
Connect with arrows in Miro (`L` hotkey):
1. **Screen 1 (Splash)**: Staggered scale-in logo animation, session check, and student credit badge (`splash_screen.dart`).
2. **Screen 2 (Auth)**: Split Dark Hero authentication, live password security scoring, and 1-tap demo credentials (`auth_screen.dart`).
3. **Screen 3 (Dashboard Hub)**: Calorie budget card, macronutrient progress, water counter, and AI insights (`dashboard_screen.dart`).
4. **Screen 4 (Diary & Scanner)**: Real meal photography, category tags, macro breakdowns, and Gemini Vision AI food scanner (`meal_list_screen.dart`).
5. **Screen 5 (Analytics)**: `fl_chart` daily macro donut charts and weekly calorie pacing bar charts (`analytics_screen.dart`).
6. **Screen 6 (Profile)**: Mifflin-St Jeor BMR/TDEE calculator, Dark Mode toggle, and Cloud sync controls (`profile_screen.dart`).

---

### Frame 3: System Architecture & Clean Layering
Organize as stacked horizontal layers in Miro:
- **Layer 1: Presentation & UI**: Material Design 3, custom Royal Blue & Sapphire theme, responsive layout (`lib/screens/` & `lib/widgets/`).
- **Layer 2: State Management**: `MultiProvider` registering reactive services (`AuthService`, `DatabaseService`, `PreferenceService`, `StorageService`, `ApiService`).
- **Layer 3: Services & Offline Sync Engine**: Dual-storage strategy (`SharedPreferences` for 0ms lag + Cloud Firestore with auto-sync mutation queue).
- **Layer 4: External Gateways**: Open Food Facts REST API (100,000+ items) + Google Gemini Vision API for camera meal recognition.
- **Layer 5: Cloud Firebase Backend**: Firebase Auth, Cloud Firestore with user-scoped security rules, and Firebase Storage for food photos.

---

### Frame 4: Cloud Firestore & Offline Data Schema
Use two code/card blocks in Miro:
1. **Document: `MealItem`** (`users/{uid}/meals/{mealId}`):
   ```json
   {
     "id": "uuid-v4-string",
     "userId": "firebase_uid",
     "name": "Avocado Toast with Poached Egg",
     "calories": 380,
     "protein": 16.0,
     "carbs": 32.0,
     "fat": 20.0,
     "category": "Breakfast",
     "imageUrl": "https://firebasestorage...",
     "isFavorite": true,
     "createdAt": "Timestamp"
   }
   ```
2. **Document: `UserProfile`** (`users/{uid}`):
   ```json
   {
     "uid": "firebase_uid",
     "email": "hammad.mehdi@nutritrack.app",
     "displayName": "Hammad Mehdi",
     "dailyCalorieGoal": 2000,
     "waterTargetGlasses": 8,
     "age": 22,
     "heightCm": 175.0,
     "weightKg": 70.0,
     "activityLevel": "Moderate",
     "tdeeCalculated": 2350
   }
   ```

---

### Frame 5: 100-Point Rubric Verification Checklist
- [x] **Core 1 (Auth)**: Firebase Auth + session stream + password strength meter.
- [x] **Core 2 (Database)**: Cloud Firestore CRUD + offline queueing.
- [x] **Core 3 (REST API)**: Open Food Facts with JSON serialization and retry logic.
- [x] **Core 4 (UI / 6 Screens)**: Responsive Material 3 design system.
- [x] **Core 5 (Media Handling)**: Camera capture & photo gallery uploads to Firebase Storage.
- [x] **Core 6 (Search & Filter)**: Real-time search, category filters, and sorting.
- [x] **Core 7 (Error Handling)**: Form validation, friendly Firebase error mappings, and dialogs.
- [x] **Core 8 (Settings)**: Preferences persistence, Dark Mode, and calorie target adjustments.
- [x] **Advanced 1**: Data Visualization (`fl_chart` donut and bar charts).
- [x] **Advanced 2**: Native Social Sharing (`share_plus`).
- [x] **Bonus 3**: AI Food Scanner (Google Gemini Vision).
- [x] **Bonus 4**: Interactive Hydration Tracker.
- [x] **Bonus 5**: Clinical BMR / TDEE Health Calculator.

---

### Frame 6: Viva Defense Cheat Sheet (Examiner Q&A)

**Q1: How does your app ensure zero data loss when the user is offline?**
> **Answer**: NutriTrack uses an offline-first dual storage engine. Mutations write immediately to local `SharedPreferences` for 0ms UI latency, and are simultaneously placed into a pending sync queue. When connectivity is restored, `DatabaseService.syncData()` replays all pending operations to Cloud Firestore using server timestamps for conflict resolution.

**Q2: Why did you choose Provider for state management?**
> **Answer**: Provider provides scoped dependency injection with `ChangeNotifierProvider` and granular rebuilds through `Consumer` widgets. It keeps business logic decoupled from UI widgets, is straightforward to unit test, and avoids the heavy boilerplate of Bloc.

**Q3: How are user records secured against unauthorized access?**
> **Answer**: Cloud Firestore Security Rules enforce document isolation: `match /users/{userId}/meals/{mealId} { allow read, write: if request.auth != null && request.auth.uid == userId; }`. Users can only read and write their own data.

**Q4: How do you protect against REST API rate limits and timeouts?**
> **Answer**: All HTTP requests to Open Food Facts have strict 10-second timeout limits inside structured `try-catch` handlers. If the network drops or the public API throttles, graceful mock fallbacks ensure the user never sees a broken or blank screen.
