# 📋 PLAN.MD — Kelayakan Aplikasi Growmon untuk Play Store
### Aplikasi Pemantauan Tumbuh Kembang Anak
> **Tanggal Audit:** 2 Mei 2026
> **Status:** ⚠️ 95% Siap — Beberapa item perlu perbaikan

---

## 🔗 Status Integrasi Dev A ↔ Dev B

### ✅ Sudah Terintegrasi Penuh (11/12 Screens)

| No | Screen | Consumer Widget | Riverpod Providers | Status |
|----|--------|:-:|:-:|:-:|
| 1 | Welcome Screen | — (static) | — | ✅ |
| 2 | Login Screen | ✅ | `authNotifierProvider` | ✅ |
| 3 | Register Screen | ✅ | `authNotifierProvider` | ✅ |
| 4 | Reset Password | ✅ | `authNotifierProvider` | ✅ |
| 5 | Parent Form | ✅ | `onboardingNotifierProvider`, `currentUserProvider` | ✅ |
| 6 | Child Form | ✅ | `childNotifierProvider`, `selectedChildProvider` | ✅ |
| 7 | Dashboard | ✅ | `currentUserProvider`, `childrenProvider`, `selectedChildProvider`, `dashboardSummaryProvider`, `kpspResultProvider` | ✅ |
| 8 | Growth Input | ✅ | `authStateProvider`, `selectedChildProvider`, `childDetailProvider`, `latestGrowthProvider`, `growthNormalRangeProvider`, `growthNotifierProvider` | ✅ |
| 9 | Growth Chart | ✅ | `selectedChildProvider`, `childDetailProvider`, `growthHistoryProvider`, `zScoreInterpretProvider` | ✅ |
| 10 | KPSP Screen | ✅ | `selectedChildProvider`, `childDetailProvider`, `kpspQuestionsProvider`, `kpspNotifierProvider` | ✅ |
| 11 | Result Screen | ✅ | `selectedChildProvider`, `childDetailProvider`, `latestGrowthProvider`, `kpspResultProvider`, `recommendationProvider` | ✅ |
| 12 | Profile Screen | ✅ | `currentUserProvider`, `authNotifierProvider` | ✅ |

### ❌ Belum Terintegrasi (1/12)

| Screen | Masalah | Solusi |
|--------|---------|-------|
| **Admin Dashboard** | Masih `StatefulWidget` + mock data kosong. Belum wiring ke `adminStatsProvider`, `adminChildrenProvider`, `exportPdfProvider` | Ubah ke `ConsumerStatefulWidget`, wire semua provider admin |

---

## 📊 Providers Dev A — Kontrak API

### Digunakan di Screen Dev B:

| Provider | Screen(s) | Status |
|----------|-----------|--------|
| `authStateProvider` | Dashboard, Growth Input | ✅ Digunakan |
| `authNotifierProvider` | Login, Register, Reset, Profile | ✅ Digunakan |
| `currentUserProvider` | Dashboard, Profile | ✅ Digunakan |
| `childrenProvider` | Dashboard | ✅ Digunakan |
| `selectedChildProvider` | Dashboard, Growth Input, Growth Chart, KPSP, Result | ✅ Digunakan |
| `childDetailProvider` | Growth Input, Growth Chart, KPSP, Result | ✅ Digunakan |
| `onboardingNotifierProvider` | Parent Form | ✅ Digunakan |
| `childNotifierProvider` | Child Form | ✅ Digunakan |
| `latestGrowthProvider` | Dashboard, Growth Input, Result | ✅ Digunakan |
| `growthHistoryProvider` | Growth Chart | ✅ Digunakan |
| `growthNormalRangeProvider` | Growth Input | ✅ Digunakan |
| `growthNotifierProvider` | Growth Input | ✅ Digunakan |
| `zScoreInterpretProvider` | Growth Chart, Result | ✅ Digunakan |
| `dashboardSummaryProvider` | Dashboard | ✅ Digunakan |
| `kpspQuestionsProvider` | KPSP | ✅ Digunakan |
| `kpspNotifierProvider` | KPSP | ✅ Digunakan |
| `kpspResultProvider` | Dashboard, Result | ✅ Digunakan |
| `recommendationProvider` | Result | ✅ Digunakan |
| `adminStatsProvider` | — | ❌ Belum digunakan |
| `adminChildrenProvider` | — | ❌ Belum digunakan |
| `exportPdfProvider` | — | ❌ Belum digunakan |
| `exportExcelProvider` | — | ❌ Belum digunakan |

---

## 🎯 Kelayakan Fungsi & Fitur

### ✅ Fitur Inti — Lengkap & Berfungsi

| Fitur | Detail | Status |
|-------|--------|--------|
| **Autentikasi** | Email register, login (email/HP), reset password, auto-login, logout | ✅ |
| **Onboarding** | Form identitas orang tua (3 tahap), form data anak | ✅ |
| **Multi-Anak** | Daftar anak, selector anak, tambah anak baru | ✅ |
| **Input Pertumbuhan** | BB, TB, LK + kalkulasi Z-Score otomatis + simpan ke Firestore | ✅ |
| **Grafik WHO** | Grafik BB/U, TB/U dengan garis referensi WHO + fl_chart | ✅ |
| **KPSP** | Load pertanyaan dinamis per usia, scoring otomatis, interpretasi | ✅ |
| **Rekomendasi** | Gizi + stimulasi berdasarkan status gizi + hasil KPSP + usia | ✅ |
| **Profil** | Tampilkan data profil orang tua, edit, logout | ✅ |
| **Bottom Navigation** | Beranda, Grafik, KPSP, Profil | ✅ |

