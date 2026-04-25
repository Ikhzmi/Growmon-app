# 📋 PLAN DEV B — UI/UX, Screens & Components
### Aplikasi Pemantauan Tumbuh Kembang Anak

> **Bacaan wajib sebelum mulai:** `design.md` — hafal warna, spacing, dan komponen sebelum coding layar pertama
> **Koordinasi:** Cek tabel **Kontrak API** di `plan_devA.md` sebelum wiring data ke screen
> **Stack:** Flutter · Riverpod (consume provider dari Dev A) · fl_chart · shimmer

---

## 🔗 Cara Pakai Provider dari Dev A
> Dev B **tidak boleh** import Firebase/Firestore langsung. Semua data dari `ref.watch()` atau `ref.read()`.

```dart
// ✅ BENAR — consume provider dari Dev A
final children = ref.watch(childrenProvider);
final latestGrowth = ref.watch(latestGrowthProvider(childId));

// ❌ SALAH — jangan sentuh Firebase langsung
FirebaseFirestore.instance.collection('children').get();
```

**Saat provider Dev A belum siap → gunakan mock data:**
```dart
// lib/shared/mocks/mock_data.dart
// Dev B buat mock ini sendiri untuk bisa development paralel
final mockChild = ChildModel(name: 'Aisyah', ageMonths: 12, gender: 'P', ...);
```

---

## 📅 Sprint Plan Dev B

| Sprint | Tugas | Target Selesai |
|---|---|---|
| Sprint 1 | Setup Flutter, Design System, Welcome + Auth screens | Minggu 1 |
| Sprint 2 | Komponen atom selesai, Form identitas ortu & anak | Minggu 2 |
| Sprint 3 | Dashboard, Form input pertumbuhan, Grafik | Minggu 3 |
| Sprint 4 | KPSP screen, Hasil & Rekomendasi, Admin dashboard | Minggu 4 |
| Sprint 5 | UX polish, skeleton/empty/error state semua screen | Minggu 5 |
| Sprint 6 | Play Store assets, Final QA, Bug fix UI | Minggu 6 |

---

## ✅ Sprint 1 — Setup & Auth Screens

### 🎨 Setup Design System (WAJIB PERTAMA)

- [ ] Baca `design.md` dari awal sampai akhir
- [ ] Buat file-file berikut persis sesuai `design.md`:
  - [ ] `lib/core/theme/app_colors.dart`
  - [ ] `lib/core/theme/app_typography.dart`
  - [ ] `lib/core/theme/app_spacing.dart`
  - [ ] `lib/core/theme/app_theme.dart` (ThemeData lengkap)
- [ ] Setup Google Fonts `Plus Jakarta Sans` di `pubspec.yaml` + `assets`
- [ ] Setup folder assets: `assets/images/`, `assets/icons/`, `assets/illustrations/`
- [ ] Setup routing `go_router` — buat semua route name sebagai konstanta:
  ```dart
  // lib/core/constants/route_names.dart
  class Routes {
    static const welcome       = '/';
    static const login         = '/login';
    static const register      = '/register';
    static const resetPassword = '/reset-password';
    static const parentForm    = '/parent-form';
    static const childForm     = '/child-form';
    static const dashboard     = '/dashboard';
    static const growthInput   = '/growth-input';
    static const growthChart   = '/growth-chart';
    static const kpsp          = '/kpsp';
    static const result        = '/result';
    static const adminDashboard= '/admin';
  }
  ```

### 🧩 Komponen Atom Sprint 1

Buat dulu komponen ini sebelum mulai screen apapun:

- [ ] **`AppButton`** — varian: primary, secondary, outlined, loading state
  ```dart
  // Ukuran: height 52dp, radius 14dp, full width by default
  // Loading: CircularProgressIndicator putih di tengah (sembunyikan label)
  // Shadow: AppShadows.button (hanya varian primary)
  AppButton.primary(label: 'Mulai', onPressed: () {}, isLoading: false)
  AppButton.outlined(label: 'Kembali', onPressed: () {})
  ```
- [ ] **`AppTextField`** — dengan label float, error state, prefix/suffix icon
  ```dart
  // Background: AppColors.surfaceAlt
  // Border: none saat normal, AppColors.primary saat focus
  // Border merah + icon error saat invalid
  // Height: 56dp, Radius: 12dp
  AppTextField(label: 'Email', hint: 'nama@email.com', prefixIcon: Icons.email_outlined)
  ```
