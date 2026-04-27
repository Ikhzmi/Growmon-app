# Integration Tests - Sprint 6

Integration tests untuk aplikasi Growmon, fokus pada Sprint 6 Dev A:
1. **Auth Flow Test** - Register → Login → Logout
2. **Offline Sync Test** - Offline → Input Data → Online → Sync

## 📋 Prerequisites

Sebelum menjalankan integration test, pastikan:

1. **Flutter SDK** terinstal dan up-to-date
2. **Firebase Project** sudah dikonfigurasi
3. **Emulator/Device** sudah running
4. **Dependencies** sudah terinstal:
   ```bash
   flutter pub get
   ```

## 🚀 Cara Menjalankan Integration Test

### 1. Setup Firebase Test Environment

Untuk testing, disarankan menggunakan Firebase project terpisah atau Firebase Emulator Suite:

```bash
# Install Firebase Emulator (opsional tapi recommended)
npm install -g firebase-tools
firebase init emulators
firebase emulators:start
```

### 2. Jalankan Semua Integration Tests

```bash
# Android
flutter test integration_test

# iOS
flutter test integration_test --device-id=<ios-device-id>
```

### 3. Jalankan Test Spesifik

```bash
# Auth Flow Test saja
flutter test integration_test/auth_flow_test.dart

# Offline Sync Test saja
flutter test integration_test/offline_sync_test.dart
```

### 4. Jalankan dengan Verbose Output

```bash
flutter test integration_test --verbose
```

## 📱 Testing di Device/Emulator

### Android Emulator

```bash
# List available emulators
flutter emulators

# Start emulator
flutter emulators --launch <emulator-id>

# Run test
flutter test integration_test
```

### Physical Device

```bash
# List connected devices
flutter devices

# Run test on specific device
flutter test integration_test --device-id=<device-id>
```

## 🧪 Test Coverage

### Auth Flow Test (`auth_flow_test.dart`)

**Skenario yang ditest:**

1. ✅ **Complete Auth Flow**
   - User dapat register dengan email dan password
   - Data user tersimpan di Firestore dengan benar
   - User dapat logout
   - User dapat login kembali dengan kredensial yang sama

2. ✅ **Register dengan Email Duplikat**
   - Validasi error message muncul
   - User tidak dapat register dengan email yang sudah ada

3. ✅ **Login dengan Kredensial Salah**
   - Validasi error message muncul
   - User tidak dapat login dengan kredensial yang salah

**Expected Results:**
- Semua test harus PASS
- Tidak ada memory leak
- Firebase Auth state konsisten
- Firestore data sesuai dengan input

---

### Offline Sync Test (`offline_sync_test.dart`)

**Skenario yang ditest:**

1. ✅ **Complete Offline Sync Flow**
   - App berfungsi saat offline
   - Data input tersimpan di Hive cache
   - Data masuk ke sync queue
   - Saat online, data otomatis sync ke Firestore
   - Data di Firestore sesuai dengan input

2. ✅ **Multiple Offline Operations**
   - Beberapa operasi offline dapat di-queue
   - Semua operasi ter-sync saat online
   - Sync queue kosong setelah sync berhasil

3. ✅ **Sync Retry Mechanism**
   - Operasi yang gagal akan di-retry
   - Retry count bertambah
   - Max retry limit dihormati

**Expected Results:**
- Semua test harus PASS
- Hive cache berfungsi dengan baik
- Sync queue management bekerja
- Tidak ada data loss
- Firestore data konsisten

## 🐛 Troubleshooting

### Test Timeout

Jika test timeout, tambahkan timeout lebih lama:

```dart
testWidgets('Test name', (WidgetTester tester) async {
  // ...
}, timeout: const Timeout(Duration(minutes: 5)));
```

### Firebase Connection Error

Pastikan:
1. `google-services.json` (Android) sudah ada
2. `GoogleService-Info.plist` (iOS) sudah ada
3. Firebase project sudah enable Authentication dan Firestore
4. Internet connection aktif (kecuali untuk offline test)

### Hive Box Error

Jika ada error "Box already open":

```bash
# Clear Hive boxes
flutter clean
flutter pub get
```

### Emulator Slow

Gunakan emulator dengan spesifikasi lebih tinggi atau physical device:

```bash
# Create emulator dengan RAM lebih besar
flutter emulators --create --name test_device
```

## 📊 Test Reports

Untuk generate test report:

```bash
# Install coverage tool
flutter pub global activate coverage

# Run test dengan coverage
flutter test integration_test --coverage

# Generate HTML report
genhtml coverage/lcov.info -o coverage/html

# Open report
open coverage/html/index.html
```

## ⚠️ Important Notes

### 1. Test Data Cleanup

Semua test sudah include cleanup di `tearDownAll()`. Test data akan otomatis dihapus setelah test selesai.

### 2. Firebase Quota

Integration test akan membuat real Firebase operations. Perhatikan quota:
- Authentication: 50 operations/second
- Firestore: 10,000 reads/day (free tier)

### 3. Test Isolation

Setiap test menggunakan email unik dengan timestamp untuk menghindari konflik:
```dart
final testEmail = 'test_${DateTime.now().millisecondsSinceEpoch}@growmon.test';
```

### 4. Offline Simulation

Untuk simulasi offline yang lebih real, gunakan:
- Android: `adb shell svc wifi disable`
- iOS: Settings → Airplane Mode
- Atau mock `ConnectivityService`

## 🔄 CI/CD Integration

Untuk menjalankan di CI/CD pipeline (GitHub Actions, GitLab CI, dll):

```yaml
# .github/workflows/integration_test.yml
name: Integration Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test integration_test
```

## 📝 Best Practices

1. **Selalu jalankan test sebelum commit**
2. **Update test saat ada perubahan fitur**
3. **Gunakan descriptive test names**
4. **Add comments untuk complex test logic**
5. **Keep test data minimal**
6. **Clean up test data properly**

## 🎯 Sprint 6 Checklist

- [x] Integration test auth flow (register → login → logout)
- [x] Integration test offline sync
- [x] Test validation untuk error cases
- [x] Test cleanup dan isolation
- [x] Documentation lengkap

## 📞 Support

Jika ada masalah dengan integration test:
1. Cek Firebase Console untuk error logs
2. Cek Flutter logs: `flutter logs`
3. Cek Firestore rules
4. Contact Dev A team

---

**Last Updated:** Sprint 6 - Minggu 6
**Maintained by:** Dev A Team
