# Plan Refactor: Struktur & Maintainability `growmon_app`

## Context

Project `growmon_app` (Flutter + Riverpod + Firebase) sudah mengadopsi **feature-first + Clean Architecture ringan** dengan pemisahan `core/`, `features/`, dan `shared/`. Arsitektur **sudah baik** di level folder, tetapi **kode di dalam file tidak konsisten dengan arsitektur tersebut**:

1. **9 dari 34 screen (44%) melebihi 1000 baris** — file terbesar `child_dashboard_screen.dart` 3532 baris.
2. **Color palette duplikat** di 6+ screen (`_Palette`, `_D`, `_C`, `_RT`) meski `AppColors` sudah ada di `core/theme/`.
3. **Direct Firebase call** di 10+ screen menembus boundary repository (seharusnya lewat `*Repository`).
4. **4 folder `widgets/` fitur kosong** (admin, growth, kpsp, profile) — semua inline widget terjebak di file screen.
5. **Inline data class** (`Tip`, `FaskesItem`, `_VaccineInfo`, `_ZInfo`, `_AgeGroup`, `_DayMenu`, `_Meal`) ditulis di dalam file screen, padahal layak jadi model terpisah.
6. **Shared widget underused** — 13 widget reusable di `shared/widgets/` hanya dipakai 32× di 12 file (seharusnya semua screen).

**Outcome yang diharapkan**: codebase konsisten dengan Clean Architecture (UI tidak pegang Firebase SDK), file screen rata-rata < 500 baris, color/widget reuse terpusat, dan tiap perubahan brand/fitur hanya butuh edit di 1–2 tempat.

---

## DAFTAR LENGKAP FILE YANG BERUBAH

### MODIFIKASI (file existing diedit)

**Theme & Core (1 file)**
- `lib/core/theme/app_colors.dart` — tambah constant baru jika ada color yang belum ada (mis. `AppColors.surfaceWarm`).

**FASE 1 — Color Consolidation (9 file screen)**
- `lib/features/dashboard/presentation/screens/child_dashboard_screen.dart`
- `lib/features/dashboard/presentation/screens/dashboard_screen.dart`
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart`
- `lib/features/admin/presentation/screens/admin_child_detail_screen.dart`
- `lib/features/onboarding/presentation/screens/child_form_screen.dart`
- `lib/features/onboarding/presentation/screens/edit_child_screen.dart`
- `lib/features/result/presentation/screens/result_screen.dart`
- `lib/features/auth/presentation/screens/login_screen.dart`
- `lib/features/auth/presentation/screens/register_screen.dart`

**FASE 2 — Ekstrak Widget dari 9 Screen (9 file screen di atas + widget penerima)**
- Semua 9 screen di Fase 1 dimodifikasi (hapus definisi widget inline, ganti dengan import).
- Folder widget yang diaktifkan: `admin/`, `growth/`, `kpsp/`, `profile/` (lihat "TAMBAH" di bawah untuk file baru).

**FASE 3 — Repository Boundary (10+ file)**
- `lib/features/auth/domain/auth_repository.dart` — tambah method abstract.
- `lib/features/auth/data/auth_repository_impl.dart` — tambah implementasi.
- `lib/features/auth/presentation/providers/auth_provider.dart` — refactor `childrenProvider`.
- `lib/features/auth/presentation/screens/login_screen.dart` (modifikasi lanjutan).
- `lib/features/auth/presentation/screens/splash_screen.dart` — hapus Firebase direct call.
- `lib/features/admin/domain/admin_repository.dart` — tambah method abstract.
- `lib/features/admin/data/admin_repository_impl.dart` — tambah implementasi.
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart` (modifikasi lanjutan).
- `lib/features/admin/presentation/screens/admin_child_detail_screen.dart` (modifikasi lanjutan).
- `lib/features/profile/domain/profile_repository.dart` — tambah method abstract (atau reuse `auth_repository.dart`).
- `lib/features/profile/data/profile_repository_impl.dart` — tambah implementasi.
- `lib/features/profile/presentation/screens/profile_screen.dart` (modifikasi lanjutan).
- `lib/features/profile/presentation/screens/email_verification_screen.dart`
- `lib/features/profile/presentation/screens/verify_pending_email_screen.dart`
- `lib/features/profile/presentation/screens/verify_email_change_screen.dart`
- `lib/features/profile/presentation/screens/revert_email_change_screen.dart`
- `lib/features/profile/presentation/screens/change_email_screen.dart`
- `lib/features/auth/presentation/screens/reset_password_confirm_screen.dart`
- `lib/features/dashboard/presentation/screens/notification_screen.dart`
- `lib/features/dashboard/presentation/widgets/notification_permission_sheet.dart` (perlu dicek).

