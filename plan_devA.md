# 📋 PLAN DEV A — Backend, Logic & Infrastruktur
### Aplikasi Pemantauan Tumbuh Kembang Anak

> **Bacaan wajib sebelum mulai:** `design.md` → bagian Database Schema & Arsitektur Performa
> **Koordinasi:** Setiap selesai membuat service/provider, catat di tabel **Kontrak API** di bawah
> **Stack:** Flutter · Firebase (Auth, Firestore, FCM, Remote Config) · Hive · Riverpod

---

## 🔗 Kontrak API untuk Dev B
> Dev B **tidak boleh** menyentuh Firestore/Firebase langsung. Semua akses melalui provider di bawah ini.
> Update tabel ini setiap kali provider baru siap dipakai.

| Provider / Fungsi | Status | Keterangan untuk Dev B |
|---|---|---|
| `authStateProvider` | ✅ Siap | Stream login/logout state |
| `currentUserProvider` | ✅ Siap | Data profil user yang login |
| `childrenProvider` | ✅ Siap | List anak dari akun aktif |
| `selectedChildProvider` | ✅ Siap | StateProvider anak yang dipilih |
| `latestGrowthProvider(childId)` | ✅ Siap | Data pengukuran terakhir |
| `growthHistoryProvider(childId)` | ✅ Siap | Riwayat semua pengukuran |
| `kpspQuestionsProvider(ageMonths)` | ✅ Siap | List pertanyaan KPSP sesuai usia |
| `kpspResultProvider(childId)` | ✅ Siap | Hasil KPSP terakhir |
| `recommendationProvider(childId)` | ✅ Siap | Rekomendasi gizi + stimulasi |
| `normalRangeProvider(ageMonths, gender)` | ✅ Siap | Rentang BB/TB/LK normal |
| `adminStatsProvider` | ✅ Siap | Statistik untuk admin |
| `adminChildrenListProvider` | ✅ Siap | Semua data anak (admin only) + paginasi + export |

**Cara update status:** Ganti ⬜ ke ✅ Siap atau 🔧 On Progress

---

## 📅 Sprint Plan Dev A

| Sprint | Tugas | Target Selesai |
|---|---|---|
| Sprint 1 | Setup Firebase, Auth backend, struktur folder | Minggu 1 |
| Sprint 2 | Firestore schema, data ortu & anak, Z-Score engine | Minggu 2 |
| Sprint 3 | KPSP engine, Rekomendasi engine, Offline/Cache | Minggu 3 |
| Sprint 4 | Push notification, Sync engine, Rate limiter | Minggu 4 |
| Sprint 5 | Admin backend, Version control client | Minggu 5 |
| Sprint 6 | Testing, bug fix, deploy prod | Minggu 6 |

---

## ✅ Sprint 1 — Setup & Autentikasi

### 🔧 Setup Project & Firebase

- [ ] Inisialisasi Flutter project dengan struktur clean architecture
  ```
  lib/
  ├── core/          ← shared utils, theme, constants
  ├── features/      ← per-feature folder
  └── shared/        ← widgets & models
  ```
- [ ] Tambah semua dependency ke `pubspec.yaml` (lihat bagian Dependencies)
- [ ] Setup `firebase_options.dart` via `flutterfire configure`
- [ ] Buat file `.env` untuk dev/prod (gunakan `flutter_dotenv`)
- [ ] Setup Git branching: `main` → `develop` → `feature/A-*`
- [ ] Setup GitHub Actions: lint + build APK otomatis saat push ke develop
- [ ] Aktifkan Firebase: **Authentication**, **Firestore**, **FCM**, **Remote Config**, **Crashlytics**

### 🔐 Autentikasi (Firebase Auth)

- [ ] Register dengan email + password
  - Simpan nomor HP ke Firestore setelah register berhasil
  - Validasi format: email valid, HP format `08xxxxxxxxxx`
- [ ] Login dengan email **atau** nomor HP
  - Nomor HP: query Firestore untuk temukan email terkait → login dengan email
