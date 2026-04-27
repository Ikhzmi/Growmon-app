# 🎮 Command Reference - Growmon App

> Quick reference untuk semua commands yang sering digunakan

---

## 🚀 Development

### Run App

```bash
# Debug mode
flutter run

# Release mode
flutter run --release

# Profile mode
flutter run --profile

# Specific device
flutter run -d <device-id>

# Hot reload
# Press 'r' in terminal

# Hot restart
# Press 'R' in terminal
```

### Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Analyze build size
flutter build apk --analyze-size
```

---

## 🧪 Testing

### Integration Tests

```bash
# All integration tests
flutter test integration_test

# Specific test
flutter test integration_test/auth_flow_test.dart
flutter test integration_test/offline_sync_test.dart

# With verbose output
flutter test integration_test --verbose

# With specific device
flutter test integration_test --device-id=<device-id>

# With timeout
flutter test integration_test --timeout=5m

# Using scripts
./scripts/run_integration_tests.sh              # Linux/Mac
scripts\run_integration_tests.bat               # Windows
```

### Unit Tests

```bash
# All unit tests
flutter test

# Specific test file
flutter test test/core/utils/zscore_calculator_test.dart

# With coverage
flutter test --coverage

# Generate HTML coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html                   # Mac
xdg-open coverage/html/index.html               # Linux
start coverage/html/index.html                  # Windows

# Watch mode (auto-run on file change)
flutter test --watch
```

---

## 📦 Dependencies

```bash
# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Outdated packages
flutter pub outdated

# Add package
flutter pub add <package_name>

# Remove package
flutter pub remove <package_name>

# Clean
flutter clean
```

---

## 🔍 Code Analysis

```bash
# Analyze code
flutter analyze

# Format code
flutter format .

# Format specific file
flutter format lib/main.dart

# Check formatting (dry run)
flutter format --set-exit-if-changed .

# Fix issues
dart fix --apply
```

---

## 📱 Device Management

```bash
# List devices
flutter devices

# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator-id>

# Create emulator
flutter emulators --create --name <name>

# Android specific
adb devices                                     # List Android devices
adb kill-server                                 # Restart adb
adb start-server

# iOS specific (Mac only)
xcrun simctl list devices                       # List iOS simulators
open -a Simulator                               # Open simulator
```

---

## 🔥 Firebase

### Firebase CLI

```bash
# Login
firebase login

# Init project
firebase init

# Deploy
firebase deploy

# Deploy specific service
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only functions

# Emulator
firebase emulators:start
firebase emulators:start --only auth,firestore
```

### FlutterFire CLI

```bash
# Install
dart pub global activate flutterfire_cli

# Configure
flutterfire configure

# Update
flutterfire reconfigure
```

---

## 🗄️ Hive (Local Database)

```bash
# Generate adapters
flutter packages pub run build_runner build

# Watch mode (auto-generate)
flutter packages pub run build_runner watch

# Clean and rebuild
flutter packages pub run build_runner build --delete-conflicting-outputs
```

---

## 🐛 Debugging

```bash
# Flutter logs
flutter logs

# Clear logs
flutter logs --clear

# Verbose logs
flutter logs -v

# Android logs
adb logcat

# iOS logs (Mac only)
xcrun simctl spawn booted log stream --predicate 'processImagePath endswith "Runner"'

# DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Observatory (deprecated, use DevTools)
flutter run --observatory-port=8888
```

---

## 🎨 Assets & Resources

```bash
# Generate app icons
flutter pub run flutter_launcher_icons:main

# Generate splash screen
flutter pub run flutter_native_splash:create

# Clean assets
flutter clean
flutter pub get
```

---

## 📊 Performance

```bash
# Profile app
flutter run --profile

# Trace startup
flutter run --profile --trace-startup

# Trace Skia
flutter run --profile --trace-skia

# Performance overlay
# Press 'P' in terminal while app running

# Widget rebuild stats
# Press 'w' in terminal