**FASE 4 — Adopt Shared Widget (15+ file)**
- 9 screen target Fase 1 (modifikasi lanjutan: replace inline `FilledButton`/`TextFormField`/`DropdownButtonFormField`).
- `lib/features/growth/presentation/screens/growth_input_screen.dart`
- `lib/features/kpsp/presentation/screens/*` (semua screen kpsp yang punya form).
- `lib/shared/widgets/app_button.dart` — upgrade jika kurang fitur (tambah size variant, dll).
- `lib/shared/widgets/app_text_field.dart` — upgrade jika kurang fitur.
- `lib/shared/widgets/app_dropdown.dart` — upgrade jika kurang fitur.

**FASE 5 — Ekstrak Data Class (6+ screen modifikasi)**
- `lib/features/dashboard/presentation/screens/dashboard_screen.dart` (hapus `_AgeGroup`/`_DayMenu`/`_Meal`).
- `lib/features/dashboard/presentation/widgets/tips_hari_ini_card.dart`
- `lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart`
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart` (hapus `_StatCardData`, sudah di Fase 2A).
- `lib/features/admin/presentation/screens/admin_child_detail_screen.dart` (hapus `_VaccineInfo`).
- `lib/features/growth/presentation/screens/growth_chart_screen.dart` (hapus `_ZInfo`).

---

### TAMBAH (file baru)

**FASE 2A — Folder `admin/presentation/widgets/` diaktifkan (8 file baru)**
- `lib/features/admin/presentation/widgets/models/stat_card_data.dart`
- `lib/features/admin/presentation/widgets/animated_stat_card.dart`
- `lib/features/admin/presentation/widgets/charts/pie_donut_chart.dart`
- `lib/features/admin/presentation/widgets/charts/bar_status_chart.dart`
- `lib/features/admin/presentation/widgets/charts/horizontal_bar.dart`
- `lib/features/admin/presentation/widgets/charts/legend_dot.dart`
- `lib/features/admin/presentation/widgets/skeleton_row.dart`
- `lib/features/admin/presentation/widgets/status_badge.dart`
- `lib/features/admin/presentation/widgets/vaccine_tile.dart`

**FASE 2B — Folder `growth/presentation/widgets/` diaktifkan (estimasi 2-3 file baru)**
- `lib/features/growth/presentation/widgets/` (chart wrapper, dll — perlu eksplorasi detail).

**FASE 2C — Folder `dashboard/presentation/widgets/` diperluas (estimasi 15-20 file baru)**
- `lib/features/dashboard/presentation/widgets/hero/hero_section.dart`
- `lib/features/dashboard/presentation/widgets/hero/hero_skeleton.dart`
- `lib/features/dashboard/presentation/widgets/hero/body_skeleton.dart`
- `lib/features/dashboard/presentation/widgets/children/children_list_section.dart`
- `lib/features/dashboard/presentation/widgets/children/child_vertical_card.dart`
- `lib/features/dashboard/presentation/widgets/nutrition/age_based_guide_section.dart`
- `lib/features/dashboard/presentation/widgets/nutrition/age_filtered_mpasi_section.dart`
- `lib/features/dashboard/presentation/widgets/nutrition/nutrition_menu_section.dart`
- `lib/features/dashboard/presentation/widgets/nutrition/mpasi_card_widget.dart`
- `lib/features/dashboard/presentation/widgets/facility/puskesmas_section.dart`
- `lib/features/dashboard/presentation/widgets/facility/facility_card.dart`
- `lib/features/dashboard/presentation/widgets/common/toggle_tab.dart`
- `lib/features/dashboard/presentation/widgets/common/section_header.dart`
- `lib/features/dashboard/presentation/widgets/common/profile_incomplete_banner.dart`
- `lib/features/dashboard/presentation/widgets/common/child_added_success_popup.dart`
- `lib/features/dashboard/presentation/widgets/common/section_title.dart`
- `lib/features/dashboard/presentation/widgets/common/status_card.dart`
- `lib/features/dashboard/presentation/widgets/common/compact_status_card.dart`
- `lib/features/dashboard/presentation/widgets/actions/quick_action_tile.dart`
- `lib/features/dashboard/presentation/widgets/actions/animated_button.dart`
- `lib/features/dashboard/presentation/widgets/immunization/immunization_badge.dart`
- `lib/features/dashboard/presentation/widgets/health/circular_progress.dart`
- `lib/features/dashboard/presentation/widgets/health/service_card.dart`
- `lib/features/dashboard/presentation/widgets/common/animated/animated_back_button.dart`
- `lib/features/dashboard/presentation/widgets/common/animated/animated_icon_button.dart`
- `lib/features/dashboard/presentation/widgets/common/animated/animated_blob.dart`
- `lib/features/dashboard/presentation/widgets/common/child_success_popup.dart`

**FASE 2D — Folder `profile/presentation/widgets/` diaktifkan (estimasi 10-12 file baru)**
- `lib/features/profile/presentation/widgets/header/sliver_profile_header.dart`
- `lib/features/profile/presentation/widgets/header/profile_avatar.dart`
- `lib/features/profile/presentation/widgets/header/verified_badge.dart`
- `lib/features/profile/presentation/widgets/cards/section_label.dart`
- `lib/features/profile/presentation/widgets/cards/info_card.dart`
- `lib/features/profile/presentation/widgets/cards/sosial_ekonomi_card.dart`
- `lib/features/profile/presentation/widgets/cards/ekon_mini_card.dart`
- `lib/features/profile/presentation/widgets/cards/akun_card.dart`
- `lib/features/profile/presentation/widgets/common/rounded_card.dart`
- `lib/features/profile/presentation/widgets/common/card_divider.dart`
- `lib/features/profile/presentation/widgets/common/info_row.dart`
- `lib/features/profile/presentation/widgets/dialogs/confirm_dialog.dart`
- `lib/features/profile/presentation/widgets/dialogs/delete_with_password_dialog.dart`
- `lib/features/profile/presentation/widgets/states/error_view.dart`
- `lib/features/profile/presentation/widgets/states/profile_skeleton.dart`

**FASE 2E — Folder `kpsp/presentation/widgets/` diaktifkan (jumlah file baru perlu eksplorasi detail)**

**FASE 5 — Model baru (6 file baru)**
- `lib/features/dashboard/data/models/nutrition_menu.dart` (untuk `_AgeGroup`, `_DayMenu`, `_Meal`)
- `lib/features/dashboard/data/models/tip.dart`
- `lib/features/dashboard/data/models/faskes_item.dart`
- `lib/features/admin/data/models/stat_card_data.dart` (atau sudah dibuat di Fase 2A)
- `lib/features/admin/data/models/vaccine_info.dart`
- `lib/features/growth/data/models/zscore_info.dart`

---

### KURANG (file yang tidak dihapus seluruhnya, tapi isinya banyak dikurangi)

**9 Screen target — file TETAP ADA tapi isinya berkurang drastis:**
- `lib/features/dashboard/presentation/screens/child_dashboard_screen.dart` — dari 3532 baris → ~2000 baris (estimasi –43%).
- `lib/features/dashboard/presentation/screens/dashboard_screen.dart` — dari 3173 baris → ~1800 baris (estimasi –43%).
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart` — dari 2970 baris → ~1500 baris (estimasi –50%).
- `lib/features/growth/presentation/screens/growth_chart_screen.dart` — dari 2162 baris → ~1300 baris (estimasi –40%).
- `lib/features/admin/presentation/screens/admin_child_detail_screen.dart` — dari 2135 baris → ~1200 baris (estimasi –44%).
- `lib/features/dashboard/presentation/screens/age_specific_mpasi_screen.dart` — dari 1781 baris → ~1200 baris (estimasi –33%).
- `lib/features/dashboard/presentation/screens/mpasi_guide_screen.dart` — dari 1650 baris → ~1100 baris (estimasi –33%).
- `lib/features/result/presentation/screens/result_screen.dart` — dari 1560 baris → ~900 baris (estimasi –42%).
- `lib/features/onboarding/presentation/screens/child_form_screen.dart` — dari 1362 baris → ~900 baris (estimasi –34%).
- `lib/features/onboarding/presentation/screens/edit_child_screen.dart` — dari 1284 baris → ~800 baris (estimasi –38%).