- [ ] Reset password via Firebase `sendPasswordResetEmail()`
- [ ] Auto-login: cek `FirebaseAuth.instance.currentUser` saat app launch
- [ ] Logout + clear semua cache Hive lokal
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `authStateProvider` → `StreamProvider<User?>`
  - [ ] Fungsi `register()`, `login()`, `logout()`, `resetPassword()`

---

## ✅ Sprint 2 — Data Anak & Z-Score Engine

### 👩 Firestore — Data Orang Tua & Anak

Struktur koleksi Firestore (lihat `design.md` → Database Schema):
```
users/{uid}/                    ← profil ortu
children/{childId}/             ← data anak
  growthRecords/{recordId}/     ← riwayat pengukuran
  kpspResults/{resultId}/       ← riwayat KPSP
```

- [ ] CRUD profil orang tua (3 tahap form)
  - Simpan bertahap: setiap tahap langsung save ke Firestore
  - Field: nama, umur, suku, pendidikan, pekerjaan, penghasilan, alamat, kota, provinsi
- [ ] CRUD data anak
  - Field: nama, tanggal_lahir, jenis_kelamin, tempat_lahir, jenis_persalinan, imunisasi[]
  - Multi-anak: satu user bisa punya banyak dokumen di `children/`
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `currentUserProvider` → data profil ortu lengkap
  - [ ] `childrenProvider` → list semua anak
  - [ ] `selectedChildProvider` → StateProvider anak aktif

### 📊 Engine Z-Score WHO

> Data referensi sudah ada di `assets/data.json`

- [ ] Load dan parse `data.json` saat app init → simpan ke Hive (cache permanen)
- [ ] Fungsi kalkulasi Z-Score:
  ```dart
  // Rumus: zScore = (nilai - L_median) / SD
  // Gunakan interpolasi linear antar usia jika perlu
  double calculateZScore({
    required String indicator,  // 'wfa', 'lhfa', 'wfl', 'hcfa'
    required String gender,     // 'L' atau 'P'
    required int ageMonths,
    required double value,
  })
  ```
- [ ] Fungsi interpretasi status gizi dari Z-Score:
  ```
  BB/U : < -3 = Gizi Buruk | -3 s/d -2 = Gizi Kurang | -2 s/d +1 = Baik | > +1 = Lebih
  TB/U : < -3 = Sangat Pendek | -3 s/d -2 = Pendek | > -2 = Normal
  BB/TB: < -3 = Sangat Kurus | -3 s/d -2 = Kurus | -2 s/d +1 = Baik | > +2 = Gemuk
  ```
- [ ] Fungsi rentang normal per usia & jenis kelamin (untuk card referensi di form input)
- [ ] Simpan hasil pengukuran + Z-Score ke Firestore + Hive
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `latestGrowthProvider(childId)`
  - [ ] `growthHistoryProvider(childId)`
  - [ ] `normalRangeProvider(ageMonths, gender)`

---

## ✅ Sprint 3 — KPSP, Rekomendasi & Offline

### 🧠 Engine KPSP

> Pertanyaan KPSP per kelompok usia sudah ada di `data.json`

- [ ] Fungsi load pertanyaan KPSP berdasarkan usia anak:
  - Kelompok usia: 6, 9, 12, 15, 18, 21, 24 bulan
  - Jika usia tidak tepat (misal 13 bulan) → ambil kelompok terdekat ke bawah (12)
- [ ] Logika scoring: hitung jumlah jawaban "Ya"
- [ ] Interpretasi hasil:
  ```
  Skor 9-10 : Sesuai perkembangan ✅
  Skor 7-8  : Meragukan ⚠️ (ulangi 2 minggu lagi)
  Skor ≤ 6  : Kemungkinan Penyimpangan ❌ (rujuk ke dokter)
  ```
- [ ] Simpan hasil KPSP ke Firestore + Hive
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `kpspQuestionsProvider(ageMonths)`
  - [ ] `kpspResultProvider(childId)` → hasil terakhir + riwayat

