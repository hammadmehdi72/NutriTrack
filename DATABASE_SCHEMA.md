# NutriTrack - Database Schema & Architecture

NutriTrack uses an **offline-first dual database architecture** combining local persistent caching with Cloud Firestore.

---

## 1. Cloud Firestore Collection Structure

`
firestore_root
│
└── users/ (collection)
    │
    └── {userId}/ (document)
        ├── uid: string
        ├── email: string
        ├── displayName: string
        ├── photoUrl: string (optional)
        ├── dailyCalorieGoal: number (e.g., 2000)
        ├── isDarkMode: boolean
        ├── notificationsEnabled: boolean
        ├── unitSystem: string ('metric' | 'imperial')
        ├── createdAt: timestamp
        │
        └── meals/ (sub-collection)
            │
            └── {mealId}/ (document)
                ├── id: string (UUID v4)
                ├── userId: string
                ├── name: string (e.g., 'Avocado Toast with Poached Egg')
                ├── calories: number (e.g., 380)
                ├── protein: number (grams, e.g., 16.0)
                ├── carbs: number (grams, e.g., 32.0)
                ├── fat: number (grams, e.g., 20.0)
                ├── category: string ('Breakfast' | 'Lunch' | 'Dinner' | 'Snack')
                ├── imageUrl: string (Firebase Storage URL)
                ├── localImagePath: string (local device file path)
                ├── notes: string
                ├── isFavorite: boolean
                └── createdAt: string (ISO 8601 timestamp)
`

---

## 2. Document JSON Schemas

### User Profile Document (users/{userId})
`json
{
   uid: aB81xYqP90mLzK34,
  email: student@university.edu,
  displayName: Jane Doe,
  photoUrl: https://firebasestorage.googleapis.com/v0/b/nutritrack.appspot.com/o/users%2FaB81xYqP90mLzK34%2Favatar.jpg?alt=media,
  dailyCalorieGoal: 2100,
  isDarkMode: false,
  notificationsEnabled: true,
  unitSystem: metric,
  settings: {            // synced by PreferenceService (Gemini API key is never synced)
    isDarkMode: false, dailyCalorieGoal: 2100, notificationsEnabled: true, unitSystem: metric,
    waterGlasses: 6, waterTargetGlasses: 8, waterDate: 2026-12-07,
    age: 22, heightCm: 175, weightKg: 70, activityLevel: Moderate, nutritionGoal: Maintain,
    updatedAtMs: 1796623000000   // newest change wins when syncing devices
  }
}
`
Settings, water and body stats are saved locally first (instant), then pushed to `users/{uid}.settings`. If offline, a dirty flag keeps the change and it is pushed on reconnect; on login the newer copy (cloud or phone) wins.

### Meal Record Document (users/{userId}/meals/{mealId})
`json
{
  id: e4b2d187-5678-4321-9abc-0123456789ab,
  userId: aB81xYqP90mLzK34,
  name: Grilled Salmon Quinoa Bowl,
  calories: 620,
  protein: 42.0,
  carbs: 48.0,
  fat: 22.0,
  category: Lunch,
  imageUrl: https://firebasestorage.googleapis.com/v0/b/nutritrack.appspot.com/o/users%2FaB81xYqP90mLzK34%2Fmeals%2Fe4b2d187.jpg?alt=media,
  localImagePath: /data/user/0/com.nutritrack/cache/meal_1726740000.jpg,
  notes: Served with steamed broccoli and extra virgin olive oil drizzle,
  isFavorite: true,
  createdAt: 2026-09-19T12:00:00.000Z
}
`

---

## 3. Local Storage Schema (SharedPreferences)

Key | Data Type | Purpose
:--- | :--- | :---

utritrack_local_meals_{userId} | JSON String (Array of objects) | Immediate offline read/write and instant startup

utritrack_offline_queue_{userId} | JSON String (Array of mutation tasks) | Queued CRUD actions executed when offline

utritrack_theme_mode | Boolean | True if Dark Mode is active

utritrack_calorie_goal | Integer | Daily target in kcal

utritrack_remember_me | Boolean | Remember Me login status

utritrack_saved_email | String | Persisted user email for convenience

---

## 4. Firestore Security Rules

`javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      // User-specific meal subcollection
      match /meals/{mealId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
`

---

## 5. Storage Security Rules (Firebase Storage)

`javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
`