**Catatan**: tidak ada file yang **dihapus** seluruhnya dalam refactor ini. Semua pengurangan hanya berupa **ekstraksi** (kode dipindah ke file lain), bukan deletion.

---

## FASE 0 — Audit Baseline (1–2 jam)

Tujuan: tahu titik mulai yang presisi.

**Aksi**:
- `flutter analyze` → catat jumlah warning/error awal.
- `flutter test` (jika ada) → catat test pass/fail.
- `dart run build_runner build --delete-conflicting-outputs` → pastikan tidak ada generated file yang nyangkut.
- Simpan `git diff --stat` baseline untuk komparasi nanti.

**Verifikasi**: tidak ada error analyze, semua test (jika ada) pass.

---

## FASE 1 — Quick Win: Konsolidasi Color Palette (1–2 hari)

**Tujuan**: hapus duplikat color constants, semua screen pakai `AppColors` + `AppSpacing` + `AppTypography`.

**File yang dimodifikasi** (9 file screen):

| File | Yang dihapus | Yang diganti |
|------|-------------|--------------|
| `lib/features/dashboard/presentation/screens/child_dashboard_screen.dart` | class `_D` (line 18–40) | 410× `Color(0xFF...)` → `AppColors.*` |
| `lib/features/dashboard/presentation/screens/dashboard_screen.dart` | class `_Palette`, `_R` (line 23–49) | ratusan literal `Color` |
| `lib/features/admin/presentation/screens/admin_dashboard_screen.dart` | `_adminPrimary = Color(0xFF880E4F)` (line 35) | `AppColors.primary` |
| `lib/features/admin/presentation/screens/admin_child_detail_screen.dart` | `_adminPrimary` duplikat | `AppColors.primary` |
| `lib/features/onboarding/presentation/screens/child_form_screen.dart` | class `_C` (line 20–32) | `AppColors.*` |
| `lib/features/onboarding/presentation/screens/edit_child_screen.dart` | class `_C` duplikat | `AppColors.*` |
| `lib/features/result/presentation/screens/result_screen.dart` | class `_RT` (line 19–37) | `AppColors.*` |
| `lib/features/auth/presentation/screens/login_screen.dart` | `_crimson/_magenta/_roseSoft/_cream/_fieldBorder/_divider` (line 37–48) | `AppColors.*` |
| `lib/features/auth/presentation/screens/register_screen.dart` | duplikat palette login | `AppColors.*` |

