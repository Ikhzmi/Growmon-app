# Fix Google Sign-In DEVELOPER_ERROR

Error yang muncul:
```
W/GoogleApiManager: Not showing notification since connectionResult is not user-facing: 
ConnectionResult{statusCode=DEVELOPER_ERROR, resolution=null, message=null}
```

## Penyebab
Error `DEVELOPER_ERROR` terjadi karena:
1. SHA-1 fingerprint tidak cocok dengan yang terdaftar di Firebase Console
2. OAuth 2.0 Client ID tidak dikonfigurasi dengan benar
3. `google-services.json` tidak up-to-date

## Solusi

### 1. Dapatkan SHA-1 Fingerprint

**Untuk Debug Build:**
```bash
cd android
./gradlew signingReport
```

Atau gunakan keytool:
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

**Untuk Release Build:**
```bash
keytool -list -v -keystore /path/to/your/release.keystore -alias your-alias
```

Copy SHA-1 fingerprint yang muncul (format: `XX:XX:XX:...`)

### 2. Tambahkan SHA-1 ke Firebase Console

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **growmon-app**
3. Klik ⚙️ (Settings) → **Project settings**
4. Scroll ke bawah ke bagian **Your apps**
5. Pilih aplikasi Android (`com.growmon.app`)
6. Klik **Add fingerprint**
7. Paste SHA-1 fingerprint yang sudah di-copy
8. Klik **Save**

**PENTING:** Tambahkan SHA-1 untuk:
- Debug keystore (untuk development)
- Release keystore (untuk production)
- Setiap device/emulator yang berbeda mungkin perlu SHA-1 sendiri

### 3. Download google-services.json Terbaru

1. Masih di Firebase Console → Project settings
2. Scroll ke aplikasi Android
3. Klik **Download google-services.json**
4. Replace file di: `android/app/google-services.json`

### 4. Verifikasi OAuth 2.0 Client

1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Pilih project **growmon-app**
3. Menu: **APIs & Services** → **Credentials**
4. Pastikan ada **OAuth 2.0 Client ID** dengan tipe **Android**
5. Verifikasi:
   - Package name: `com.growmon.app`
   - SHA-1 fingerprint: sama dengan yang di Firebase

Jika belum ada, buat baru:
- Klik **+ CREATE CREDENTIALS** → **OAuth client ID**
- Application type: **Android**
- Name: `Growmon Android Client`
- Package name: `com.growmon.app`
- SHA-1: paste fingerprint Anda
- Klik **CREATE**

### 5. Clean & Rebuild

```bash
cd android
./gradlew clean

cd ..
flutter clean
flutter pub get
flutter run
```

### 6. Testing

1. Uninstall aplikasi dari device/emulator
2. Install ulang dengan `flutter run`
3. Coba login dengan Google
4. Seharusnya muncul account picker tanpa error

## Troubleshooting

### Error masih muncul setelah menambahkan SHA-1?
- Tunggu 5-10 menit untuk propagasi konfigurasi
- Pastikan `google-services.json` sudah di-download ulang
- Uninstall dan install ulang aplikasi

### Tidak bisa mendapatkan SHA-1?
```bash
# Pastikan Java SDK terinstall
java -version

# Pastikan Android SDK terinstall
echo $ANDROID_HOME

# Coba dengan path lengkap
keytool -list -v -keystore C:\Users\YourName\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### Multiple SHA-1 fingerprints?
Tambahkan semua SHA-1 yang berbeda:
- Development machine
- CI/CD server
- Team members' machines
- Release keystore

## Verifikasi Konfigurasi

Setelah setup, verifikasi file-file berikut:

**android/app/google-services.json:**
```json
{
  "project_info": {
    "project_id": "growmon-app",
    ...
  },
  "client": [
    {
      "client_info": {
        "android_client_info": {
          "package_name": "com.growmon.app"
        }
      },
      "oauth_client": [
        {
          "client_id": "YOUR_CLIENT_ID.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.growmon.app",
            "certificate_hash": "YOUR_SHA1_WITHOUT_COLONS"
          }
        }
      ]
    }
  ]
}
```

**pubspec.yaml:**
```yaml
dependencies:
  google_sign_in: ^6.2.2  # ✅ Sudah ada
```

## Catatan Penting

1. **Jangan commit** `google-services.json` ke public repository (sudah ada di `.gitignore`)
2. **Backup** release keystore Anda dengan aman
3. **Dokumentasikan** SHA-1 fingerprint untuk release keystore
4. Untuk production, gunakan **release keystore** yang sama setiap kali build

## Status Saat Ini

- ✅ Google Sign-In package installed
- ✅ SocialAuthService implemented
- ✅ Account picker enabled (signOut before signIn)
- ⚠️ SHA-1 fingerprint perlu ditambahkan ke Firebase Console
- ⚠️ google-services.json perlu di-update

Setelah mengikuti langkah-langkah di atas, Google Sign-In akan berfungsi tanpa error!
