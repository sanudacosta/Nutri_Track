# NutriTrack - Nutrition Tracking & Meal Planning App

A comprehensive Flutter mobile application for nutrition tracking, meal planning, and fitness goal management with Firebase backend.

## 📱 Project Overview

NutriTrack helps users track their daily nutrition, plan meals, and achieve their fitness goals through an intuitive and modern interface.

## 🚀 Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod 2.5+ with code generation
- **Navigation**: GoRouter 14.x
- **Backend**: Firebase
  - Authentication
  - Cloud Firestore
  - Firebase Storage
  - Cloud Messaging
- **UI**: Material Design 3 with Google Fonts (Poppins)
- **Architecture**: Clean Architecture with feature-first structure
- **Code Generation**: 
  - Freezed for immutable models
  - Riverpod Generator for providers
  - JSON Serializable for API models

## ✅ Phase 1: Authentication Flow (COMPLETED)

### Implemented Features:
- ✅ Splash Screen with animated logo
- ✅ Email/Password authentication with Firebase Auth
- ✅ User registration with validation
- ✅ Login with error handling
- ✅ Google Sign-In integration (optional)
- ✅ Onboarding flow (3 screens with smooth animations)
- ✅ Role-based access (Admin/User)
- ✅ Clean Architecture implementation:
  - Domain Layer (Entities, Repositories, Use Cases)
  - Data Layer (Models, Data Sources, Repository Implementation)
  - Presentation Layer (Screens, Controllers, Providers)
- ✅ Material Design 3 theme with custom colors
- ✅ Form validation
- ✅ State management with Riverpod
- ✅ Navigation with auth guards using GoRouter

### Project Structure:
```
lib/
├── core/
│   ├── constants/          # App constants
│   ├── error/              # Failure classes
│   ├── router/             # GoRouter configuration
│   ├── services/           # Firebase & local storage
│   ├── theme/              # Material Design 3 theme
│   ├── usecases/           # Base use case
│   └── utils/              # Validators, date utils
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/    # Remote & local data sources
│   │   │   ├── models/         # User model
│   │   │   └── repositories/   # Repository implementation
│   │   ├── domain/
│   │   │   ├── entities/       # User entity
│   │   │   ├── repositories/   # Repository interface
│   │   │   └── usecases/       # Sign in, sign up, etc.
│   │   └── presentation/
│   │       ├── controllers/    # Auth state controller
│   │       └── screens/        # UI screens
│   ├── home/
│   │   └── presentation/
│   │       └── screens/        # Home screen (placeholder)
│   └── shared/
│       └── providers/          # Shared Riverpod providers
└── main.dart
```

## 🔧 Setup Instructions

### Prerequisites:
- Flutter SDK (3.2.0 or higher)
- Dart SDK (3.8.1 or higher)
- Firebase project configured
- Android Studio / VS Code with Flutter extensions

### Installation:

1. **Navigate to project directory**:
   ```bash
   cd Nutri_Track
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run code generation**:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Firebase Configuration**:
   - The `google-services.json` file is already configured in `android/app/`
   - Project ID: `nutritrack-5116d`
   - Package: `com.nutritrack.nutri_track_app`

5. **Run the app**:
   ```bash
   flutter run
   ```

## 📋 Upcoming Phases

### Phase 2: User Goals & Daily Targets (Coming Next)
- Goal type selection (Weight Loss, Fat Burn, Muscle Building, etc.)
- Customizable daily targets (Calories, Protein, Carbs, Fat, Water, Vitamins)
- Goal wizard with visual cards
- Target calculations with multipliers

### Phase 3: Nutrition Tracking
- Daily food logging by meal type
- Manual entry with nutritional values
- Serving size tracking
- Real-time calorie calculations
- Macro progress indicators
- Daily log history

### Phase 4: Meal Planning
- Admin-managed meal categories
- Pre-defined meals database
- Recipes with ingredients
- Preparation instructions
- One-tap meal addition to log

### Phase 5: Progress Tracking & Analytics
- Weekly/Monthly charts
- Macro distribution visualizations
- Goal progress tracking
- Achievement badges

### Phase 6: Additional Features
- Push notifications & reminders
- Profile management
- Admin panel
- Modern floating bottom navigation

## 🎨 Design System

### Colors:
- **Primary**: Purple (#6C63FF)
- **Secondary**: Pink (#FF6584)
- **Accent Green**: #00D9A5
- **Accent Orange**: #FFB800
- **Protein**: Red (#FF6B6B)
- **Carbs**: Teal (#4ECDC4)
- **Fat**: Yellow (#FFD93D)

### Typography:
- Font Family: Poppins (Google Fonts)
- Material Design 3 text styles

## 🔐 Firebase Collections Structure

```
users/
  {userId}/
    - email: string
    - displayName: string
    - role: "admin" | "user"
    - photoUrl: string?
    - createdAt: timestamp
    - updatedAt: timestamp

categories/
  {categoryId}/
    - name: string
    - description: string
    - imageUrl: string
    - order: number

meals/
  {mealId}/
    - name: string
    - categoryId: string
    - calories: number
    - protein: number
    - carbs: number
    - fat: number
    - ingredients: array
    - instructions: string
    - imageUrl: string
    - prepTime: number

food_logs/
  {userId}/
    {date}/
      {logId}/
        - mealType: string
        - foodName: string
        - calories: number
        - protein: number
        - carbs: number
        - fat: number
        - servingSize: string
        - timestamp: timestamp

goals/
  {userId}/
    - goalType: string
    - dailyCalories: number
    - dailyProtein: number
    - dailyCarbs: number
    - dailyFat: number
    - dailyWater: number
    - createdAt: timestamp
```

## 🧪 Testing

Run tests:
```bash
flutter test
```

## 📱 Supported Platforms

- ✅ Android (API 23+)
- ⏳ iOS (Coming soon)
- ⏳ Web (Coming soon)

## 🤝 Contributing

This is a phased development project. Currently in Phase 1 (Authentication).

## 📄 License

Private project - All rights reserved

---

**Current Version**: 1.0.0+1  
**Last Updated**: December 10, 2025  
**Status**: Phase 1 Complete ✅
