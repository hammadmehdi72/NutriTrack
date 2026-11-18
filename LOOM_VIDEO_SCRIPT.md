# NutriTrack — Official Loom Video Presentation Script

> **Course**: Mobile App Development (FA2026)  
> **Student / Presenter**: Hammad Mehdi  
> **Course Supervisor**: Ma'am Umber Nisar  
> **Target Video Duration**: 3 to 4 Minutes  
> **Recommended Setup**: Loom screen recording (Android Emulator or Browser on left, webcam circle in corner)  

---

## ⏱️ Quick Timeline & Pacing Guide

| Time | Section | Screen Shown |
|:---|:---|:---|
| **0:00 – 0:30** | Introduction & Project Overview | Face + Splash Screen |
| **0:30 – 1:00** | Authentication & Password Security | Auth Screen (Login / Register) |
| **1:00 – 1:45** | Dashboard, Hydration & AI Insights | Dashboard Screen (Tab 1) |
| **1:45 – 2:30** | Meal Diary, Camera & AI Food Scanner | Diary Screen (Tab 2) + Add Meal |
| **2:30 – 3:00** | REST API Global Food Search | Food Database (Tab 4) |
| **3:00 – 3:30** | Analytics & fl_chart Data Visualization | Analytics Screen (Tab 3) |
| **3:30 – 4:00** | Profile, BMR/TDEE Calculator & Conclusion | Profile Screen (Tab 5) |

---

## 🎬 Word-for-Word Video Script

---

### 1. Introduction & Overview (0:00 – 0:30)

**[VISUAL]**: *Webcam visible, screen showing the emulator launching through the animated Splash Screen with student credentials badge.*

**[SPOKEN WORDS]**:
> "Assalam-o-Alaikum and hello everyone!  
> My name is **Hammad Mehdi**, and today I am excited to present my final project for the **Mobile App Development** course, supervised by **Ma'am Umber Nisar**.
> 
> My application is called **NutriTrack — Smart Meal & Nutrition Tracker**.  
> It is an offline-first, production-grade cross-platform mobile application built using **Flutter**, **Firebase Cloud Firestore**, and the **Provider** state management pattern.
> 
> It addresses a real-world problem: helping users effortlessly log their nutrition, stay hydrated, scan food with AI, and track their calorie budget with zero latency—even without an active internet connection."

---

### 2. Authentication & Password Security (0:30 – 1:00)

**[VISUAL]**: *On the Auth Screen. Toggle between 'Sign In' and 'Create Account'. Type a few characters in password to show strength meter. Then tap '1-Tap Demo Login'.*

**[SPOKEN WORDS]**:
> "Starting with **Feature 1: Authentication and Security**.  
> Here on our **Split Dark Hero** authentication screen, we have full Firebase Email and Password integration with session persistence.
> 
> If I switch to **Create Account**, you'll notice our live **Password Security Meter**. As the user types, it dynamically evaluates character length, uppercase letters, numbers, and special symbols in real time.
> 
> For instant testing during viva and evaluation, I implemented a **1-Tap Demo Login** card pre-configured with my academic credentials. With a single tap, credentials auto-populate, authenticating directly into our main interface."

---

### 3. Dashboard Hub, Hydration & AI Insights (1:00 – 1:45)

**[VISUAL]**: *Landing on Dashboard. Point cursor to Calorie Budget card, Macro progress tiles, tap '+' on Water Tracker, show sync badge.*

**[SPOKEN WORDS]**:
> "Welcome to the **Dashboard**—the central hub of NutriTrack.  
> At the top, you see our verified **Sync Status Badge** confirming whether data is currently synced to Cloud Firestore or cached locally.
> 
> The **Calorie Budget Card** immediately displays today's consumed calories against the user's daily target, accompanied by an interactive progress bar.
> 
> Below that, we have our **Macronutrient Progress Tiles** tracking Protein, Carbs, and Fats with visual color coding.
> 
> Here is one of our bonus advanced features: the **Interactive Daily Water Tracker**. With these quick increment and decrement buttons, users can log glasses of water in real time, updating their hydration pacing instantly.
> 
> We also have dynamic **Nutrition Insights** that automatically advise users whether to increase protein intake or enjoy a light evening snack."