- [ ] **`AppCard`** — varian: standard, colored header, status (border kiri berwarna)

### 📱 Welcome Screen

```
Referensi layout: design.md → Screen 1
File: lib/features/auth/presentation/screens/welcome_screen.dart
```

- [ ] Background gradient diagonal `#F8FFFE → #DEF7F6`
- [ ] Ilustrasi SVG/PNG bunda & bayi (buat atau gunakan dari unDraw / storyset)
- [ ] Judul: `"Sistem Pemantauan Tumbuh Kembang Anak"` — `AppTypography.displayMedium`
- [ ] Deskripsi: teks lengkap sesuai brief, max 4 baris
- [ ] 3 chip fitur kecil: Grafik WHO · KPSP · Rekomendasi Gizi
- [ ] `AppButton.primary("Mulai Pantau →")` → navigate ke Register
- [ ] Link teks `"Sudah punya akun? Masuk"` → navigate ke Login

### 📱 Register Screen

```
File: lib/features/auth/presentation/screens/register_screen.dart
```

- [ ] AppBar transparan + tombol kembali
- [ ] Judul "Buat Akun Baru" + subjudul
- [ ] Form fields (semua pakai `AppTextField`):
  - [ ] Email (keyboard: emailAddress)
  - [ ] No. HP — format `08xxx`, keyboard: phone
  - [ ] Password — ada toggle show/hide di suffix
  - [ ] Ulangi Password — validasi cocok dengan field di atas
- [ ] Validasi real-time (saat user berhenti ketik, bukan saat submit)
- [ ] `AppButton.primary("Daftar")` — disable jika ada field invalid
- [ ] Loading state saat proses register (tombol → spinner)
- [ ] Error toast/snackbar jika register gagal
- [ ] Link ke Login screen
- [ ] **Wiring:** panggil fungsi `register()` dari `ref.read(authProvider.notifier)`

### 📱 Login Screen

```
File: lib/features/auth/presentation/screens/login_screen.dart
```

- [ ] Field Email/No. HP (satu field, deteksi otomatis)
- [ ] Field Password + toggle show/hide
- [ ] `AppButton.primary("Masuk")`
- [ ] Link "Lupa Kata Sandi?" → Reset Password screen
- [ ] Link "Belum punya akun? Daftar" → Register screen
- [ ] **Wiring:** fungsi `login()` dari provider Dev A

### 📱 Reset Password Screen

- [ ] Field email/no HP + instruksi singkat
- [ ] `AppButton.primary("Kirim Link Reset")`
- [ ] Success state: tampilkan ilustrasi + pesan "Cek email Anda"

---

## ✅ Sprint 2 — Komponen Atom Lanjutan & Form Identitas

### 🧩 Komponen Atom Sprint 2

- [ ] **`AppDropdown`** — bottom sheet modal, bukan dropdown native Flutter
  ```dart
  // Tampilan: sama seperti AppTextField + ikon chevron di suffix
  // Saat diklik: showModalBottomSheet dengan list pilihan
  // Item terpilih: checkmark primary di kanan
  AppDropdown(label: 'Pendidikan', items: ['SD','SMP',...], onChanged: (v) {})
  ```
- [ ] **`AppPillSelector`** — ganti radio button, horizontal pill
  ```dart
  // Terpilih: background AppColors.primary, text putih
  // Tidak: background AppColors.surfaceAlt, text textSecondary
  // Animasi: AnimatedContainer saat ganti pilihan
  AppPillSelector(options: [PillOption('L','Laki-laki'), PillOption('P','Perempuan')])
  ```
- [ ] **`AppCheckboxList`** — grid 3 kolom, checkmark animasi
- [ ] **`AppStepper`** — untuk form multi-tahap
  ```dart
  // Garis connector antar titik
  // Selesai: ikon ✓ hijau | Aktif: lingkaran primary | Pending: abu-abu
  AppStepper(currentStep: 1, totalSteps: 3, labels: ['Data Pribadi', 'Pendidikan', 'Alamat'])
  ```