**Pola kerja** (berlaku untuk semua 9 file):
1. Buka file, identifikasi semua class private `_Palette`/`_D`/`_C`/`_RT` dan konstanta `Color(0xFFXXXXXX)` literal.
2. Hapus class private.
3. Add import: `import 'package:growmon_app/core/theme/app_colors.dart';` (cek path).
4. Replace satu per satu — `Color(0xFF880E4F)` → `AppColors.primary`, dst. Mapping lihat tabel referensi di bawah.
5. Jalankan `flutter analyze` per file.

**Tabel referensi penggantian** (diverifikasi dari eksplorasi):
- `Color(0xFF880E4F)` / `rose900` → `AppColors.primary`
- `Color(0xFFAD1457)` / `rose600` → `AppColors.primaryDark` (atau sesuai nama existing)
- `Color(0xFFFCE4EC)` / `rose100` → `AppColors.primaryContainer`
- `Color(0xFF2E2E2E)` / teks gelap → `AppColors.textPrimary`
- `Color(0xFF6B6B6B)` / teks abu → `AppColors.textSecondary`
- `Color(0xFFE0E0E0)` / border → `AppColors.divider`
- `Color(0xFFFAF7F2)` / bg cream → `AppColors.background`

**Verifikasi**:
- `flutter analyze` → 0 error.
- `flutter run` di Android emulator → buka setiap screen yang di-refactor, bandingkan visual dengan screenshot baseline (identical).
- Grep `Color(0xFF` di `lib/features/` harus turun drastis.

**Risiko & mitigasi**:
- Risiko: ada color yang **tidak ada** di `AppColors` (mungkin sedikit berbeda hue).
  - Mitigasi: cek dulu apakah tone identik. Jika beda, tambahkan konstanta baru ke `AppColors` (mis. `AppColors.surfaceWarm`) dengan komentar "for X screen" — JANGAN duplikat di screen.
- Risiko: `withOpacity` / `shade` value jadi rusak.
  - Mitigasi: gunakan `.withValues(alpha: ...)` atau `Color.lerp(AppColors.primary, AppColors.background, 0.5)` dan tambahkan named constant di `AppColors` jika dipakai di > 2 tempat.

---

## FASE 2 — Ekstrak Widget dari Screen Terbesar (3–5 hari)

**Tujuan**: pecah file screen > 1000 baris dengan mengekstrak inline widget ke folder `features/<fitur>/presentation/widgets/` (saat ini 4 folder masih kosong).

### 2A. Folder `admin/presentation/widgets/` (diaktifkan)

**File yang diekstrak dari `lib/features/admin/presentation/screens/admin_dashboard_screen.dart`** (2970 baris):
- `_StatCardData` (line 1495) → `lib/features/admin/presentation/widgets/models/stat_card_data.dart`
- `_AnimatedStatCard` → `lib/features/admin/presentation/widgets/animated_stat_card.dart`
- `_PieDonutChart` + `_PieDonutChartWithData` + `_PieDonutChartWrapper` → `lib/features/admin/presentation/widgets/charts/pie_donut_chart.dart`
- `_BarStatusPerKota` → `lib/features/admin/presentation/widgets/charts/bar_status_chart.dart`
- `_HorizontalBarComparison` → `lib/features/admin/presentation/widgets/charts/horizontal_bar.dart`
- `_LegendDot` → `lib/features/admin/presentation/widgets/charts/legend_dot.dart`
- `_SkeletonRow` + `_ShimmerBox` → `lib/features/admin/presentation/widgets/skeleton_row.dart`
- `_StatusBadge` → `lib/features/admin/presentation/widgets/status_badge.dart`
- `_DropdownField` → perlu dibandingkan dengan `AppDropdown` (shared), jika lebih advance, pindahkan ke `shared/widgets/app_dropdown.dart` dan upgrade.

