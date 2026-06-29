# 👶 Growmon — Aplikasi Pemantauan Tumbuh Kembang Anak

> Aplikasi mobile untuk memantau pertumbuhan dan perkembangan anak usia **0–24 bulan** berdasarkan **Standar Antropometri WHO**, **KPSP (Kuesioner Pra Skrining Perkembangan)**, serta panduan **MPASI & Gizi Buku KIA / Kemenkes 2024**.

[![Flutter](https://img.shields.io/badge/Flutter-3.7%2B-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.7.2%2B-0175C2.svg)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Backend-orange.svg)](https://firebase.google.com/)

---

## 📋 Tentang Aplikasi

Growmon membantu orang tua dan tenaga kesehatan memantau status gizi serta perkembangan anak. Aplikasi menghitung **Z-Score** dari pengukuran antropometri, menjalankan **skrining KPSP**, dan memberikan **rekomendasi gizi & stimulasi** yang dipersonalisasi. Seluruh antarmuka berbahasa Indonesia.

**Fitur utama:**

- **Antropometri & Z-Score WHO** — perhitungan BB/U, TB/U (PB/U), dan BB/TB (BB/PB) dengan acuan ±3 SD.
- **KPSP** — kuesioner 10 pertanyaan per kelompok usia (6, 9, 12, 15, 18, 21, 24 bulan) lengkap dengan interpretasi.
- **Rekomendasi otomatis** — tips gizi & stimulasi berdasarkan status gizi dan hasil KPSP (acuan Buku KIA 2024 & SDIDTK).
- **Panduan MPASI** — resep dan panduan per kelompok usia (0–6, 6–8, 9–11, 12–23 bulan) dari data Kemenkes.
- **Faskes Terdekat** — pencarian fasilitas kesehatan terdekat berbasis lokasi.
- **Mode Offline & Sinkronisasi** — input tetap tersimpan tanpa internet dan disinkronkan otomatis saat kembali online.
- **Notifikasi** — pengingat dan notifikasi pertumbuhan via FCM + notifikasi lokal.
- **Dashboard Admin** — pemantauan agregat data anak untuk tenaga kesehatan (statistik gizi, KPSP, imunisasi).

---

## 🛠️ Teknologi

| Kategori | Teknologi |
|----------|-----------|
| Framework | Flutter (Dart) |
| State Management | flutter_riverpod |
| Routing | go_router |
| Backend | Firebase (Auth, Firestore, Messaging, Remote Config, Storage) |
| Lokal / Offline | Hive, shared_preferences |
| Chart | fl_chart |
| Ekspor | pdf, excel, share_plus |
| Lainnya | image_picker, permission_handler, connectivity_plus, flutter_local_notifications |

Font: **Plus Jakarta Sans**.

---

## 🚀 Memulai

### Prasyarat

- Flutter SDK 3.7+ dan Dart SDK 3.7.2+
- Android Studio / VS Code
- Akun & proyek Firebase (konfigurasi sudah ada di `lib/core/firebase/firebase_options.dart`)

### Instalasi

```bash
# Install dependencies
flutter pub get

# Generate kode Hive (model adapter)
dart run build_runner build --delete-conflicting-outputs

# Jalankan aplikasi
flutter run
```

---

## 🧱 Struktur Proyek

```
lib/
├── main.dart                 # Inisialisasi Firebase, Hive, timezone, notifikasi
├── core/
│   ├── auth/                 # Social auth (Google Sign-In)
│   ├── cache/                # Wrapper Hive (TTL) + cache keys
│   ├── constants/            # Konstanta route, role, status, lokasi
│   ├── data/                 # Data wilayah Indonesia
│   ├── errors/               # AppException & Failure
│   ├── firebase/             # firebase_options, service, schema Firestore
│   ├── location/             # Layanan geolokasi (faskes terdekat)
│   ├── network/              # Konektivitas & rate limiter
│   ├── notifications/        # FCM + notifikasi lokal
│   ├── remote_config/        # Remote Config & cek versi aplikasi
│   ├── router/               # GoRouter (semua rute & auth guard)
│   ├── sync/                 # Sync engine & antrian operasi offline
│   ├── theme/                # Warna, tipografi, spacing, theme
│   └── utils/                # ZScoreCalculator, KpspEngine, engine MPASI & rekomendasi
├── features/
│   ├── splash/               # Inisialisasi engine & routing berdasarkan role
│   ├── onboarding/           # Registrasi profil orang tua & anak
│   ├── auth/                 # Login, register, reset & verifikasi email
│   ├── dashboard/            # Hub utama, MPASI, gizi, faskes, riwayat, notifikasi
│   ├── growth/               # Input antropometri & grafik pertumbuhan
│   ├── kpsp/                 # Skrining KPSP & hasil
│   ├── recommendation/       # Mesin rekomendasi gizi & stimulasi
│   ├── result/               # Ringkasan kesehatan terkonsolidasi
│   ├── profile/              # Manajemen akun & profil
│   └── admin/                # Dashboard tenaga kesehatan
└── shared/                   # Widget & model bersama

test/core/                    # Unit test (cache, network, utils)
assets/                       # Data JSON, gambar, font
```

---

## 📊 Data & Standar

Sumber data tersimpan di `assets/`:

| File | Kegunaan |
|------|----------|
| `data.json` | Standar antropometri WHO (BB/U, TB/U per gender) + pertanyaan KPSP + data rekomendasi |
| `bb_per_pb_laki_laki.json` / `bb_per_pb_perempuan.json` | Kurva acuan BB/TB (BB/PB) per panjang badan |
| `mpasi_gizi_kia2024.json` | Panduan MPASI & gizi per kelompok usia (Buku KIA 2024) |
| `resep_mpasi.json` | Kumpulan resep MPASI Kemenkes per kelompok usia |
| `growmondata.json` | Data rekomendasi (Buku KIA 2024 & SDIDTK) |

**Interpretasi KPSP:** skor ≥ 9 = *Sesuai*, skor 7–8 = *Meragukan*, skor < 7 = *Kemungkinan Penyimpangan*.

> Catatan: fitur rekomendasi gizi & MPASI saat ini dibatasi untuk anak usia **< 24 bulan**.

---

## 🔐 Peran Pengguna

- **Orang tua** — input pertumbuhan, jalankan KPSP, lihat rekomendasi, panduan MPASI, dan faskes terdekat.
- **Admin (tenaga kesehatan)** — akses dashboard agregat: statistik status gizi, hasil KPSP, imunisasi, serta detail per anak. Routing peran ditentukan otomatis di splash screen berdasarkan field `role` pada Firestore.

---

## 🧪 Testing

Saat ini tersedia **unit test** di `test/core/`:

```bash
# Jalankan semua test
flutter test

# Dengan coverage
flutter test --coverage
```

Cakupan: `cache_service`, `rate_limiter`, `kpsp_engine`, `recommendation_engine`, `zscore_calculator`.

---

## 🔧 Build & Analisis

```bash
# Analisis kode
flutter analyze

# Build Android
flutter build apk --release
flutter build appbundle --release

# Build iOS
flutter build ios --release
```

---

## 🐛 Troubleshooting

**Error build / dependency:**
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

**Koneksi Firebase:** pastikan `android/app/google-services.json` (Android) dan konfigurasi iOS tersedia, serta perangkat terhubung internet untuk operasi yang membutuhkan online.

---

## 🙏 Acknowledgments

- **WHO** — Standar Antropometri Anak
- **Kemenkes RI** — Panduan KPSP, MPASI, & Buku KIA 2024
- **Tim Peneliti:**
  - Sukaisi, S.SiT, M.Biomed (Ketua)
  - Zuraidah, S.SiT, M.Kes
  - Alfrianne, SST, MKM

---

**Dibuat dengan ❤️ untuk tumbuh kembang anak Indonesia.**