- [ ] **`AppDatePicker`** — bottom sheet custom (bukan `showDatePicker` bawaan Flutter)
- [ ] **`StatusChip`** — chip kecil berwarna sesuai status
  ```dart
  StatusChip(label: 'Gizi Baik',   color: AppColors.success)
  StatusChip(label: 'Gizi Kurang', color: AppColors.warning)
  StatusChip(label: 'Gizi Buruk',  color: AppColors.error)
  ```

### 📱 Form Identitas Orang Tua (3 Tahap)

```
File: lib/features/onboarding/presentation/screens/parent_form_screen.dart
Animasi antar tahap: PageView dengan animasi slide horizontal
```

**Tahap 1 — Data Pribadi:**
- [ ] `AppStepper(currentStep: 0)` di atas
- [ ] `AppTextField`: Nama Lengkap
- [ ] `AppTextField` (number): Umur (tahun)
- [ ] `AppTextField`: Suku/Etnis
- [ ] `AppButton.primary("Lanjutkan →")`

**Tahap 2 — Pendidikan & Pekerjaan:**
- [ ] `AppStepper(currentStep: 1)`
- [ ] `AppDropdown`: Pendidikan Terakhir (SD, SMP, SMA/SMK, D3, S1, S2, S3)
- [ ] `AppTextField`: Pekerjaan
- [ ] `AppDropdown`: Penghasilan per Bulan
  ```
  < Rp 535.547 | Rp 535.548 – Rp 1,2 Juta | Rp 1,2 – Rp 3,5 Juta
  Rp 3,5 – Rp 15 Juta | > Rp 15 Juta
  ```
- [ ] Row tombol: `AppButton.outlined("← Kembali")` + `AppButton.primary("Lanjut →")`

**Tahap 3 — Alamat:**
- [ ] `AppStepper(currentStep: 2)`
- [ ] `AppTextField` multiline (min 3 baris): Alamat Lengkap
- [ ] `AppTextField`: Kota/Kabupaten
- [ ] `AppDropdown`: Provinsi (34 provinsi Indonesia)
- [ ] Row tombol: Kembali + `AppButton.primary("Simpan & Lanjut ✓")`
- [ ] **Wiring:** panggil `saveParentProfile()` dari provider Dev A

### 📱 Form Identitas Anak

```
File: lib/features/onboarding/presentation/screens/child_form_screen.dart
```

- [ ] Header ilustrasi bayi + judul "Data Si Kecil"
- [ ] `AppTextField`: Nama Anak
- [ ] `AppDatePicker`: Tanggal Lahir → tampilkan otomatis usia dalam bulan
- [ ] `AppPillSelector`: Jenis Kelamin (Laki-laki | Perempuan)
- [ ] `AppTextField`: Tempat Lahir
- [ ] `AppPillSelector`: Jenis Persalinan (Normal | Caesar | Lainnya)
  - Jika "Lainnya" → muncul `AppTextField` tambahan dengan animasi
- [ ] `AppCheckboxList` grid 3 kolom: Status Imunisasi
  ```
  BCG     | DPT 1   | DPT 2
  DPT 3   | Polio 1 | Polio 2
  Polio 3 | Polio 4 | Campak
  ```
- [ ] `AppButton.primary("Simpan Data Anak ✓")` → Dashboard
- [ ] **Wiring:** `saveChild()` dari provider Dev A

---

## ✅ Sprint 3 — Dashboard & Data Pertumbuhan

### 📱 Dashboard Screen

```
File: lib/features/dashboard/presentation/screens/dashboard_screen.dart
```

- [ ] `AppBar` transparan, judul app kecil kiri, avatar/icon profil kanan
- [ ] **Greeting card:**
  ```
  "Halo, Ibu [nama]! 👶"      → AppTypography.headlineMedium
  "Pantau si kecil hari ini"   → bodyMedium, textSecondary
  ```
- [ ] **Selector anak** — horizontal scroll chip:
  - Chip per anak (nama pendek, 3 huruf jika panjang)
  - Chip `[+]` di ujung → navigate ke `child_form_screen`
  - Chip terpilih: background primary, teks putih
- [ ] **Card info anak aktif** — `AppCard` standard:
  - Nama anak, usia ("12 bulan"), tanggal lahir
  - Skeleton loading saat `childrenProvider` masih loading
- [ ] **2 card status** side by side:
  - Card Status Gizi: status chip + BB + TB
  - Card Perkembangan: status chip + skor KPSP
  - Skeleton loading saat data belum ada
