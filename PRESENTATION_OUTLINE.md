# NutriTrack Presentation Deck (12 Slides)

### Slide 1: Title & Overview
- **App Name**: NutriTrack - Smart Meal & Nutrition Tracker
- **Course**: Mobile App Development
- **Student / Presenter**: Hammad Mehdi
- **Course Supervisor / Instructor**: Ma'am Umber Nisar
- **Technology**: Flutter 3.x, Dart, Firebase, Open Food Facts REST API, fl_chart, share_plus

### Slide 2: Problem Statement & Motivation
- Nutrition tracking often suffers from tedious manual data entry and loss of records in low-connectivity areas.
- **Solution**: An offline-first mobile diary that syncs with cloud Firestore, auto-fetches food facts via REST API, and visualizes weekly progress with responsive charts.

### Slide 3: Application Architecture & Folder Hierarchy
- Clean separation of concerns following industry standards:
  - `lib/models/`: Strongly-typed entities (`MealItem`, `NutritionInfo`, `UserProfile`)
  - `lib/services/`: Modular business logic (`AuthService`, `DatabaseService`, `ApiService`, `StorageService`, `PreferenceService`)
  - `lib/screens/`: 6 responsive UI views
  - `lib/widgets/`: Reusable cards, inputs, charts
  - `lib/utils/`: Theme palettes, constants, regex validators

### Slide 4: Authentication & Security (Feature 1)
- Firebase Authentication with Email & Password
- Form validation (email regex, password length rules)
- Remember Me session persistence using `SharedPreferences`
- Automated password recovery emails
- Error code mapping with friendly user notifications

### Slide 5: Database & Offline-First Sync Architecture (Feature 2)
- **Local Layer**: Fast offline access and zero-latency startup using JSON device storage
- **Cloud Layer**: Cloud Firestore with user sub-collections (`users/{uid}/meals`)
- **Offline Queue**: Enqueues CREATE/UPDATE/DELETE mutations when offline
- Auto-sync triggers on reconnect with a live Sync Status Indicator (Synced, Syncing, Offline)

### Slide 6: RESTful API Integration (Feature 3)
- Integration with the **Open Food Facts REST API** (100,000+ foods)
- HTTP GET requests with custom user-agent headers and 10s timeouts
- Type-safe JSON parser transforming API nutrition data into `NutritionInfo` models
- Network retry logic and graceful offline fallback

### Slide 7: UI & Material Design 3 (Feature 4)
- Consistent Material 3 emerald and slate color palette
- Dark Mode / Light Mode support persisting across launches
- Responsive layouts tested on multiple screen dimensions
- Smooth Bottom Navigation Bar and unified AppBars

### Slide 8: Media Handling (Feature 5)
- Camera photo capture & Device Gallery image picking (`image_picker`)
- In-app image preview before saving
- Uploads to Firebase Storage with download URLs stored in Firestore
- Local image file fallback when working offline

### Slide 9: Search, Multi-Filter & Sorting (Feature 6)
- Instant real-time search as the user types
- Multi-dimensional filters: Meal Category (Breakfast, Lunch, Dinner, Snack) and Favorites
- Multiple sort options: Newest, Oldest, Calories (High/Low), Alphabetical (A-Z)
- Filter count badge and one-tap filter reset

### Slide 10: Advanced Features Implemented (Rubric Section 3)
- **Advanced Feature 1 - Data Visualization (`fl_chart`)**:
  - Interactive weekly calorie intake bar chart with goal comparison line
  - Daily macronutrient distribution donut chart (Protein, Carbs, Fat)
- **Advanced Feature 2 - Social Sharing (`share_plus`)**:
  - Native system share sheet integration to export daily summaries or recipe cards

### Slide 11: Testing & Code Quality (Rubric Section 5)
- 100% test pass rate with `flutter test`
- 0 warnings, 0 errors with `flutter analyze`
- Comprehensive error handling wrapping network, storage, and authentication operations

### Slide 12: Summary & Future Roadmap
- What we learned: Provider state management, offline-first caching, cloud sync, REST APIs.
- Next steps: Barcode scanning with camera, AI meal recognition from photos, Apple Health / Google Fit sync.
- Q&A.