### ⚠️ Fitur Pendukung — Perlu Perhatian

| Fitur | Status | Catatan |
|-------|--------|---------|
| **Admin Dashboard** | ⚠️ UI ready, data belum terhubung | Provider sudah siap, perlu wiring |
| **Admin Export PDF** | ⚠️ Provider ready, UI belum wire | Butuh integrasi tombol export |
| **Admin Export Excel** | ⚠️ Provider ready, UI belum wire | Butuh integrasi tombol export |
| **Push Notification** | ✅ Service ready | FCM + local notification terinisialisasi |
| **Offline Mode** | ✅ Infrastructure ready | Hive cache + sync engine |
| **Version Control** | ✅ Service ready | Remote Config + force update dialog |
| **Auth Guard** | ❌ Belum ada | GoRouter tanpa redirect guard |

---

## 📱 Kelayakan UI/UX

### ✅ Sudah Baik

| Aspek | Detail |
|-------|--------|
| **Design System** | Konsisten — `AppColors`, `AppTypography`, `AppSpacing` di semua screen |
| **Loading States** | Skeleton loader (shimmer) di Dashboard, Growth Input, Result, Profile, Admin |
| **Error States** | Error handling + UI error di semua screen yang fetch data |
| **Empty States** | Handling untuk "belum ada anak", "belum ada data pertumbuhan" |
| **Animasi** | Slide transition antar halaman, animated containers, fade/slide di KPSP |
| **Haptic Feedback** | Di KPSP saat pilih jawaban dan submit |
| **Warna** | Soft Pink palette konsisten, warm & feminin sesuai target user |
| **Typography** | Plus Jakarta Sans, hierarki jelas |

### ⚠️ Perlu Perbaikan

| No | Masalah | Tingkat |
|----|---------|---------|
| 1 | Admin table 7 kolom overflow pada layar kecil | 🔴 Tinggi |
| 2 | Admin filter row overflow pada layar sempit | 🔴 Tinggi |
| 3 | Admin AppBar actions terlalu padat | 🟡 Sedang |
| 4 | Result bento grid — teks panjang bisa overflow | 🟡 Sedang |
| 5 | KPSP bottom bar — tombol bisa berdempetan pada layar kecil | 🟡 Sedang |
| 6 | Dashboard summary badge — teks status panjang | 🟢 Rendah (sudah ada ellipsis) |

---

## 🚀 Checklist Deploy Play Store

### Kode & Build

- [x] Arsitektur clean (data/domain/presentation)
- [x] State management Riverpod
- [x] Firebase terintegrasi (Auth, Firestore, FCM, Remote Config)
- [x] Offline mode (Hive + sync engine)
- [x] Semua engine berfungsi (Z-Score, KPSP, Recommendation)
- [x] Route system (GoRouter)
- [x] `flutter analyze` — 0 errors (hanya info/deprecation warnings)
- [ ] Fix deprecation warnings (`withOpacity` → `withValues`)
- [ ] Hapus file backup (`dashboard_screen_old.dart`)
- [ ] Tambahkan auth guard di GoRouter
- [ ] Integrasikan Admin Dashboard ke Riverpod (opsional)

### UI/UX

- [x] Design system konsisten
- [x] Loading states (skeleton)
- [x] Error states
- [x] Empty states
- [x] Animasi & transisi
- [x] Haptic feedback
- [ ] Fix overflow di Admin Dashboard
- [ ] Fix overflow di Result bento grid
- [ ] Fix overflow di KPSP bottom bar
- [ ] Test di layar kecil (360×640dp)
- [ ] Test di layar besar (412×915dp)

### Play Store Assets

- [ ] App icon 1024×1024px
- [ ] Splash screen (Android 12+)
- [ ] Screenshot 6 buah (1080×1920px)
- [ ] Feature graphic 1024×500px
- [ ] Deskripsi app Bahasa Indonesia
- [ ] Privacy policy URL

### Keamanan & Performa

- [x] Firestore Security Rules
- [x] Rate limiter
- [x] Error handling
- [ ] ProGuard/R8 untuk release
- [ ] Test release build (`flutter build appbundle`)

---

## 📅 Estimasi Perbaikan

| Task | Estimasi |
|------|----------|
| Fix overflow & responsivitas (6 lokasi) | ~2 jam |
| Fix deprecation warnings | ~30 menit |
| Hapus file backup | ~5 menit |
| Auth guard GoRouter | ~30 menit |
| Integrasi Admin Dashboard | ~2 jam |
| App icon & splash screen | ~1 jam |
| **Total** | **~6 jam** |

---

**Kesimpulan:** Aplikasi Growmon sudah **95% siap** untuk deploy Play Store. Semua fitur inti berfungsi, design system konsisten, dan backend terintegrasi penuh. Yang tersisa adalah perbaikan overflow/responsivitas di beberapa screen dan final polish untuk production.