- [ ] **Grid menu 2×2** — masing-masing `AppCard` elevated:
  - 📏 Input Data → `growthInput`
  - 📊 Grafik → `growthChart`
  - 📋 Isi KPSP → `kpsp`
  - 💡 Hasil & Rekomendasi → `result`
- [ ] **Wiring:** consume `selectedChildProvider`, `childrenProvider`, `latestGrowthProvider`

### 📱 Form Input Data Pertumbuhan

```
File: lib/features/growth/presentation/screens/growth_input_screen.dart
```

- [ ] **Row tanggal:** tampilkan tanggal hari ini + hitung usia otomatis
- [ ] `AppTextField` decimal: Berat Badan (kg)
- [ ] `AppTextField` decimal: Tinggi/Panjang Badan (cm)
- [ ] `AppTextField` decimal: Lingkar Kepala (cm)
- [ ] `AppButton.primary("🔍 Analisis Data")` — loading state saat proses
- [ ] **Card Panduan Pengukuran** — `ExpansionTile` custom:
  - ⚖️ Berat Badan: timbang tanpa pakaian
  - 📏 Tinggi Badan: berdiri (>2 thn) / berbaring (<2 thn)
  - 🔵 Lingkar Kepala: melingkar bagian terlebar
- [ ] **Card Referensi Nilai Normal** — `AppCard.colored`:
  - Tampilkan rentang BB, TB, LK sesuai usia & jenis kelamin
  - **Wiring:** consume `normalRangeProvider(ageMonths, gender)` dari Dev A
- [ ] **Wiring:** `saveGrowthData()` dari provider Dev A → navigate ke result

### 📱 Halaman Grafik Pertumbuhan

```
File: lib/features/growth/presentation/screens/growth_chart_screen.dart
Package: fl_chart
```

- [ ] **Toggle periode:** `[3 Bln]` `[6 Bln]` `[Semua]` — chip selector di atas
- [ ] **3 card summary** — vertikal, `AppCard.status`:
  - BB/U → Z-Score + `StatusChip`
  - TB/U → Z-Score + `StatusChip`
  - BB/TB → status gizi + `StatusChip`
- [ ] **Grafik BB/Umur** (`LineChart` dari `fl_chart`):
  ```dart
  // 5 garis referensi WHO berwarna tipis (lihat AppColors.zScore_*)
  // 1 garis data anak warna primary, tebal
  // Titik data: bulat, tap untuk tooltip (BB, usia, tanggal)
  // X-axis: usia dalam bulan | Y-axis: BB dalam kg
  ```
- [ ] **Grafik TB/Umur** — sama seperti BB/U, Y-axis = TB dalam cm
- [ ] **Legend** di bawah setiap grafik (warna garis + labelnya)
- [ ] Skeleton loading saat data sedang dimuat
- [ ] Empty state jika belum ada data pengukuran
- [ ] **Wiring:** consume `growthHistoryProvider(childId)` dari Dev A

---

## ✅ Sprint 4 — KPSP, Hasil & Admin

### 📱 Halaman KPSP

```
File: lib/features/kpsp/presentation/screens/kpsp_screen.dart
```

- [ ] Header: "Evaluasi Perkembangan Anak" + usia anak
- [ ] **LinearProgressIndicator** custom (progress per soal):
  ```dart
  // Warna: AppColors.primary
  // Angka di kanan: "8 dari 10"
  // Animasi smooth saat progress update
  ```
- [ ] **Card pertanyaan** — satu pertanyaan per tampilan (bukan scroll semua):
  - Label kecil "Pertanyaan X dari Y"
  - Teks pertanyaan — `AppTypography.bodyLarge`
  - `AppPillSelector` YA / TIDAK (full width, 2 kolom)
    - YA: background `AppColors.success`
    - TIDAK: background `AppColors.error`
  - Animasi checkmark saat pilih jawaban
- [ ] Navigasi: `← Sebelumnya` + `Berikutnya →` di bawah card
- [ ] Swipe gesture kiri/kanan untuk ganti soal (`PageView`)
- [ ] Soal terakhir: tombol `"Lihat Hasil Evaluasi"` gantikan Berikutnya
- [ ] Dialog konfirmasi sebelum submit (ada soal yang belum dijawab)
- [ ] **Wiring:** consume `kpspQuestionsProvider(ageMonths)` → `submitKpsp()` dev A