# Memory usage
# Press 'M' in terminal
```

---

## 🔐 Code Signing (Android)

```bash
# Generate keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Verify keystore
keytool -list -v -keystore ~/upload-keystore.jks -alias upload

# Get SHA-1 (for Firebase)
keytool -list -v -keystore ~/upload-keystore.jks -alias upload | grep SHA1
```

---

## 📝 Git Commands

```bash
# Create feature branch
git checkout develop
git pull origin develop
git checkout -b feature/A-nama-fitur

# Commit changes
git add .
git commit -m "feat: deskripsi fitur"

# Push branch
git push origin feature/A-nama-fitur

# Create PR
# Use GitHub web interface

# Update from develop
git checkout develop
git pull origin develop
git checkout feature/A-nama-fitur
git merge develop

# Squash commits
git rebase -i HEAD~3
```

---

## 🚢 Deployment

### Pre-Deployment

```bash
# Clean build
flutter clean
flutter pub get

# Run all tests
flutter test
flutter test integration_test

# Analyze code
flutter analyze

# Check formatting
flutter format --set-exit-if-changed .
```

### Build Release

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS (Mac only)
flutter build ios --release

# Verify build
ls -lh build/app/outputs/flutter-apk/
ls -lh build/app/outputs/bundle/release/
```

### Deploy Firebase

```bash
# Deploy all
firebase deploy

# Deploy specific
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only functions
firebase deploy --only hosting
```

---

## 🔧 Troubleshooting

### Common Issues

```bash
# Gradle issues (Android)
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get

# CocoaPods issues (iOS)
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter pub get

# Build cache issues
flutter clean
rm -rf build/
rm -rf .dart_tool/
flutter pub get

# Hive issues
flutter clean
rm -rf *.hive
rm -rf *.lock
flutter pub get

# Firebase issues
flutterfire reconfigure
flutter clean
flutter pub get
```

### Reset Everything

```bash
# Nuclear option (reset everything)
flutter clean
rm -rf build/
rm -rf .dart_tool/
rm -rf ios/Pods/
rm -rf ios/.symlinks/
rm -rf android/.gradle/
rm -rf pubspec.lock
flutter pub get
cd ios && pod install && cd ..
```

---

## 📚 Documentation

```bash
# Generate documentation
dart doc .

# Open documentation
open doc/api/index.html                         # Mac
xdg-open doc/api/index.html                     # Linux
start doc/api/index.html                        # Windows
```

---

## 🎯 Quick Commands

### Daily Development

```bash
# Start development
flutter pub get
flutter run

# Before commit
flutter analyze
flutter format .
flutter test
git add .
git commit -m "feat: description"
git push
```

### Before PR

```bash
# Full check
flutter clean
flutter pub get
flutter analyze
flutter format --set-exit-if-changed .
flutter test
flutter test integration_test
```

### Before Release

```bash
# Full build & test
flutter clean
flutter pub get
flutter analyze
flutter test
flutter test integration_test
flutter build apk --release
flutter build appbundle --release
```

---

## 💡 Tips

### Aliases (Add to ~/.bashrc or ~/.zshrc)

```bash
# Flutter aliases
alias fl='flutter'
alias flr='flutter run'
alias flt='flutter test'
alias fla='flutter analyze'
alias flf='flutter format .'
alias flc='flutter clean'
alias flpg='flutter pub get'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline'

# Testing aliases
alias test-all='flutter test && flutter test integration_test'
alias test-int='flutter test integration_test'
alias test-cov='flutter test --coverage'
```

### VS Code Tasks (Add to .vscode/tasks.json)

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Flutter: Run Tests",
      "type": "shell",
      "command": "flutter test",
      "group": "test"
    },
    {
      "label": "Flutter: Run Integration Tests",
      "type": "shell",
      "command": "flutter test integration_test",
      "group": "test"
    },
    {
      "label": "Flutter: Analyze",
      "type": "shell",
      "command": "flutter analyze",
      "group": "build"
    }
  ]
}
```

---

**Last Updated:** Sprint 6  
**Maintained by:** Dev A Team
