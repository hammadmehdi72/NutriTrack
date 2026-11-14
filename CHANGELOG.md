# Changelog

All notable changes to the **NutriTrack** project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-11-14

### Added
- **User Authentication**: Firebase Email & Password registration, login, Remember Me credentials caching, password recovery dialog, and live password security strength meter (`PasswordSecurityWidget`).
- **Offline-First CRUD Architecture**: Real-time Cloud Firestore synchronization combined with persistent local caching and mutations queue for 100% offline usability.
- **RESTful API Integration**: Live search across 100,000+ verified foods via the Open Food Facts API with typed model serialization.
- **Data Visualization (`fl_chart`)**: Dedicated Analytics Screen featuring weekly calorie intake bar charts and daily macronutrient distribution donut charts.
- **AI Food Recognition Scanner**: Camera recognition dialog powered by Google Gemini Vision API to estimate meal calories, macros, and descriptions from food photos.
- **Hydration Tracker**: Interactive daily water intake logging with instant target pacing and visual progress bar.
- **BMR & TDEE Health Calculator**: Clinical Mifflin-St Jeor formula implementation calculating metabolic rates and target calories from user body metrics.
- **Social Sharing (`share_plus`)**: Native sharing of meal logs and daily nutrition summaries to messaging and social media applications.
- **Media Handling**: Camera capture and photo gallery picking via `image_picker` with Firebase Storage cloud uploads.
- **Modern Brand Identity**: Vector squircle emblem (`NutriTrackBrandLogo`) with Royal Blue & Deep Sapphire design system (`#2563EB`, `#1D4ED8`).