### 📱 Halaman Hasil & Rekomendasi

```
File: lib/features/result/presentation/screens/result_screen.dart
```

- [ ] Header: "Hasil Evaluasi" + nama anak + usia
- [ ] **Card Status Gizi** `AppCard.colored(AppColors.primaryContainer)`:
  - Row: BB (nilai) + Z-score | TB (nilai) + Z-score
  - `StatusChip` besar di tengah bawah
- [ ] **Card Status Perkembangan** `AppCard.colored(AppColors.accentContainer)`:
  - Skor KPSP: X dari 10
  - Interpretasi + `StatusChip`
- [ ] **Card Rekomendasi Gizi** — `ExpansionTile`:
  - List rekomendasi dengan ikon bullet
- [ ] **Card Rekomendasi Stimulasi** — `ExpansionTile`:
  - List aktivitas dengan ikon bullet
- [ ] Banner bawah: "Lakukan pemeriksaan rutin setiap bulan"
- [ ] `AppButton.primary("+ Input Data Baru")` → growthInput
- [ ] Tombol share: screenshot halaman → kirim via WhatsApp/share
- [ ] **Wiring:** consume `recommendationProvider(childId)` dari Dev A

### 📱 Dashboard Admin

```
File: lib/features/admin/presentation/screens/admin_dashboard_screen.dart
Akses: hanya jika user.role == 'admin'
```

- [ ] AppBar: "Dashboard Admin" + nama admin + badge "ADMIN"
- [ ] **Row 4 card statistik** (scroll horizontal jika sempit):
  - Total Anak | Gizi Baik | Gizi Kurang | Gizi Buruk
  - Setiap card: angka besar + label + warna sesuai status
- [ ] **Search bar** — `AppTextField` dengan ikon 🔍, filter real-time
- [ ] **Dropdown filter** status gizi (Semua / Baik / Kurang / Buruk)
- [ ] **Tombol Export:** `[📄 PDF]` `[📊 Excel]` — loading state saat proses
- [ ] **DataTable** rapi:
  ```
  No | Nama Anak | Nama Ibu | Usia | Status Gizi | Perkembangan | Update
  ```
  - Row warna bergantian (putih / surfaceAlt)
  - StatusChip di kolom Status Gizi & Perkembangan
- [ ] **Paginasi** — row tombol angka halaman:
  ```
  [< 1] [2] [3] [4 >]
  ```
  - Halaman aktif: background primary, teks putih
- [ ] **Wiring:** consume `adminStatsProvider` + `adminChildrenListProvider`

---

## ✅ Sprint 5 — UX Polish & States

### ✨ Skeleton Loading (WAJIB semua screen)

- [ ] Buat komponen `SkeletonBox`, `SkeletonText`, `SkeletonCard` (pakai `shimmer` package)
  ```dart
  // Shimmer: warna base AppColors.surfaceAlt, highlight putih
  SkeletonCard(height: 120)    // Placeholder card
  SkeletonText(width: 180)     // Placeholder teks
  ```
- [ ] Pasang skeleton di:
  - [ ] Dashboard: card anak + card status + grid menu
  - [ ] Grafik: sebelum chart muncul
  - [ ] KPSP: sebelum pertanyaan dimuat
  - [ ] Hasil: sebelum data rekomendasi muncul
  - [ ] Admin: tabel data

### ✨ Empty State (saat belum ada data)

- [ ] Buat komponen `EmptyState` reusable:
  ```dart
  EmptyState(
    illustration: 'assets/illustrations/empty_baby.svg',
    title: 'Belum Ada Data Anak',
    subtitle: 'Tambahkan data anak pertama Anda',
    actionLabel: 'Tambah Anak',
    onAction: () {},
  )
  ```
- [ ] Pasang di: Dashboard (belum ada anak), Grafik, Riwayat KPSP, Admin table

### ✨ Error State

- [ ] Buat komponen `ErrorState` reusable:
  ```dart
  ErrorState(
    title: 'Gagal Memuat Data',
    subtitle: 'Periksa koneksi internet Anda',
    onRetry: () => ref.refresh(provider),
  )
  ```
