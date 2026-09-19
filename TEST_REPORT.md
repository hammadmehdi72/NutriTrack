# NutriTrack - Manual Testing & Verification Report

**Tester**: Mobile App Development Quality Assurance  
**Date**: September 2026  
**Status**: PASSED (100% Core & Advanced Acceptance Criteria Met)

---

## 1. Automated Test Execution

Command: `flutter test`  
Result: **3/3 unit tests passed (0 failures)**  
- Email format validation (acceptance & rejection)
- Password length validation (minimum 6 characters)
- Model serialization & JSON deserialization integrity

Command: `flutter analyze`  
Result: **0 issues found** (0 errors, 0 warnings, 0 lints)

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