**Estimasi reduksi**: 2970 → ~1500 baris.

**File yang diekstrak dari `lib/features/admin/presentation/screens/admin_child_detail_screen.dart`** (2135 baris):
- `_VaccineInfo` → `lib/features/admin/presentation/widgets/models/vaccine_info.dart` (atau `data/models/`).
- Vaccine list tile widget → `lib/features/admin/presentation/widgets/vaccine_tile.dart`.

### 2B. Folder `growth/presentation/widgets/` (diaktifkan)

**File yang diekstrak dari `lib/features/growth/presentation/screens/growth_chart_screen.dart`** (2162 baris):
- `_ZInfo` → `lib/features/growth/data/models/zscore_info.dart`.
- Chart wrappers (jika ada) → `lib/features/growth/presentation/widgets/`.

### 2C. Folder `dashboard/presentation/widgets/` (sudah ada, ditambah)

**File yang diekstrak dari `lib/features/dashboard/presentation/screens/dashboard_screen.dart`** (3173 baris):
- `_HeroSection`, `_HeroSkeleton`, `_BodySkeleton` → `lib/features/dashboard/presentation/widgets/hero/`
- `_ChildrenListSection`, `_ChildVerticalCard` → `lib/features/dashboard/presentation/widgets/children/`
- `_AgeBasedGuideSection`, `_AgeFilteredMpasiSection`, `_NutritionMenuSection`, `_MpasiCardWidget` → `lib/features/dashboard/presentation/widgets/nutrition/`
- `_PuskesmasSection`, `_FacilityCard` → `lib/features/dashboard/presentation/widgets/facility/`
- `_ToggleTab`, `_SectionHeader`, `_ProfileIncompleteBanner`, `_ChildAddedSuccessPopup` → `lib/features/dashboard/presentation/widgets/common/`

**File yang diekstrak dari `lib/features/dashboard/presentation/screens/child_dashboard_screen.dart`** (3532 baris):
- `_SectionTitle`, `_StatusCard`, `_CompactStatusCard` → `common/`
- `_QuickActionTile`, `_AnimatedButton` → `actions/`
- `_ImmunizationBadge` → `immunization/`
- `_CircularProgress`, `_ServiceCard` → `health/`
- `_AnimatedBackButton`, `_AnimatedIconButton`, `_AnimatedBlob` → `common/animated/`
- `_ChildSuccessPopup` → `common/`

### 2D. Folder `profile/presentation/widgets/` (diaktifkan)

**File yang diekstrak dari `lib/features/profile/presentation/screens/profile_screen.dart`** (318+ baris, 18+ inline widget):
- `_SliverProfileHeader`, `_ProfileAvatar`, `_VerifiedBadge` → `header/`
- `_SectionLabel`, `_InfoCard`, `_SosialEkonomiCard`, `_EkonMiniCard`, `_AkunCard` → `cards/`
- `_RoundedCard`, `_CardDivider`, `_InfoRow` → `common/`
- `_ConfirmDialog`, `_DeleteWithPasswordDialog` → `dialogs/`
- `_ErrorView`, `_ProfileSkeleton` → `states/`

### 2E. Folder `kpsp/presentation/widgets/` (diaktifkan)

**File yang diekstrak dari `lib/features/kpsp/presentation/screens/*`**: identifikasi inline widget, pindahkan ke folder ini.

**Pola kerja** (generic untuk semua 2A–2E):
1. Identifikasi class inline (semua yang ber-prefix `_` di file screen).
2. Untuk setiap class: tentukan masuk folder mana (sesuai sub-domain di atas).
3. **Untuk widget**: buat file baru dengan widget publik (hapus prefix `_`), extract class + import yang relevan.
4. **Untuk data class**: pisahkan dari widget ke `models/` sub-folder (lihat Fase 5).
5. Replace definisi di screen file dengan `import` + penggunaan widget publik.
6. Jalankan `flutter analyze`.

**Verifikasi**:
- `flutter analyze` 0 error.
- `wc -l` sebelum/sesudah untuk 9 file screen target — minimal 30% reduksi.
- `flutter run` → visual identical.