- [ ] Pasang di semua screen yang fetch data dari provider Dev A

### ✨ Offline Banner

- [ ] **`OfflineBanner`** — tampil otomatis saat koneksi hilang:
  ```dart
  // Subscribe ke ConnectivityService dari Dev A
  // Animasi slide dari atas saat offline
  // Background: Colors.amber | Teks: "Anda sedang offline"
  // Otomatis hilang saat koneksi kembali
  ```
- [ ] Pasang di semua screen (wrapper di `AppScaffold`)

### ✨ Feedback & Micro-interaction

- [ ] `SuccessSnackbar`, `ErrorSnackbar`, `InfoSnackbar` — helper function
- [ ] Pull-to-Refresh di: Dashboard, Grafik, Admin table
- [ ] Haptic feedback (`HapticFeedback.lightImpact()`) saat:
  - Tombol primary diklik
  - Jawaban KPSP dipilih
  - Data berhasil disimpan
- [ ] Animasi ripple pada grid menu dashboard
- [ ] Animasi page transition: slide dari kanan saat navigate maju

---

## ✅ Sprint 6 — Assets & Final QA

### 🎨 Play Store Assets

- [ ] App icon 1024×1024px (format IC launcher semua density)
- [ ] Screenshot 6 buah (ukuran Play Store: 1080×1920px):
  1. Welcome screen
  2. Dashboard dengan data anak
  3. Grafik pertumbuhan
  4. KPSP screen
  5. Hasil & Rekomendasi
  6. Admin dashboard
- [ ] Feature graphic 1024×500px (banner Play Store)
- [ ] Deskripsi app dalam Bahasa Indonesia (siapkan untuk Dev A submit)

### 🧪 Testing UI

- [ ] Widget test setiap komponen atom (`AppButton`, `AppTextField`, dll)
- [ ] Test golden (screenshot) untuk: Welcome, Dashboard, Hasil
- [ ] Test responsivitas di emulator:
  - [ ] 5.0" (360×640dp) — layar kecil
  - [ ] 6.1" (390×844dp) — layar normal
  - [ ] 6.7" (412×915dp) — layar besar
- [ ] Cek overflow teks di semua screen (terutama nama panjang)
- [ ] Cek contrast ratio semua teks (min WCAG AA: 4.5:1)
- [ ] Test keyboard tidak menutup field aktif (keyboard-aware scroll)

---

## 📦 Dependencies Dev B (tambahkan ke pubspec.yaml)

```yaml
# UI & Design
google_fonts: ^6.2.1           # Plus Jakarta Sans
shimmer: ^3.0.0                # Skeleton loading
fl_chart: ^0.67.0              # Grafik pertumbuhan

# State & Routing (shared dengan Dev A)
flutter_riverpod: ^2.5.1
go_router: ^13.2.0

# UX
share_plus: ^7.2.2             # Share hasil
flutter_svg: ^2.0.10+1         # SVG ilustrasi

# Testing
flutter_test:
  sdk: flutter
golden_toolkit: ^0.15.0
```

---

## 🌿 Git Workflow Dev B

```bash
# Mulai fitur baru
git checkout develop
git pull origin develop
git checkout -b feature/B-nama-screen

# Selesai, minta review Dev A
git push origin feature/B-nama-screen
# Buat Pull Request → develop

# Branch naming:
feature/B-design-system
feature/B-auth-screens
feature/B-parent-child-form
feature/B-dashboard
feature/B-growth-chart
feature/B-kpsp-screen
feature/B-result-screen
feature/B-admin-dashboard
feature/B-ux-polish
```

---

## ⚠️ Aturan Wajib Dev B

1. **Jangan pernah** hardcode warna — selalu `AppColors.*`
2. **Jangan pernah** hardcode ukuran teks — selalu `AppTypography.*`
3. **Jangan pernah** hardcode padding/margin angka asal — selalu `AppSpacing.*`
4. **Jangan pernah** import Firebase langsung — semua lewat provider Dev A
5. Setiap screen **wajib** punya 3 state: loading (skeleton) · data · error
6. Semua field form **wajib** ada validasi + pesan error yang informatif
7. Cek tabel Kontrak API di `plan_devA.md` sebelum wiring provider baru
8. Gunakan mock data jika provider Dev A belum siap (jangan tunggu)
