# Quick Start Guide - NutriTrack

## 🚀 Get Started in 5 Minutes

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Generate Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Step 3: Run the App
```bash
flutter run
```

## 📱 First Time Using the App?

### User Flow:
1. **Splash Screen** → Shows for 2 seconds with animated logo
2. **Onboarding** → 3 screens explaining the app features (first time only)
3. **Login/Register** → Create account or sign in
4. **Home Screen** → Main dashboard (placeholder for now)

### Test Accounts:

**Create your own account:**
- Click "Sign Up" on login screen
- Enter name, email, and password (min 6 characters)
- Or use "Continue with Google" for faster sign-up

**Features to Try:**
- ✅ Sign up with email/password
- ✅ Sign in with email/password
- ✅ Sign in with Google (if configured)
- ✅ View onboarding screens
- ✅ Skip onboarding
- ✅ Sign out from home screen

## 🔧 Development Commands

### Run Code Generation (After Changes)
```bash
# Watch mode (auto-generates on file changes)
dart run build_runner watch

# Build once
dart run build_runner build --delete-conflicting-outputs
```

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

### Format Code
```bash
dart format lib/
```

### Clean Build
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## 📂 Key Files to Know

### Configuration
- `pubspec.yaml` - Dependencies
- `android/app/google-services.json` - Firebase config
- `lib/main.dart` - App entry point

### Core
- `lib/core/theme/app_theme.dart` - Colors & styling
- `lib/core/constants/app_constants.dart` - App constants
- `lib/core/router/app_router.dart` - Navigation

### Authentication
- `lib/features/auth/presentation/screens/` - UI screens
- `lib/features/auth/presentation/controllers/auth_controller.dart` - State management
- `lib/features/shared/providers/auth_providers.dart` - Riverpod providers

## 🎨 Customization

### Change App Name
Update in:
- `lib/core/constants/app_constants.dart`
- `pubspec.yaml`
- `android/app/src/main/AndroidManifest.xml`

### Change Colors
Edit: `lib/core/theme/app_theme.dart`

### Modify Firebase Config
Replace: `android/app/google-services.json`

## ❓ Troubleshooting

### Issue: Build Errors
**Solution:**
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Issue: Firebase Not Working
**Solution:**
- Check `google-services.json` is in `android/app/`
- Verify package name matches: `com.nutritrack.nutri_track_app`
- Rebuild: `flutter run`

### Issue: Code Generation Errors
**Solution:**
```bash
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Issue: Hot Reload Not Working After Changes
**Solution:**
- For code generation changes, do a hot restart (not reload)
- Or rebuild completely: `flutter run`

## 🔐 Firebase Setup (If Needed)

If you need to set up your own Firebase project:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Add an Android app with package: `com.nutritrack.nutri_track_app`
4. Download `google-services.json`
5. Replace the file in `android/app/google-services.json`
6. Enable Authentication (Email/Password and Google)
7. Create Firestore database
8. Enable Firebase Storage

## 📚 Learning Resources

### Flutter
- [Flutter Docs](https://docs.flutter.dev/)
- [Dart Language](https://dart.dev/)

### Riverpod
- [Riverpod Docs](https://riverpod.dev/)
- [Code Generation](https://riverpod.dev/docs/concepts/about_code_generation)

### Firebase
- [FlutterFire](https://firebase.flutter.dev/)
- [Firebase Auth](https://firebase.flutter.dev/docs/auth/overview)

### Go Router
- [Go Router Docs](https://pub.dev/packages/go_router)

## 🎯 Next Development Steps

Ready to continue? Check out:
- `PHASE1_COMPLETE.md` for what's done
- `README.md` for upcoming features
- Start Phase 2: User Goals & Daily Targets!

---

**Happy Coding! 🚀**