**Risiko**:
- Risiko: widget punya dependency ke BuildContext/screen state (bukan pure).
  - Mitigasi: ekstrak sebagai `class` publik yang menerima data via constructor parameters, **bukan** referensi ke `State` screen.
- Risiko: shared widget bentrok dengan `AppButton`/`AppCard` (shared).
  - Mitigasi: cek dulu apakah fungsinya bisa di-replace dengan shared widget — kalau bisa, pakai shared, **bukan** ekstrak ke folder fitur.

---

## FASE 3 — Bungkus Direct Firebase Call dengan Repository (2–3 hari)

**Tujuan**: UI layer tidak pernah panggil `FirebaseFirestore.instance` / `FirebaseAuth.instance` langsung. Semua lewat `*Repository` (abstract di `domain/`, impl di `data/`).

**File yang dimodifikasi**:

### 3A. Auth Module
**Screen yang melanggar**:
- `lib/features/auth/presentation/screens/login_screen.dart` (line 74, 94, 106, 179) — `_navigateByRole()` query `FirebaseFirestore.instance.collection('parents').doc(uid).get()`.
- `lib/features/auth/presentation/screens/splash_screen.dart` — Firebase auth + Firestore.
- `lib/features/auth/presentation/providers/auth_provider.dart:43-59` — `childrenProvider` query `FirebaseFirestore.instance.collection('children').snapshots()` langsung.

**Aksi**:
1. Di `lib/features/auth/domain/auth_repository.dart`, tambah method abstract:
   ```dart
   Future<String?> getUserRole(String uid);
   Stream<List<ChildModel>> watchChildren(String parentId);
   ```
2. Implementasi di `lib/features/auth/data/auth_repository_impl.dart`.
3. Update `auth_provider.dart`: `childrenProvider` delegate ke `authRepository.watchChildren(parentId)`.
4. Update `login_screen.dart` & `splash_screen.dart`: ganti direct call dengan `ref.read(authRepositoryProvider).getUserRole(...)` via provider.

