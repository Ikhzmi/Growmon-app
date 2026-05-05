# Troubleshooting: APK Tidak Bisa Dibuka

## Masalah yang Ditemukan dan Diperbaiki

### 1. ❌ Firebase Crashlytics Plugin Tidak Terdaftar
**Masalah:** Firebase Crashlytics dependency ada di `build.gradle.kts` tapi plugin tidak ditambahkan.

**Solusi:**
- Tambahkan plugin di `android/settings.gradle.kts`:
  ```kotlin
  id("com.google.firebase.crashlytics") version "3.0.2" apply false
  ```
- Tambahkan plugin di `android/app/build.gradle.kts`:
  ```kotlin
  id("com.google.firebase.crashlytics")
  ```

### 2. ❌ minSdk Tidak Eksplisit
**Masalah:** `minSdk = flutter.minSdkVersion` bisa menyebabkan kompatibilitas issue.

**Solusi:**
- Set minSdk eksplisit ke 24 (Android 7.0) untuk kompatibilitas luas:
  ```kotlin
  minSdk = 24
  ```

### 3. ❌ Label Aplikasi Tidak User-Friendly
**Masalah:** Label aplikasi masih `growmon_app` (nama package).

**Solusi:**
- Update di `AndroidManifest.xml`:
  ```xml
  android:label="Growmon"
  ```

### 4. ❌ Proguard Rules Tidak Ada
**Masalah:** Firebase classes bisa ter-obfuscate saat release build.

**Solusi:**
- Buat file `android/app/proguard-rules.pro` dengan rules untuk Firebase
- Tambahkan proguard config di build.gradle.kts

## Cara Test APK

### Opsi 1: Install ke Device Fisik
```bash
# Hubungkan device via USB dengan USB Debugging enabled
adb devices
flutter install
```

### Opsi 2: Install ke Emulator
```bash
# Start emulator terlebih dahulu
flutter emulators --launch <emulator_name>
flutter install
```

### Opsi 3: Manual Install
```bash
# Copy APK ke device dan install manual
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Melihat Error Log

Jika APK crash saat dibuka:

```bash
# Clear logcat
adb logcat -c

# Install dan jalankan app
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.growmon.app/.MainActivity

# Lihat crash log
adb logcat | grep -i "flutter\|crash\|exception\|error"
```

## Kemungkinan Penyebab Crash Lainnya

### 1. Firebase Configuration Missing
- Pastikan `google-services.json` ada di `android/app/`
- Pastikan package name di Firebase Console sama dengan `com.growmon.app`

### 2. Permissions Issue
- Cek apakah semua permissions di AndroidManifest sudah benar
- Untuk Android 13+, beberapa permissions perlu runtime request

### 3. MultiDex Issue
- Sudah ditambahkan `multiDexEnabled = true`
- Dependency `androidx.multidex:multidex:2.0.1` sudah ada

### 4. Native Library Issue
- Cek apakah ada native libraries yang missing
- Pastikan NDK version compatible

## Build Commands

### Debug Build (Lebih Cepat, Untuk Testing)
```bash
flutter build apk --debug
```

### Release Build (Optimized, Untuk Production)
```bash
flutter build apk --release
```

### Split APK per ABI (Ukuran Lebih Kecil)
```bash
flutter build apk --split-per-abi
```

## Checklist Sebelum Deploy

- [ ] APK bisa dibuka tanpa crash
- [ ] Firebase services berfungsi (Auth, Firestore, Storage)
- [ ] Notifications berfungsi
- [ ] Image picker berfungsi
- [ ] Permissions di-grant dengan benar
- [ ] Tidak ada memory leaks
- [ ] Performance acceptable di low-end devices
- [ ] Signing config untuk production sudah disetup

## Next Steps

1. **Tunggu build release selesai**
2. **Test APK di device/emulator**
3. **Jika masih crash, ambil logcat untuk analisis lebih lanjut**
4. **Setup proper signing config untuk production release**
