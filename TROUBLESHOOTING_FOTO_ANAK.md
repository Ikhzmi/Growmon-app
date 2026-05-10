# Troubleshooting: Foto Profil Anak Tidak Muncul

## Masalah
Foto profil anak hanya menampilkan huruf inisial (avatar fallback) bukan foto yang diupload.

## Penyebab Umum

### 1. **Foto Tidak Diupload Saat Membuat Data Anak**
Foto profil bersifat **opsional** saat membuat data anak. Jika user tidak memilih foto, maka akan menampilkan avatar fallback dengan inisial nama.

**Solusi:**
- Edit data anak dan upload foto baru
- Atau buat data anak baru dengan foto

### 2. **Foto Gagal Diupload ke Firebase Storage**
Upload foto bisa gagal karena:
- Koneksi internet tidak stabil
- File terlalu besar
- Permission Firebase Storage tidak dikonfigurasi dengan benar

**Solusi:**
- Cek koneksi internet
- Pastikan Firebase Storage rules mengizinkan upload:
  ```
  rules_version = '2';
  service firebase.storage {
    match /b/{bucket}/o {
      match /children_photos/{parentUid}/{fileName} {
        allow read: if request.auth != null;
        allow write: if request.auth != null && request.auth.uid == parentUid;
      }
    }
  }
  ```

### 3. **URL Foto Tidak Tersimpan ke Firestore**
Meskipun foto berhasil diupload ke Storage, URL-nya mungkin tidak tersimpan ke Firestore.

**Cara Cek:**
1. Buka Firebase Console → Firestore Database
2. Navigasi ke: `users/{parentUid}/children/{childId}`
3. Cek apakah field `photo_url` ada dan berisi URL yang valid

### 4. **Foto Gagal Load dari URL**
Foto sudah tersimpan tapi gagal load karena:
- URL tidak valid atau expired
- Koneksi internet lambat
- CORS issue (untuk web)

## Debug Logging

Saya sudah menambahkan debug logging untuk membantu troubleshooting:

### Saat Upload Foto (Child Form):
```
✅ Photo uploaded successfully!
📸 Photo URL: https://firebasestorage.googleapis.com/...
```
atau
```
❌ Photo upload failed: [error message]
```
atau
```
ℹ️ No photo selected, skipping upload
```

### Saat Membaca Data Anak (Firestore):
```
📖 Reading child from Firestore: [childId]
   Name: [nama anak]
   PhotoURL: [url atau null]
```

### Saat Load Foto di Dashboard:
```
Error loading child photo: [error message]
Photo URL: [url]
```

## Cara Melihat Debug Log

### Android Studio / VS Code:
1. Buka tab **Debug Console** atau **Run**
2. Filter log dengan kata kunci: `Photo`, `uploaded`, `PhotoURL`

### Command Line:
```bash
flutter run --verbose
```

## Langkah Troubleshooting

### Step 1: Cek Apakah Foto Diupload
1. Jalankan aplikasi dengan debug mode
2. Buat data anak baru dengan foto
3. Lihat log console, cari:
   - `✅ Photo uploaded successfully!`
   - `📸 Photo URL: ...`

**Jika muncul `❌ Photo upload failed`:**
- Cek koneksi internet
- Cek Firebase Storage rules
- Cek ukuran file foto (max 10MB recommended)

**Jika muncul `ℹ️ No photo selected`:**
- User tidak memilih foto (opsional)

### Step 2: Cek Apakah URL Tersimpan di Firestore
1. Lihat log console saat membuka dashboard
2. Cari: `📖 Reading child from Firestore`
3. Cek nilai `PhotoURL:`

**Jika PhotoURL: null:**
- Foto tidak diupload atau gagal upload
- Coba edit data anak dan upload foto baru

**Jika PhotoURL: [url valid]:**
- URL tersimpan dengan benar
- Lanjut ke Step 3

### Step 3: Cek Apakah Foto Bisa Load
1. Lihat log console saat dashboard menampilkan foto
2. Cari: `Error loading child photo:`

**Jika ada error:**
- Copy URL dari log
- Buka URL di browser untuk test apakah bisa diakses
- Jika tidak bisa diakses, cek Firebase Storage rules

**Jika tidak ada error tapi foto tidak muncul:**
- Cek koneksi internet
- Restart aplikasi
- Clear cache: `flutter clean && flutter pub get`

## Solusi Cepat

### Untuk Data Anak yang Sudah Ada (Tanpa Foto):
1. Buka dashboard
2. Tap tombol **Edit** (ikon pensil) pada card anak
3. Tap area foto untuk upload foto baru
4. Simpan perubahan

### Untuk Membuat Data Anak Baru:
1. Pastikan koneksi internet stabil
2. Saat di form anak, tap area foto
3. Pilih foto dari galeri atau kamera
4. Tunggu hingga foto muncul di preview
5. Simpan data anak

## Fitur yang Sudah Diimplementasi

✅ Upload foto ke Firebase Storage  
✅ Simpan URL foto ke Firestore  
✅ Tampilkan foto di dashboard  
✅ Loading indicator saat foto sedang load  
✅ Error handling dengan fallback avatar  
✅ Debug logging untuk troubleshooting  
✅ Foto bersifat opsional (tidak wajib)  

## Catatan Penting

1. **Foto bersifat opsional** - User bisa skip foto saat membuat data anak
2. **Avatar fallback** - Jika tidak ada foto, akan menampilkan inisial nama dengan background warna
3. **Format foto** - Disimpan sebagai JPEG di Firebase Storage
4. **Path storage** - `children_photos/{parentUid}/{timestamp}.jpg`
5. **Field Firestore** - `photo_url` (string)

## Jika Masalah Masih Berlanjut

1. Cek Firebase Console:
   - Storage: Apakah file foto ada?
   - Firestore: Apakah field `photo_url` ada dan valid?
   - Rules: Apakah read/write diizinkan?

2. Test dengan foto berbeda:
   - Ukuran lebih kecil (< 1MB)
   - Format JPG/PNG
   - Dari galeri bukan kamera

3. Clear app data dan coba lagi:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

4. Cek log lengkap untuk error message spesifik