### 3B. Admin Module
**Screen yang melanggar**:
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart` (line 89, 96, 104) — `_checkUserData()` panggil `FirebaseAuth` + `FirebaseFirestore` langsung.
- `lib/features/admin/presentation/screens/admin_child_detail_screen.dart` — query Firestore langsung.

**Aksi**:
1. Tambah method di `lib/features/admin/domain/admin_repository.dart`:
   ```dart
   Future<bool> isCurrentUserAdmin();
   Future<List<AdminChildEntry>> fetchChildrenDetail({...});
   ```
2. Implementasi di `lib/features/admin/data/admin_repository_impl.dart`.
3. Update screen: panggil via `ref.read(adminRepositoryProvider).isCurrentUserAdmin()`.

### 3C. Profile Module
**Screen yang melanggar**:
- `lib/features/profile/presentation/screens/profile_screen.dart:62` — `FirebaseAuth.instance.currentUser?.email`.
- Email verification screens: `email_verification_screen.dart`, `verify_pending_email_screen.dart`, `verify_email_change_screen.dart`, `revert_email_change_screen.dart`, `change_email_screen.dart`.
- `reset_password_confirm_screen.dart`.

**Aksi**:
1. Tambah method di `lib/features/profile/domain/profile_repository.dart` (atau reuse `auth_repository.dart` jika overlap):
   ```dart
   String? getCurrentUserEmail();
   Future<void> requestEmailChange(String newEmail);
   ```
2. Implementasi di `data/*_repository_impl.dart`.
3. Update screen: panggil via provider, hapus import `firebase_auth` & `cloud_firestore` dari screen.

### 3D. Notifikasi & Misc
- `lib/features/dashboard/presentation/screens/notification_screen.dart` — Firestore query langsung.
- `lib/features/dashboard/presentation/widgets/notification_permission_sheet.dart` (perlu dicek).

**Pola kerja** (generic):
1. Grep `FirebaseFirestore.instance|FirebaseAuth.instance` di `lib/features/<fitur>/presentation/` → list semua pelanggaran.
2. Untuk setiap pelanggaran: identifikasi **apa** yang diambil (data user, role, list children, dll).
3. Tambah method abstract di `<fitur>/domain/<fitur>_repository.dart`.
4. Implementasi di `<fitur>/data/<fitur>_repository_impl.dart` (pakai `FirebaseFirestore.instance` di sini, **bukan** di screen).
5. Expose via Riverpod provider (cek `<fitur>/presentation/providers/`).
6. Update screen: hapus import Firebase SDK, ganti call dengan `ref.read(...).method()`.
7. Verifikasi `grep -r "Firebase" lib/features/<fitur>/presentation/` → harusnya 0 hasil (kecuali file yang memang jadi wrapper Firebase, mis. `splash` yang delegate ke repository).

**Verifikasi**:
- `flutter analyze` 0 error.
- `grep -r "FirebaseFirestore\|FirebaseAuth" lib/features/*/presentation/screens/` → 0 hasil.
- `flutter run` → semua flow login, register, role-check, profile edit, verifikasi email tetap berfungsi identik.

**Risiko**:
- Risiko: logic di screen ternyata unik dan sulit di-abstract.
  - Mitigasi: kalau memang tidak masuk akal jadi repository method (mis. one-off UI helper), boleh tinggalkan **tapi** harus terdokumentasi di header file.
- Risiko: breaking change di banyak tempat sekaligus.
  - Mitigasi: eksekusi per-fitur (3A dulu, lalu 3B, 3C, 3D) — git commit per sub-fitur.

---

## FASE 4 — Adopt Shared Widget Konsisten (1–2 hari)

**Tujuan**: stop menulis inline button/textfield/dropdown di screen; selalu pakai `lib/shared/widgets/`.

**File yang akan dimodifikasi** (yang masih punya inline widget):
- `lib/features/auth/presentation/screens/login_screen.dart` (line 198–204 — `FilledButton.styleFrom(backgroundColor: Color(0xFF880E4F), ...)`).
- `lib/features/auth/presentation/screens/register_screen.dart` (sama).
- `lib/features/onboarding/presentation/screens/child_form_screen.dart` — form input.
- `lib/features/growth/presentation/screens/growth_input_screen.dart` (1412 baris).
- `lib/features/kpsp/presentation/screens/*` — kuesioner form.
- Semua 9 screen > 1000 baris (cek inline form/button).

**Pola kerja**:
1. Grep `FilledButton|ElevatedButton|TextFormField|TextField|DropdownButtonFormField` di `lib/features/`.
2. Cek apakah ada varian `AppButton`/`AppTextField`/`AppDropdown` di `lib/shared/widgets/`.
3. Jika ada: replace inline dengan shared widget.
4. Jika shared widget **kurang fitur** (mis. `AppDropdown` tidak support `FormField` validation):
   - Upgrade shared widget, **bukan** duplikat inline.
   - Tambahkan parameter opsional, test kompatibilitas dengan caller yang sudah ada.

**Verifikasi**:
- `grep -r "FilledButton\|ElevatedButton\b" lib/features/` → minimal 80% reduksi.
- `flutter run` → cek form login, register, growth input — identik secara visual & fungsional.

**Risiko**:
- Shared widget yang ada tidak fit untuk semua use case (mis. perlu icon button dengan ukuran custom).
  - Mitigasi: tambah parameter `size: AppButtonSize.small|medium|large` di `AppButton`, **bukan** buat widget baru.

---

## FASE 5 — Ekstrak Inline Data Class ke Model (1–2 hari)

**Tujuan**: data class yang saat ini nyangkut di file screen, dipindah ke folder `models/` yang sesuai.

**File yang diekstrak**:

| Source (file screen) | Class | Tujuan |
|----------------------|-------|--------|
| `lib/features/dashboard/presentation/screens/dashboard_screen.dart:1748-1773` | `_AgeGroup`, `_DayMenu`, `_Meal` | `lib/features/dashboard/data/models/nutrition_menu.dart` (atau `shared/models/` jika dipakai lintas fitur) |
| `lib/features/dashboard/presentation/widgets/tips_hari_ini_card.dart:3` | `Tip` | `lib/features/dashboard/data/models/tip.dart` |
| `lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart:13` | `FaskesItem` | `lib/features/dashboard/data/models/faskes_item.dart` |
| `lib/features/admin/presentation/screens/admin_dashboard_screen.dart:1495` | `_StatCardData` | `lib/features/admin/data/models/stat_card_data.dart` (sudah ada wrapper di Fase 2A) |
| `lib/features/admin/presentation/screens/admin_child_detail_screen.dart:29` | `_VaccineInfo` | `lib/features/admin/data/models/vaccine_info.dart` |
| `lib/features/growth/presentation/screens/growth_chart_screen.dart:1955` | `_ZInfo` | `lib/features/growth/data/models/zscore_info.dart` |

**Pola kerja**:
1. Buat file model di folder yang sesuai (lihat tabel).
2. Hapus prefix `_` (jadi public class).
3. Tambahkan constructor + `toJson`/`fromJson` jika relevan.
4. Update screen: import model, hapus definisi inline.

**Verifikasi**:
- `grep -r "^class _" lib/features/*/presentation/screens/` → minimal 50% reduksi.
- `flutter analyze` 0 error.
- `flutter run` → identik.

**Risiko**: rendah. Model extraction biasanya straightforward.

---

## Fase Eksekusi & Urutan

Karena ada **dependency antar fase**, eksekusi harus berurutan:

1. **FASE 0** — Audit baseline (wajib).
2. **FASE 1** — Color consolidation (Quick Win, dampak visual minimal, baseline untuk fase lain).
3. **FASE 2** — Ekstrak widget (depend pada Fase 1 karena beberapa inline widget referensi color private; setelah Fase 1, `AppColors` jadi basisnya).
4. **FASE 5** — Ekstrak data class (bisa paralel dengan Fase 2, depend lemah).
5. **FASE 4** — Adopt shared widget (depend pada Fase 2 karena beberapa shared widget mungkin masih kurang fitur, baru di-upgrade setelah widget lain diekstrak).
6. **FASE 3** — Repository boundary (independen, tapi eksekusi terakhir karena menyentuh behavior flow — perlu test lebih seksama).

**Justifikasi urutan**: mulai dari yang **paling tidak berisiko** (Fase 1 = purely cosmetic) ke yang **paling berisiko** (Fase 3 = menyentuh alur login/role). Kalau中途 gagal di fase akhir, hasil fase awal sudah tetap valuable.

---

## Estimasi Dampak

| Fase | File tersentuh | Baris berkurang (estimasi) | Risiko |
|------|--------------|---------------------------|--------|
| 0 | - | - | 0 |
| 1 | 9 screen | 0 (reorganisasi) | Rendah |
| 2 | 9 screen + ~30 widget baru | ~3000 baris dari screen | Sedang |
| 3 | 10+ screen + 4-5 repository | ~500 baris | Sedang-Tinggi |
| 4 | 15+ screen | ~200 baris | Rendah |
| 5 | 6+ screen + 6 model baru | ~300 baris | Rendah |

**Total screen reduction**: dari total ~17.000 baris (9 screen) menjadi ~12.000 baris (–30%).

---

## Verifikasi End-to-End (setelah semua fase)

1. `flutter analyze` → **0 error, 0 warning**.
2. `flutter test` → semua test pass (atau buat test smoke minimal untuk repository jika belum ada).
3. `flutter run` di Android emulator:
   - Splash → login → register flow.
   - Tambah anak → child dashboard (3532 baris) — cek semua section, animasi, popup.
   - KPSP kuesioner → submit → result screen.
   - Growth input → growth chart (2162 baris) — cek visualisasi.
   - Admin login → admin dashboard (2970 baris) — cek chart, filter, table.
   - Profile → edit email → verifikasi flow.
   - Toggle offline → cek `OfflineBlockDialog` muncul.
4. Screenshot comparison sebelum/sesudah untuk 9 screen target — harus pixel-identical.
5. `wc -l` per file screen target — harus turun minimal 30%.
6. `grep -r "FirebaseFirestore\|FirebaseAuth" lib/features/*/presentation/screens/` → **0 hasil**.
7. `grep -r "class _" lib/features/*/presentation/screens/` → turun signifikan (idealnya hanya untuk class private widget yang masih inline lokal).
8. Code review manual: setiap perubahan brand color hanya butuh edit 1 file (`AppColors`).

---

## File Kritis yang Akan Disentuh

- `lib/core/theme/app_colors.dart` — tambah constant jika ada color baru yang belum ada.
- `lib/shared/widgets/` — upgrade `app_button.dart`, `app_text_field.dart`, `app_dropdown.dart` jika fitur kurang.
- `lib/features/auth/{domain,data,presentation}/` — refactor auth flow.
- `lib/features/admin/{domain,data,presentation}/` — refactor admin module.
- `lib/features/profile/presentation/screens/` — refactor profile & email verification.
- 9 screen target di Fase 2 (path详见 atas).

---

## Prinsip Refactor

1. **Zero behavior change** — refactor murni, UX harus identik.
2. **Incremental & reversible** — tiap sub-fase di-commit terpisah; kalau ada masalah, revert hanya fase itu.
3. **Pakai utilitas yang sudah ada** — `AppColors`, `AppSpacing`, `AppTypography`, `AppButton`, `AppTextField`, `OfflineBlockDialog`, **jangan** duplikat.
4. **Repository boundary** — UI tidak pegang Firebase SDK; semua lewat `*Repository` (abstract → impl).
5. **Riverpod sebagai DI** — pakai `Provider`/`StreamProvider`/`FutureProvider` yang sudah ada; jangan tambah DI framework lain (Hilt/GetIt).
6. **Test checkpoint per fase** — `flutter analyze` + smoke test manual.