### 💡 Engine Rekomendasi

- [ ] Buat `recommendations_data.dart` berdasarkan referensi Buku KIA:
  - Rekomendasi gizi per usia (6, 9, 12, 15, 18, 21, 24 bulan) + per status gizi
  - Rekomendasi stimulasi per usia + per hasil KPSP
- [ ] Fungsi generate rekomendasi gabungan:
  ```dart
  RecommendationResult generateRecommendation({
    required String nutritionalStatus,
    required String kpspInterpretation,
    required int ageMonths,
  })
  ```
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `recommendationProvider(childId)`

### ⚡ Offline Mode + Cache

- [ ] Setup Hive boxes:
  ```dart
  Hive.openBox('who_data')         // TTL: permanen (data statis)
  Hive.openBox('kpsp_data')        // TTL: permanen
  Hive.openBox('children_cache')   // TTL: 1 jam
  Hive.openBox('growth_cache')     // TTL: 1 jam
  Hive.openBox('sync_queue')       // Antrian operasi offline
  ```
- [ ] `CacheService` — wrapper Hive dengan TTL:
  ```dart
  Future<void> set(String key, dynamic data, {Duration? ttl})
  Future<T?> get<T>(String key)
  bool isExpired(String key)
  ```
- [ ] `SyncEngine` — queue + retry saat koneksi kembali:
  ```dart
  Future<void> enqueue(SyncOperation op)
  Future<void> processQueue()   // Dipanggil saat online
  ```
- [ ] `ConnectivityService` — stream status koneksi:
  ```dart
  Stream<bool> get isOnline   // Dev B subscribe untuk tampilkan banner
  ```
- [ ] Semua repository: **offline-first** — baca cache dulu, network sebagai fallback

---

## ✅ Sprint 4 — Notifikasi & Rate Limiter

### 🔔 Push Notification (FCM)

- [ ] Setup FCM + request permission saat onboarding selesai
- [ ] Simpan FCM token ke Firestore: `users/{uid}/fcmToken`
- [ ] **Firebase Cloud Functions** (atau Scheduled Functions) untuk trigger notif:
  - [ ] Pengingat pengukuran bulanan (cek usia anak setiap bulan)
  - [ ] Pengingat imunisasi berdasarkan jadwal dari data anak
  - [ ] Pengingat KPSP saat anak mencapai milestone usia (6,9,12,15,18,21,24 bln)
- [ ] Handler notifikasi saat app foreground, background, terminated
- [ ] Notifikasi lokal (`flutter_local_notifications`) untuk reminder in-app

### 🛡️ Rate Limiter

- [ ] Implementasi `RateLimiter` berbasis timestamp lokal:
  ```dart
  class RateLimiter {
    // Max 10 request ke Firestore per menit per operasi
    bool allow(String operationKey);
    Duration timeUntilNextAllowed(String operationKey);
  }
  ```
- [ ] Terapkan di semua repository sebelum call Firestore
- [ ] Jika rate limit tercapai: tampilkan pesan friendly ke user via `ref.notifier`

---

## ✅ Sprint 5 — Admin & Version Control

### 👨‍💼 Backend Dashboard Admin

- [ ] Firestore Security Rules: admin hanya bisa akses jika `role == 'admin'`
  - Akun admin: Sukaisi, Zuraidah, Alfrianne (set manual via Firebase Console)
- [ ] Query agregasi untuk statistik:
  ```dart
  // Hitung dari Firestore: total anak, gizi baik/kurang/buruk
  // Gunakan Firestore aggregation query (count)
  ```
- [ ] Query semua data anak dengan filter + search (nama anak / nama ibu)
- [ ] Paginasi: gunakan Firestore `startAfterDocument()` (20 data per halaman)
- [ ] Fungsi export:
  - [ ] Export PDF: `pdf` package, format tabel rapi
  - [ ] Export Excel: `excel` package, sheet terstruktur