---

### 4. Meal Diary, Media Handling & AI Food Scanner (1:45 – 2:30)

**[VISUAL]**: *Tap 'Diary' (Tab 2). Scroll through food cards with photos. Tap the floating '+' button or 'AI Scan'.*

**[SPOKEN WORDS]**:
> "Next, let's explore **Feature 2: The Meal Diary and CRUD Operations**.
> 
> In the diary, every meal card features real food photography, category badges for Breakfast, Lunch, Dinner, or Snacks, exact macro breakdowns, and favorite toggles.
> 
> Users can filter by meal type or search dynamically by name with debounced filtering.
> 
> For **Media Handling**, tapping the camera icon allows users to snap photos with their camera or pick from their gallery, which automatically compresses and uploads to **Firebase Storage**.
> 
> Even more exciting is our **AI Food Recognition Scanner**, powered by Google Gemini Vision. Users can snap a picture of any meal, and the AI automatically analyzes the dish, estimating calories, protein, carbs, and fats before adding it to their diary."

---

### 5. RESTful API Global Food Database (2:30 – 3:00)

**[VISUAL]**: *Tap 'Food DB' (Tab 4). Type 'Oatmeal' or 'Apple' in search bar and tap Search. Show live results.*

**[SPOKEN WORDS]**:
> "Now turning to **Feature 3: RESTful API Integration**.
> 
> The **Food DB** tab connects directly to the **Open Food Facts global REST API**, giving our users access to over 100,000 verified foods and ingredients worldwide.
> 
> When I search for an item like *Oatmeal*, the app issues an asynchronous HTTP request, parses the JSON payload into type-safe Dart models, and presents the results with verified nutritional facts and a 1-tap 'Log to Diary' action.
> 
> All network calls are wrapped with a strict 10-second timeout and graceful fallback mock handling so the UI never freezes."

---

### 6. Analytics & Data Visualization (3:00 – 3:30)

**[VISUAL]**: *Tap 'Analytics' (Tab 3). Show Donut Chart and Weekly Bar Chart.*

**[SPOKEN WORDS]**:
> "For our **Advanced Feature 1: Data Visualization**, we have a dedicated **Analytics Screen** built using the `fl_chart` library.
> 
> Here, users can view an interactive **Macronutrient Distribution Donut Chart**, showing the exact percentage ratio of Protein, Carbohydrates, and Fats consumed today.
> 
> Below, the **Weekly Calorie Pacing Bar Chart** benchmarks each day of the week against the user's target calorie goal, highlighting dietary consistency and adherence."

---

### 7. Profile, BMR / TDEE Calculator & Conclusion (3:30 – 4:00)

**[VISUAL]**: *Tap 'Profile' (Tab 5). Show BMR stats, toggle Dark Mode switch, and summarize.*

**[SPOKEN WORDS]**:
> "Finally, on the **Profile & Settings** screen:
> 
> We integrated a clinical **BMR and TDEE Health Calculator** based on the scientific Mifflin-St Jeor equation. It computes daily metabolic burn from the user's age, height, weight, and activity level.
> 
> We also have full **Dark Mode** support that persists across app restarts via `SharedPreferences`.
> 
> In summary, **NutriTrack** fully achieves:
> - All **8 Mandatory Rubric Features** (Auth, Firestore CRUD, REST API, UI/UX, Camera/Media, Search/Filter, Validation, Settings)
> - **5 Advanced Features** (Data Visualization, Social Sharing, AI Scanner, Water Tracker, and BMR Calculator)
> - And 100% offline-first dual-storage synchronization.
> 
> Thank you so much for your time, and I look forward to your questions during the viva!"

---

## 💡 Top 5 Tips for a High-Scoring Loom Video

1. **Keep it under 4 minutes**: Examiners grade dozens of submissions—concise, confident delivery stands out.
2. **Camera on**: Keep your webcam face bubble in the bottom corner of Loom for personal engagement.
3. **Use the 1-Tap Demo Login**: Don't waste 30 seconds typing an email and password on screen; tap the demo card.
4. **Speak clearly & pace yourself**: Read through the script twice out loud before hitting record.
5. **Turn off notifications**: Ensure Windows notifications or emulator alerts are silenced.
