# Google Sign-In Setup Guide

## ✅ Implementasi Selesai

### Perubahan Kode
1. **Dependencies** (`pubspec.yaml`):
   - `google_sign_in: ^6.2.2`

2. **Service Layer** (`lib/core/auth/social_auth_service.dart`):
   - Google Sign-In dengan foto profil berkualitas tinggi
   - Error handling

3. **Repository Layer** (`lib/features/auth/data/auth_repository_impl.dart`):
   - `signInWithGoogle()` - Membuat/update profil Firestore dengan foto
   - Menyimpan `photo_url` dan `auth_provider: 'google'`

4. **Provider Layer** (`lib/features/auth/presentation/providers/auth_provider.dart`):
   - `signInWithGoogle()` method

5. **UI Layer**:
   - **Login Screen**: Tombol "Masuk dengan Google" (full width)
   - **Register Screen**: Tombol "Daftar dengan Google" (full width)
   - **Profile Screen**: Menampilkan foto profil dari `photo_url`

6. **Data Model** (`lib/shared/models/parent_model.dart`):
   - Field `photoUrl` ditambahkan
   - Field `authProvider` ditambahkan
   - Method serialisasi diupdate

7. **Schema** (`lib/core/firebase/firestore_schema.dart`):
   - Konstanta `fPhotoUrl` ditambahkan
   - Konstanta `fAuthProvider` ditambahkan

---

## 🔧 Konfigurasi yang Diperlukan

### 1. Firebase Console - Google Sign-In

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project: **growmon_app**
3. Navigasi ke **Authentication** → **Sign-in method**
4. Enable provider **Google**
5. Tambahkan support email (email Anda)
6. Klik **Save**

### 2. Android Configuration - Google Sign-In

#### A. Dapatkan SHA-1 Certificate Fingerprint

```bash
cd android
./gradlew signingReport
```

Copy SHA-1 fingerprint dari output (biasanya ada di bagian "debug" variant).

#### B. Tambahkan SHA-1 ke Firebase

1. Di Firebase Console:
   - Buka **Project Settings** → **Your apps**
   - Pilih aplikasi Android Anda
   - Klik **Add fingerprint**
   - Paste SHA-1 fingerprint
   - Klik **Save**

#### C. Download google-services.json Terbaru

1. Di Firebase Console → **Project Settings** → **Your apps**
2. Klik icon download untuk `google-services.json`
3. Replace file `android/app/google-services.json` dengan file baru

---

## 🧪 Testing

### Test Google Sign-In:

1. Jalankan aplikasi:
   ```bash
   flutter run
   ```

2. Buka Login atau Register screen

3. Tap tombol **"Masuk dengan Google"** atau **"Daftar dengan Google"**

4. Pilih akun Google

5. Verifikasi:
   - User berhasil login
   - Foto profil muncul di Profile screen
   - Dokumen Firestore memiliki field `photo_url` dan `auth_provider: 'google'`

---

## 🐛 Troubleshooting

### Error: PlatformException(sign_in_failed)
- **Penyebab**: SHA-1 fingerprint belum ditambahkan ke Firebase
- **Solusi**:
  1. Jalankan `./gradlew signingReport` di folder `android`
  2. Copy SHA-1 fingerprint
  3. Tambahkan ke Firebase Console
  4. Download `google-services.json` terbaru
  5. Clean dan rebuild: `flutter clean && flutter pub get`

### Error: 10 (Developer Error)
- **Penyebab**: SHA-1 fingerprint tidak cocok
- **Solusi**:
  1. Jalankan ulang `./gradlew signingReport`
  2. Update SHA-1 di Firebase Console
  3. Download `google-services.json` terbaru

### Foto Profil Tidak Muncul
- **Penyebab**: 
  - Dokumen Firestore tidak memiliki field `photo_url`
  - Koneksi internet bermasalah
  - URL foto tidak valid
- **Solusi**:
  1. Cek dokumen Firestore apakah ada field `photo_url`
  2. Cek koneksi internet
  3. Buka URL foto di browser untuk validasi
  4. Cek error logs di console

### Google Sign-In Tidak Muncul
- **Penyebab**: Package belum terinstall
- **Solusi**:
  ```bash
  flutter pub get
  flutter clean
  flutter run
  ```

---

## 📝 Firestore Security Rules

Update `firestore.rules` untuk mengizinkan user social auth membuat profil:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
      allow delete: if request.auth != null && request.auth.uid == userId;
    }
    
    match /children/{childId} {
      allow read, write: if request.auth != null && 
                            request.auth.uid == resource.data.parent_uid;
      allow create: if request.auth != null;
    }
    
    match /growth_records/{recordId} {
      allow read, write: if request.auth != null;
    }
    
    match /kpsp_results/{resultId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## ✨ Fitur yang Diimplementasikan

1. **Google Sign-In**:
   - One-tap login dengan akun Google
   - Mengambil foto profil berkualitas tinggi (200x200)
   - Membuat profil Firestore otomatis
   - Menyimpan `auth_provider: 'google'`

2. **Tampilan Foto Profil**:
   - Menampilkan foto profil di Profile screen
   - Fallback ke icon default jika foto tidak tersedia
   - Error handling untuk masalah jaringan

3. **Integrasi Seamless**:
   - Bekerja di Login dan Register screen
   - User experience sama dengan email/password auth
   - Navigasi otomatis setelah login berhasil

---

## 🎯 Langkah Selanjutnya

1. ✅ Konfigurasi Firebase Console (enable Google provider)
2. ✅ Tambahkan SHA-1 fingerprint ke Firebase
3. ✅ Download `google-services.json` terbaru
4. ✅ Test Google Sign-In
5. ✅ Deploy ke production

---

## 📚 Referensi

- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Google Sign-In for Android](https://developers.google.com/identity/sign-in/android/start-integrating)