- [ ] **Provider yang harus siap sprint ini:**
  - [ ] `adminStatsProvider`
  - [ ] `adminChildrenListProvider` (dengan filter & paginasi)

### 🛡️ Version Control Sisi Client

- [ ] Setup **Firebase Remote Config** dengan key:
  - `min_version_android` → string versi minimum (misal: `"1.2.0"`)
  - `latest_version` → versi terbaru
  - `force_update_message` → pesan dialog update
- [ ] Fungsi cek versi saat app launch:
  ```dart
  Future<void> checkAppVersion() async {
    // 1. Fetch Remote Config
    // 2. Bandingkan dengan PackageInfo.version
    // 3. Jika di bawah min_version → show force update dialog (tidak bisa dismiss)
    // 4. Jika ada versi baru → show optional update dialog
  }
  ```
- [ ] In-app update menggunakan `in_app_update` package (Play Store update flow)

---

## ✅ Sprint 6 — Testing & Deploy

### 🧪 Testing

- [ ] Unit test `ZScoreCalculator` — validasi dengan 20+ sampel data WHO
- [ ] Unit test `KpspEngine` — semua skenario skor
- [ ] Unit test `RecommendationEngine`
- [ ] Unit test `CacheService` TTL logic
- [ ] Unit test `RateLimiter`
- [ ] Integration test: auth flow (register → login → logout)
- [ ] Integration test: offline → input data → online → sync berhasil
- [ ] Test di Android 8.0+ (API 26), 10, 12, 14

### 🚀 Deploy

- [ ] Setup Firestore Security Rules production
- [ ] Setup Firebase Indexes untuk query yang dipakai
- [ ] Enable Firebase Crashlytics
- [ ] Enable Firebase Performance Monitoring
- [ ] Build release APK + App Bundle (`.aab`)
- [ ] Submit ke Play Store (Dev B handle assets, Dev A handle signing)

---

## 📦 Dependencies Dev A (tambahkan ke pubspec.yaml)

```yaml
# Firebase
firebase_core: ^2.27.0
firebase_auth: ^4.17.8
cloud_firestore: ^4.15.8
firebase_messaging: ^14.7.19
firebase_remote_config: ^4.3.15
firebase_crashlytics: ^3.4.18

# Local & Offline
hive_flutter: ^1.1.0
hive: ^2.2.3
build_runner: ^2.4.9          # Untuk hive generator
hive_generator: ^2.0.1

# State Management
flutter_riverpod: ^2.5.1
riverpod_annotation: ^2.3.5

# Networking & Performance
connectivity_plus: ^6.0.3
workmanager: ^0.5.2            # Background sync

# Notification
flutter_local_notifications: ^17.0.0

# Utilities
in_app_update: ^4.2.3
package_info_plus: ^5.0.1
flutter_dotenv: ^5.1.0
intl: ^0.19.0

# Export
pdf: ^3.10.8
excel: ^4.0.2

# Routing (shared dengan Dev B)
go_router: ^13.2.0
```

---

## 🌿 Git Workflow Dev A

```bash
# Mulai fitur baru
git checkout develop
git pull origin develop
git checkout -b feature/A-nama-fitur

# Selesai, minta review Dev B
git push origin feature/A-nama-fitur
# Buat Pull Request → develop

# Branch naming:
feature/A-firebase-setup
feature/A-auth
feature/A-zscore-engine
feature/A-kpsp-engine
feature/A-offline-sync
feature/A-push-notification
feature/A-admin-backend
feature/A-version-control
```

---

## ⚠️ Aturan Wajib Dev A

1. **Jangan pernah** hardcode UID, email, atau data sensitif di kode
2. Setiap fungsi async **wajib** ada try-catch + error handling
3. Setiap provider **wajib** ada loading state & error state
4. Semua Firestore write **wajib** melalui antrian sync jika offline
5. Update tabel **Kontrak API** di atas setiap kali provider baru siap
6. Beri tahu Dev B via chat jika ada perubahan struktur data model
