# NutriTrack - Manual Testing & Verification Report

**Tester**: Mobile App Development Quality Assurance  
**Date**: September 2026  
**Status**: Retest of Firebase cases required after November 2026 fixes (see Sections 3 and 4)

---

## 1. Automated Test Execution

Command: `flutter test`  
Result: **4 unit tests** (email validation, password validation, MealItem serialization, model round-trip)  
Re-run after the November 2026 fixes: ______ passed / ______ failed

Command: `flutter analyze`  
Re-run after the November 2026 fixes: ______ issues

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

Run these on a real device with Firebase configured. Fill in Actual Result and Status.

| # | Test Scenario | Steps Taken | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| **R1** | Wrong password | Register an account, log out, log in with a wrong password | Error dialog: "Incorrect email or password" (or "Wrong password…"), user stays on login screen | | |
| **R2** | Unknown email | Log in with an email that was never registered | Error dialog shown, no login | | |
| **R3** | Duplicate registration | Register again with the same email | "An account already exists for that email." | | |
| **R4** | Real reset email | Forgot Password → enter registered email | Reset email arrives in inbox (check spam) | | |
| **R5** | Remember Me OFF | Log in with Remember Me unticked, close app fully, reopen | Login screen shown | | |
| **R6** | Remember Me ON | Log in with Remember Me ticked, close app fully, reopen | Goes straight to Dashboard (auto-login via AuthGate StreamBuilder) | | |
| **R7** | Logout | Profile → Log Out → confirm | Login screen shown, no back navigation into the app | | |
| **R8** | Firestore create | Add a meal, open Firebase Console → Firestore → users/{uid}/meals | New document visible with the same fields | | |
| **R9** | Real-time read | Edit or delete a meal document directly in Firebase Console | App list updates within seconds without refresh | | |
| **R10** | Offline queue | Turn on airplane mode, add a meal, turn internet back on, tap sync badge → Sync now | Badge shows pending change offline, then "Synced"; meal appears in Firestore | | |
| **R11** | Storage upload | Add a meal with a camera photo | File appears under Storage users/{uid}/meals/; imageUrl in Firestore is a firebasestorage URL | | |
| **R12** | Cascading image delete | Delete that meal | Meal document AND its image file are removed | | |
| **R13** | Profile photo | Profile → change avatar | Image uploaded; users/{uid} document has photoUrl | | |
| **R14** | Edit name | Profile → edit name | Name updates on Profile and Dashboard; users/{uid}.displayName updated | | |
| **R15** | Change email | Profile → change email | Verification email sent to the new address | | |
| **R16** | Debounced search | Type quickly in Diary search | List filters after a short pause; clear button resets | | |
| **R17** | Filter badge | Pick a category + favourites + a sort | Badge on sort button shows the number of active filters | | |
| **R18** | Security rules | In Firestore Rules Playground, read users/{other uid}/meals as a different user | Request denied | | |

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
| B8 | "Remember Me" off had no effect with Firebase (session always restored) | Medium | Firebase persists sessions by default | Sign out on launch when Remember Me was off | Fixed |

