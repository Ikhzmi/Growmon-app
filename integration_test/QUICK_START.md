# 🚀 Quick Start - Integration Tests

> **5 menit untuk mulai testing!**

---

## ⚡ Super Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Start emulator/device
flutter emulators --launch <emulator-id>

# 3. Run tests
flutter test integration_test
```

**Done!** ✅

---

## 📱 Device Setup

### List Available Devices

```bash
flutter devices
```

### Start Android Emulator

```bash
# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator-id>
```

### Start iOS Simulator (Mac only)

```bash
# List simulators
xcrun simctl list devices

# Boot simulator
open -a Simulator
```

---

## 🧪 Run Tests

### All Tests

```bash
flutter test integration_test
```

### Specific Test

```bash
# Auth flow only
flutter test integration_test/auth_flow_test.dart

# Offline sync only
flutter test integration_test/offline_sync_test.dart
```

### With Specific Device

```bash
flutter test integration_test --device-id=<device-id>
```

### Verbose Output

```bash
flutter test integration_test --verbose
```

---

## 🔥 Firebase Setup (Optional but Recommended)

### Install Firebase Tools

```bash
npm install -g firebase-tools
```

### Start Emulator

```bash
# Terminal 1
firebase emulators:start

# Terminal 2
flutter test integration_test
```

---

## 🐛 Troubleshooting

### Test Timeout

```bash
# Increase timeout
flutter test integration_test --timeout=5m
```

### Firebase Connection Error

1. Check `google-services.json` exists
2. Check internet connection
3. Try Firebase Emulator

### Hive Box Error

```bash
flutter clean
flutter pub get
```

### Device Not Found

```bash
# Restart adb (Android)
adb kill-server
adb start-server

# Restart simulator (iOS)
killall Simulator
open -a Simulator
```

---

## 📊 Check Results

### Test Output

Tests akan print hasil di console:
- ✅ Green = Passed
- ❌ Red = Failed
- ⏳ Yellow = Skipped

### Coverage Report

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## 🎯 What's Being Tested?

### Auth Flow Test
- ✅ Register new user
- ✅ Login with credentials
- ✅ Logout
- ✅ Error handling

### Offline Sync Test
- ✅ Offline mode
- ✅ Data caching
- ✅ Sync queue
- ✅ Online sync

---

## 📚 More Info

- **Full Guide:** `integration_test/README.md`
- **Sprint 6 Docs:** `SPRINT_6_TESTING.md`
- **Summary:** `SPRINT_6_SUMMARY.md`

---

## 💡 Tips

1. **Use Firebase Emulator** untuk testing lebih cepat
2. **Run specific tests** saat development
3. **Check logs** jika test gagal: `flutter logs`
4. **Clean build** jika ada error aneh: `flutter clean`

---

## 🆘 Need Help?

1. Check README files
2. Check error logs
3. Contact Dev A team
4. Create GitHub issue

---

**Happy Testing!** 🎉
