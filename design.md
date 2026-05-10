# 🎨 DESIGN.MD — Panduan Desain & Struktur Aplikasi Pemantauan Tumbuh Kembang Anak

> Dokumen ini adalah referensi tunggal untuk semua keputusan desain. Vibe coding dimulai dari sini.

---

## 🌈 Design Philosophy

**"Warm, Trustworthy, Empowering"**

Ibu yang menggunakan aplikasi ini sedang dalam momen penuh emosi — pertumbuhan anak adalah prioritas utama. UI harus:
- **Hangat & Feminin** → Soft pink lembut, terasa personal dan dekat seperti teman sesama bunda
- **Jelas** → Hierarki informasi sangat tegas, tidak membingungkan
- **Cepat** → Skeleton loading, tidak pernah blank screen
- **Aman** → Error selalu ada solusinya, tidak ada dead-end

> 🎨 **Tema Visual:** Soft Pink Edition — Palet pink lembut (#F06292) sebagai primary, deep pink/magenta (#E91E8C) sebagai aksen, dengan teal (#06D6A0) sebagai kontras segar. Background warm pinkish-white (#FFF8FA).

---

## 🎨 Design Tokens

### Color Palette

```dart
// lib/core/theme/app_colors.dart

class AppColors {
  // Primary — Soft Pink (kehangatan, feminin, kepercayaan)
  static const Color primary          = Color(0xFFF06292);  // Soft pink utama
  static const Color primaryLight     = Color(0xFFF48FB1);  // Hover state (medium pink)
  static const Color primaryDark      = Color(0xFFE91E8C);  // Pressed state (deep pink/magenta)
  static const Color primaryContainer = Color(0xFFFCE4EC);  // Background card primary (light pink)

  // Secondary — Teal (kontras segar, data kesehatan)
  static const Color secondary          = Color(0xFF06D6A0);  // Teal
  static const Color secondaryLight     = Color(0xFF5DE8C3);
  static const Color secondaryContainer = Color(0xFFE6FBF6);

  // Accent — Deep Rose (milestone, pencapaian)
  static const Color accent          = Color(0xFFAD1457);  // Deep rose/fuchsia
  static const Color accentContainer = Color(0xFFFCE4EC);  // Light pink

  // Semantic Colors
  static const Color success    = Color(0xFF4CAF50);  // Gizi baik
  static const Color warning    = Color(0xFFF06292);  // Gizi kurang / meragukan (pink)
  static const Color error      = Color(0xFFE91E8C);  // Gizi buruk / penyimpangan (deep pink)
  static const Color info       = Color(0xFF06D6A0);  // Informasi netral (teal)

  // Neutral (warm pinkish undertone)
  static const Color background  = Color(0xFFFFF8FA);  // Background app (warm pinkish white)
  static const Color surface     = Color(0xFFFFFFFF);  // Card surface
  static const Color surfaceAlt  = Color(0xFFFFF0F5);  // Input background (pale pink)
  static const Color divider     = Color(0xFFF5D0DC);  // Rosy divider
  static const Color border      = Color(0xFFEDB8CC);  // Rosy border

  // Text (warm dark tones)
  static const Color textPrimary   = Color(0xFF2C1A22);  // Heading utama (warm dark)
  static const Color textSecondary = Color(0xFF5A3B48);  // Subtext, label (warm mid)
  static const Color textHint      = Color(0xFF9E7D89);  // Placeholder (warm soft)
  static const Color textOnPrimary = Color(0xFFFFFFFF);  // Teks di atas warna primary

  // Z-Score Reference Lines (grafik WHO)
  static const Color zScore_minus3  = Color(0xFFE91E8C);  // -3SD deep pink
  static const Color zScore_minus2  = Color(0xFFF06292);  // -2SD soft pink
  static const Color zScore_median  = Color(0xFF4CAF50);  // Median hijau
  static const Color zScore_plus2   = Color(0xFFF06292);  // +2SD soft pink
  static const Color zScore_plus3   = Color(0xFFE91E8C);  // +3SD deep pink
  static const Color zScore_data    = Color(0xFF06D6A0);  // Titik data anak (teal)
}
```

### Typography

```dart
// lib/core/theme/app_typography.dart
// Font: Plus Jakarta Sans (Google Fonts)

class AppTypography {
  static const String fontFamily = 'PlusJakartaSans';

  // Display — Heading besar (welcome screen, nama anak)
  static const TextStyle displayLarge  = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2);
  static const TextStyle displayMedium = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.3);

  // Headline — Judul halaman, judul section
  static const TextStyle headlineLarge  = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle headlineMedium = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle headlineSmall  = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4);

  // Body — Konten teks utama
  static const TextStyle bodyLarge  = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5);
  static const TextStyle bodyMedium = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5);
  static const TextStyle bodySmall  = TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5);

  // Label — Badge, chip, tombol
  static const TextStyle labelLarge  = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.3);
  static const TextStyle labelMedium = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.3);
  static const TextStyle labelSmall  = TextStyle(fontSize: 10, fontWeight: FontWeight.w500, height: 1.3, letterSpacing: 0.5);
}
```

### Spacing & Sizing

```dart
// lib/core/theme/app_spacing.dart

class AppSpacing {
  static const double xs    = 4.0;
  static const double sm    = 8.0;
  static const double md    = 12.0;
  static const double lg    = 16.0;
  static const double xl    = 20.0;
  static const double xxl   = 24.0;
  static const double xxxl  = 32.0;
  static const double huge  = 48.0;
  
  // Padding screen
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0);
  static const EdgeInsets cardPadding   = EdgeInsets.all(16.0);
  static const EdgeInsets sectionSpacing = EdgeInsets.only(bottom: 20.0);
}

class AppRadius {
  static const double sm   = 8.0;
  static const double md   = 12.0;
  static const double lg   = 16.0;
  static const double xl   = 20.0;
  static const double full = 100.0;  // Pill shape
}
```

### Shadows & Elevation

```dart
class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x08000000), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> elevated = [
    BoxShadow(color: Color(0x1AF06292), blurRadius: 16, offset: Offset(0, 4)),  // pink glow
    BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x33F06292), blurRadius: 12, offset: Offset(0, 4)),  // pink glow
  ];
}
```

---

## 🧩 Component Library

### 1. AppButton

```dart
// Varian: primary, secondary, outlined, ghost, destructive

// Primary (CTA utama)
AppButton.primary(
  label: 'Mulai Pantau',
  onPressed: () {},
  // → Background: primary, Text: white, Shadow: button shadow
  // → Height: 52dp, BorderRadius: 14dp, Full width
  // → Loading state: CircularProgressIndicator putih di tengah
)

// Secondary (aksi pendukung)
AppButton.secondary(label: 'Kembali', onPressed: () {})
// → Background: primaryContainer (light pink), Text: primaryDark (deep pink)

// Outlined (aksi opsional)
AppButton.outlined(label: 'Lewati', onPressed: () {})
// → Border: primary, Background: transparent

// Icon Button
AppButton.icon(icon: Icons.add, label: 'Tambah Anak', onPressed: () {})
```

**JANGAN gunakan** ElevatedButton default Flutter. Selalu pakai `AppButton`.

---

### 2. AppTextField

```dart
AppTextField(
  label: 'Nama Lengkap',
  hint: 'Masukkan nama ibu',
  controller: controller,
  validator: (v) => ...,
  prefixIcon: Icons.person_outline,
  // → Background: surfaceAlt (pale pink, bukan putih polos)
  // → Border: transparent saat normal, primary (soft pink) saat focus
  // → Border merah + ikon error saat invalid
  // → Label float ke atas saat ada isi
  // → Height: 56dp
)
```

**Aturan Desain TextField:**
- Tidak ada `OutlineInputBorder` bawaan — gunakan container dengan `BoxDecoration`
- Label selalu ada (tidak hanya placeholder)
- Error message muncul di bawah field dengan animasi fade-in
- Suffix icon bisa hapus isi (clear button) jika field sudah diisi

---

### 3. AppCard

```dart
// Card Standar
AppCard(
  child: ...,
  // → Background: surface, Shadow: card, Radius: 16dp, Padding: 16dp
)

// Card dengan header warna
AppCard.colored(
  headerColor: AppColors.primaryContainer,  // light pink (#FCE4EC)
  title: 'Status Gizi',
  icon: Icons.monitor_weight_outlined,
  child: ...,
)

// Card Status (dengan badge warna di kiri)
AppCard.status(
  statusColor: AppColors.success,   // atau warning, error
  title: 'Gizi Baik',
  child: ...,
)
```

---

### 4. StatusChip

```dart
StatusChip(label: 'Gizi Baik',   status: ChipStatus.good)    // teal (#06D6A0)
StatusChip(label: 'Gizi Kurang', status: ChipStatus.warning)  // soft pink (#F06292)
StatusChip(label: 'Gizi Buruk',  status: ChipStatus.danger)   // deep pink (#E91E8C)
StatusChip(label: 'Sesuai',      status: ChipStatus.info)     // teal (#06D6A0)
```

Ukuran: padding horizontal 10dp, vertical 4dp, radius full, font labelSmall bold.

---

### 5. AppDropdown

```dart
AppDropdown<String>(
  label: 'Pendidikan Terakhir',
  items: ['SD', 'SMP', 'SMA/SMK', 'D3', 'S1', 'S2', 'S3'],
  value: selectedValue,
  onChanged: (v) => setState(() => selectedValue = v),
  // → Tampilan sama seperti AppTextField tapi ada suffix ikon arrow
  // → Bukan DropdownButtonFormField default — buat custom dengan showModalBottomSheet
  // → Modal bottom sheet dengan list pilihan + checkmark pada yang terpilih
)
```

**JANGAN** gunakan `DropdownButtonFormField` bawaan Flutter — tidak konsisten dengan desain.

---

### 6. AppRadioGroup

```dart
// GANTI radio button bawaan dengan pill selector
AppPillSelector<String>(
  label: 'Jenis Kelamin',
  options: [
    PillOption(value: 'L', label: 'Laki-laki', icon: Icons.male),
    PillOption(value: 'P', label: 'Perempuan', icon: Icons.female),
  ],
  selected: selectedGender,
  onChanged: (v) => setState(() => selectedGender = v),
  // → Dua pill sejajar full width
  // → Terpilih: background primary (soft pink), text putih
  // → Tidak terpilih: background surfaceAlt (pale pink), text textSecondary
  // → Animasi slide saat ganti pilihan
)
```

---

### 7. AppCheckboxGroup

```dart
// Untuk imunisasi — checklist dengan ikon centang custom
AppCheckboxList(
  label: 'Status Imunisasi',
  items: ['BCG', 'DPT 1', 'DPT 2', ...],
  selected: selectedImunisasi,
  onChanged: (items) => setState(() => selectedImunisasi = items),
  // → Grid 3 kolom pada layar normal
  // → Setiap item: rounded square dengan checkmark animasi
)
```

---

### 8. SkeletonLoader

```dart
// Gunakan shimmer effect (package: shimmer)
SkeletonCard(height: 120)     // Placeholder saat card loading
SkeletonText(width: 200)      // Placeholder teks
SkeletonAvatar(size: 48)      // Placeholder avatar/icon
```

---

### 9. ProgressStepper

```dart
// Untuk form multi-tahap
AppStepper(
  currentStep: 1,
  totalSteps: 3,
  labels: ['Data Pribadi', 'Pendidikan', 'Alamat'],
  // → Titik bulat + garis connector
  // → Selesai: ikon centang hijau
  // → Aktif: titik primary + label bold
  // → Pending: titik abu, label normal
)
```

---

### 10. AppFooter

```dart
AppFooter()
// → Menampilkan logo Kemenkes dan ilustrasi lain di bagian bawah screen
// → Background light pink (#FFF5F7) dengan border tipis
// → Digunakan di layar utama, auth, dan screen lain yang butuh branding
```

---

## 📱 Screen Specifications

### 1. Welcome Screen

```
Layout: Column, full screen, no scroll
Background: Gradient diagonal #FFF8FA → #FCE4EC (warm pink)

┌─────────────────────────────┐
│  Logo kecil pojok kiri atas │  padding top: safeArea + 16
│                             │
│   [Ilustrasi SVG]           │  height: 40% layar
│   Bunda & Bayi, pink tone   │
│                             │
│   Sistem Pemantauan         │  displayMedium, textPrimary
│   Tumbuh Kembang Anak       │
│                             │
│   Pantau pertumbuhan dan    │  bodyMedium, textSecondary
│   perkembangan anak...      │  max 4 baris
│                             │
│   [••○]  Fitur highlights   │  3 chip fitur kecil
│   Grafik WHO  KPSP  Gizi    │
│                             │
│   ┌─────────────────────┐   │  
│   │   Mulai Pantau  →   │   │  AppButton.primary (pink gradient)
│   └─────────────────────┘   │
│                             │
│   Sudah punya akun? Masuk   │  textSecondary + link primaryDark
└─────────────────────────────┘
```

---

### 2. Register & Login Screen

```
Layout: SingleChildScrollView, keyboard-aware

┌─────────────────────────────┐
│  ← Kembali                  │
│                             │
│       [Logo icon.png]       │  Lingkaran 80x80
│                             │
│   Masuk ke Akun             │  headlineLarge
│   Masukkan detail akun...   │  bodyMedium, textSecondary
│                             │
│   ┌─────────────────────┐   │
│   │ 📧 Email / No. HP   │   │  AppTextField
│   └─────────────────────┘   │
│   ┌─────────────────────┐   │
│   │ 🔒 Password         │   │  + toggle show/hide
│   └─────────────────────┘   │
│                             │
│   Lupa Password?            │  Hyperlink
│                             │
│   ┌─────────────────────┐   │
│   │       Masuk         │   │  AppButton.primary
│   └─────────────────────┘   │
│                             │
│   Atau masuk dengan Google  │
│                             │
│   Belum punya akun? Daftar  │  Hyperlink
│                             │
│   [ AppFooter Kemenkes ]    │
└─────────────────────────────┘
```

---

### 3. Form Identitas Orang Tua (Multi-step)

```
AppStepper di atas (1 → 2 → 3)
Animasi slide horizontal antar step

TAHAP 1: Data Pribadi
- AppTextField: Nama Lengkap
- AppTextField type number: Umur (tahun)
- AppTextField: Suku/Etnis
- Tombol "Lanjutkan →"

TAHAP 2: Pendidikan & Pekerjaan
- AppDropdown: Pendidikan Terakhir
- AppTextField: Pekerjaan
- AppDropdown: Penghasilan per Bulan
- Tombol "← Kembali" | "Lanjut →"

TAHAP 3: Alamat
- AppTextField multiline: Alamat Lengkap (min 3 baris)
- AppTextField: Kota/Kabupaten
- AppDropdown: Provinsi (semua provinsi Indonesia)
- Tombol "← Kembali" | "Simpan & Lanjut ✓"
```

---

### 4. Form Identitas Anak

```
Header: "Data Anak" + ikon bayi
Progress: Linear indicator (tidak numbered stepper)

- AppTextField: Nama Anak
- AppDatePicker: Tanggal Lahir (custom bottom sheet, tidak dialog default)
- AppPillSelector: Jenis Kelamin (Laki-laki | Perempuan)
- AppTextField: Tempat Lahir
- AppPillSelector: Jenis Persalinan (Normal | Caesar | Lainnya)
  - Jika "Lainnya" dipilih: muncul TextField "Sebutkan:"
- AppCheckboxList: Status Imunisasi (grid 3 kolom)
  BCG | DPT 1 | DPT 2
  DPT 3 | Polio 1 | Polio 2
  Polio 3 | Polio 4 | Campak
- Tombol "Simpan Data Anak ✓"
```

---

### 5. Dashboard

```
AppBar: transparent, judul "Growmon" + avatar profil
Background: gradient tipis dari primary/10% (pink) ke transparent

┌─────────────────────────────┐
│  Halo, Ibu [Nama]! 👶       │  headlineMedium
│  Pantau si kecil hari ini   │  bodyMedium, textSecondary
│                             │
│  ┌───────────────────────┐  │
│  │ Pilih Anak:           │  │  Chip selector horizontal scroll
│  │ [Anak 1] [Anak 2] [+] │  │  + tombol tambah anak
│  └───────────────────────┘  │
│                             │
│  ┌───────────────────────┐  │  AppCard (info anak aktif)
│  │ 👶 Nama Anak          │  │
│  │ Usia: 12 bulan        │  │  
│  │ Lahir: DD MMM YYYY    │  │
│  └───────────────────────┘  │
│                             │
│  ┌──────────┐ ┌──────────┐  │  2 kolom card kecil
│  │ Status   │ │Perkemba- │  │
│  │ Gizi     │ │ngan      │  │
│  │ Gizi Baik│ │ Sesuai   │  │  StatusChip di dalamnya
│  │ BB: 10kg │ │ KPSP 9/9 │  │
│  └──────────┘ └──────────┘  │
│                             │
│  Menu Utama                 │  headlineSmall
│                             │
│  ┌──────────┐ ┌──────────┐  │  Grid 2x2
│  │ 📏       │ │ 📊       │  │
│  │ Input    │ │ Grafik   │  │
│  │ Data     │ │Pertumbu- │  │
│  │          │ │  han     │  │
│  └──────────┘ └──────────┘  │
│  ┌──────────┐ ┌──────────┐  │
│  │ 📋       │ │ 💡       │  │
│  │ Isi KPSP │ │ Hasil &  │  │
│  │          │ │ Rekomen- │  │
│  │          │ │  dasi    │  │
│  └──────────┘ └──────────┘  │
└─────────────────────────────┘

Grid menu: AppCard dengan ikon besar (48dp) di tengah atas,
label di bawah, tap ripple effect, shadow elevated.
```

---

### 6. Form Input Data Pertumbuhan

```
AppBar: "Input Data Pertumbuhan" + tombol riwayat

┌─────────────────────────────┐
│  Tanggal: [DD/MM/YYYY] 📅   │  Date picker row
│  Usia saat ini: 12 bulan    │  Otomatis hitung
│                             │
│  ┌─────────────────────┐    │
│  │ ⚖️ Berat Badan (kg) │    │  AppTextField type decimal
│  └─────────────────────┘    │
│  ┌─────────────────────┐    │
│  │ 📏 Tinggi Badan (cm)│    │
│  └─────────────────────┘    │
│  ┌─────────────────────┐    │
│  │ 🔵 Lingkar Kepala   │    │
│  │    (cm)             │    │
│  └─────────────────────┘    │
│                             │
│  ┌─────────────────────┐    │  AppButton.primary
│  │   🔍 Analisis Data  │    │
│  └─────────────────────┘    │
│                             │
│  ▾ Panduan Pengukuran       │  Expandable card
│  ─────────────────────────  │
│  ⚖️ Berat Badan             │
│  Timbang tanpa pakaian...   │
│  📏 Tinggi Badan            │
│  Ukur dengan anak...        │
│  🔵 Lingkar Kepala          │
│  Ukur melingkar...          │
│                             │
│  📋 Referensi Nilai Normal  │  AppCard.colored
│  Usia: 12 bulan, Laki-laki  │
│  BB: 8.9 – 12.0 kg          │
│  TB: 71.0 – 80.5 cm         │
│  LK: 43.0 – 47.5 cm         │
└─────────────────────────────┘
```

---

### 7. Halaman Grafik Pertumbuhan

```
AppBar: "Grafik Pertumbuhan" + tombol filter

┌─────────────────────────────┐
│  [3 Bln] [6 Bln] [Semua]   │  Toggle chip filter
│                             │
│  ┌───────────────────────┐  │  AppCard.status
│  │ BB/Umur   Z: -0.5     │  │  statusColor = success
│  │ [Gizi Baik ✓]         │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ TB/Umur   Z: -1.2     │  │
│  │ [Normal ✓]            │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ BB/TB     Proporsional│  │
│  │ [Gizi Baik ✓]         │  │
│  └───────────────────────┘  │
│                             │
│  Grafik BB/Umur             │  headlineSmall
│  ┌───────────────────────┐  │
│  │  [fl_chart LineChart] │  │  height: 220dp
│  │  5 garis referensi    │  │  interaktif, tap titik = tooltip
│  │  + 1 garis data anak  │  │
│  └───────────────────────┘  │
│  Legend: ── -3SD ── -2SD    │  Row legend kecil berwarna
│          ── Median ── data  │
│                             │
│  Grafik TB/Umur             │
│  ┌───────────────────────┐  │
│  │  [fl_chart LineChart] │  │
│  └───────────────────────┘  │
└─────────────────────────────┘
```

---

### 8. Halaman KPSP

```
AppBar: "Evaluasi KPSP"

┌─────────────────────────────┐
│  Evaluasi Perkembangan Anak │  headlineLarge
│  Usia anak: 12 bulan        │  bodyMedium, textSecondary
│                             │
│  PROGRESS PENGISIAN 8/10    │  LinearProgressIndicator
│                             │
│  ┌───────────────────────┐  │  AppCard current question
│  │  [Gambar Ilustrasi]   │  │  (Hanya untuk usia 6 & 9 bulan)
│  │  (kpsp_6_8.png)       │  │
│  │                       │  │
│  │  Apakah anak dapat... │  │  headlineSmall, textPrimary
│  │  (domain: gerak halus)│  │  bodySmall, textSecondary
│  │                       │  │
│  │  ┌─────────┐          │  │  
│  │  │  ✓ Ya, sudah bisa  │  │  Pill Ya (teal bg)
│  │  └─────────┘          │  │  
│  │  ┌─────────┐          │  │
│  │  │  ✗ Tidak, belum    │  │  Pill Tidak (primary bg)
│  │  └─────────┘          │  │
│  └───────────────────────┘  │
│                             │
│  ← Sebelumnya   Berikutnya →│  Tombol navigasi antar soal
│                             │
│  (saat soal terakhir:)      │
│  ┌───────────────────────┐  │
│  │  Lihat Hasil          │  │  AppButton.primary
│  └───────────────────────┘  │
└─────────────────────────────┘
```

---

### 9. Halaman Hasil & Rekomendasi

```
AppBar: "Hasil & Rekomendasi" + tombol share

┌─────────────────────────────┐
│  Hasil Evaluasi             │  headlineLarge
│  Nama Anak (12 Bulan)       │  bodyMedium, textSecondary
│                             │
│  ┌───────────────────────┐  │  AppCard.colored (primaryContainer = #FCE4EC)
│  │ ⚖️ Status Gizi        │  │
│  │ BB: 10.2 kg  Z: -0.4  │  │
│  │ TB: 76.0 cm  Z: -0.8  │  │
│  │       [Gizi Baik ✓]   │  │  StatusChip (teal)
│  └───────────────────────┘  │
│                             │
│  ┌───────────────────────┐  │  AppCard.colored (accentContainer = #FCE4EC + rose tint)
│  │ 🧠 Status Perkembangan│  │
│  │ KPSP: 9 dari 10       │  │
│  │   [Sesuai Usia ✓]     │  │
│  └───────────────────────┘  │
│                             │
│  ┌───────────────────────┐  │  AppCard expandable
│  │ 🥗 Rekomendasi Gizi   │  │
│  │ ▾                     │  │
│  │ • Berikan ASI + MPASI │  │
│  │ • Sayuran hijau 2x    │  │
│  │ ...                   │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ 🎯 Rekomendasi        │  │
│  │    Stimulasi          │  │
│  │ ▾                     │  │
│  │ • Ajak bermain...     │  │
│  └───────────────────────┘  │
│                             │
│  Lakukan pemeriksaan rutin  │  bodyMedium, textSecondary, center
│  setiap bulan               │
│                             │
│  ┌───────────────────────┐  │
│  │   + Input Data Baru   │  │  AppButton.primary
│  └───────────────────────┘  │
└─────────────────────────────┘
```

---

### 10. Dashboard Admin

```
AppBar: "Dashboard Admin" + nama admin + badge role

┌─────────────────────────────┐
│  ┌──────┐ ┌──────┐ ┌──────┐│  3 card statistik
│  │ 142  │ │ 128  │ │  9   ││  
│  │Total │ │Gizi  │ │Gizi  ││
│  │Anak  │ │Baik  │ │Kurang││
│  └──────┘ └──────┘ └──────┘│
│          ┌──────┐           │
│          │  5   │           │  Card ke-4: Gizi Buruk
│          │ Gizi │           │
│          │Buruk │           │
│          └──────┘           │
│                             │
│  ┌─────────────────────┐    │  Search bar
│  │ 🔍 Cari nama anak..│    │
│  └─────────────────────┘    │
│  Filter: [Semua ▾] [Export]│  Dropdown filter + tombol export
│                             │
│  ─────────────────────────  │  DataTable
│  No│Nama│Ibu│Usia│Gizi│Dev │  Header row
│  ─────────────────────────  │
│  1 │Ana │... │12  │Baik│Ssai│  Data row
│  2 │...                     │
│  ...                        │
│                             │
│  [< 1] [2] [3] [4 >]       │  Paginasi
└─────────────────────────────┘
```

---

## 📁 Struktur Folder Project

```
lib/
├── core/
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── app_spacing.dart
│   │   └── app_theme.dart
│   ├── constants/
│   │   └── app_constants.dart
│   ├── firebase/
│   │   ├── firebase_options.dart      ← auto-generated oleh flutterfire
│   │   ├── firestore_schema.dart      ← nama koleksi & field constants
│   │   └── firebase_service.dart      ← singleton FirebaseAuth & Firestore
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── failure.dart
│   ├── network/
│   │   ├── connectivity_service.dart
│   │   └── rate_limiter.dart
│   ├── cache/
│   │   ├── hive_cache_service.dart
│   │   └── cache_keys.dart
│   ├── sync/
│   │   ├── sync_engine.dart
│   │   └── sync_queue.dart
│   └── utils/
│       ├── date_utils.dart
│       └── zscore_calculator.dart
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository_impl.dart   ← wrap FirebaseAuth
│   │   │   └── auth_remote_datasource.dart
│   │   ├── domain/
│   │   │   ├── auth_repository.dart
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── welcome_screen.dart
│   │       │   ├── login_screen.dart
│   │       │   ├── register_screen.dart
│   │       │   └── reset_password_screen.dart
│   │       └── providers/
│   │           └── auth_provider.dart      ← listen FirebaseAuth.authStateChanges()
│   │
│   ├── onboarding/             ← Form identitas ortu & anak
│   ├── dashboard/
│   ├── growth/                 ← Input data + grafik pertumbuhan
│   ├── kpsp/
│   ├── recommendation/
│   └── admin/
│
├── shared/
│   ├── widgets/
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── app_card.dart
│   │   ├── app_dropdown.dart
│   │   ├── app_pill_selector.dart
│   │   ├── app_checkbox_list.dart
│   │   ├── app_stepper.dart
│   │   ├── status_chip.dart
│   │   ├── skeleton_loader.dart
│   │   └── offline_banner.dart
│   └── models/
│       ├── child_model.dart
│       ├── parent_model.dart
│       ├── growth_data_model.dart
│       └── kpsp_result_model.dart
│
└── main.dart
```

---

## 🗄️ Database Schema (Firebase Firestore)

Struktur Firestore menggunakan **koleksi bersarang** untuk efisiensi query dan keamanan berbasis rule.

```
Firestore Collections:

/users/{uid}                          ← dokumen profil user (dari Firebase Auth)
/users/{uid}/children/{childId}       ← sub-koleksi anak
/users/{uid}/children/{childId}/growth_records/{recordId}
/users/{uid}/children/{childId}/kpsp_results/{resultId}
/app_config/{key}                     ← konfigurasi global app
```

```dart
// lib/core/firebase/firestore_schema.dart

// === COLLECTION: users/{uid} ===
// Dokumen profil — dibuat saat register, UID dari Firebase Auth
{
  "uid": "string",            // sama dengan Firebase Auth UID
  "full_name": "string",
  "phone": "string",
  "age": 28,
  "ethnicity": "string",
  "education": "string",      // 'SD'|'SMP'|'SMA'|'D3'|'S1'|'S2'|'S3'
  "occupation": "string",
  "income_range": "string",
  "address": "string",
  "city": "string",
  "province": "string",
  "role": "parent",           // 'parent' | 'admin'
  "created_at": Timestamp,
  "updated_at": Timestamp,
}

// === SUB-COLLECTION: users/{uid}/children/{childId} ===
{
  "id": "string",             // auto-generated Firestore doc ID
  "parent_uid": "string",     // referensi ke users/{uid}
  "name": "string",
  "birth_date": Timestamp,
  "birth_place": "string",
  "gender": "L",              // 'L' | 'P'
  "delivery_type": "normal",  // 'normal' | 'caesar' | 'other'
  "delivery_type_other": "string",  // jika delivery_type == 'other'
  "immunizations": ["BCG", "DPT 1", ...],
  "created_at": Timestamp,
}

// === SUB-COLLECTION: users/{uid}/children/{childId}/growth_records/{recordId} ===
{
  "id": "string",
  "child_id": "string",
  "measured_at": Timestamp,
  "age_months": 12,
  "weight_kg": 9.2,
  "height_cm": 75.4,
  "head_circumference_cm": 44.5,
  "zscore_wfa": -0.4,         // Weight for Age
  "zscore_lhfa": -0.8,        // Length/Height for Age
  "zscore_wfl": 0.1,          // Weight for Length
  "zscore_hcfa": -0.2,        // Head Circumference for Age
  "nutritional_status": "good", // 'good'|'under'|'severe'|'over'|'obese'
  "created_at": Timestamp,
}

// === SUB-COLLECTION: users/{uid}/children/{childId}/kpsp_results/{resultId} ===
{
  "id": "string",
  "child_id": "string",
  "evaluated_at": Timestamp,
  "age_group": 12,            // 6, 9, 12, 15, 18, 21, 24
  "answers": {                // map jawaban per nomor soal
    "q1": true,
    "q2": false,
    // ...
  },
  "score": 9,
  "interpretation": "appropriate",  // 'appropriate'|'doubtful'|'deviation'
  "created_at": Timestamp,
}

// === COLLECTION: app_config/{key} ===
{
  "value": "string",
  "updated_at": Timestamp,
  // Dokumen IDs: 'min_version_android', 'latest_version', 'force_update'
}
```

### Firestore Security Rules

```javascript
// firestore.rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Fungsi helper
    function isSignedIn() {
      return request.auth != null;
    }
    function isOwner(uid) {
      return request.auth.uid == uid;
    }
    function isAdmin() {
      return isSignedIn() &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Profil user — hanya bisa baca/edit milik sendiri, atau admin baca semua
    match /users/{uid} {
      allow read: if isOwner(uid) || isAdmin();
      allow create: if isOwner(uid);
      allow update: if isOwner(uid) || isAdmin();
      allow delete: if false;  // tidak boleh hapus akun via client

      // Sub-koleksi anak
      match /children/{childId} {
        allow read, write: if isOwner(uid) || isAdmin();

        match /growth_records/{recordId} {
          allow read, write: if isOwner(uid) || isAdmin();
        }
        match /kpsp_results/{resultId} {
          allow read, write: if isOwner(uid) || isAdmin();
        }
      }
    }

    // Konfigurasi app — semua bisa baca, hanya admin yang bisa ubah
    match /app_config/{key} {
      allow read: if isSignedIn();
      allow write: if isAdmin();
    }
  }
}
```

---

## ⚡ Arsitektur Fitur Performa

### State Management (Riverpod)

```dart
// Semua provider dalam satu file per feature
// Contoh: lib/features/dashboard/providers/dashboard_provider.dart

// Auth state — listen Firebase stream secara realtime
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final selectedChildProvider = StateProvider<String?>((ref) => null);

final childrenProvider = StreamProvider.autoDispose<List<ChildModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  // Firestore stream — update otomatis saat data berubah
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('children')
      .orderBy('created_at', descending: false)
      .snapshots()
      .map((snap) => snap.docs.map(ChildModel.fromDoc).toList());
});

final dashboardDataProvider = FutureProvider.autoDispose.family<DashboardData, String>(
  (ref, childId) async {
    // Fetch dari cache dulu, fallback ke Firestore
    final cache = ref.read(cacheServiceProvider);
    final cached = await cache.get('dashboard_$childId');
    if (cached != null) return DashboardData.fromJson(cached);

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('children')
        .doc(childId)
        .collection('growth_records')
        .orderBy('measured_at', descending: true)
        .limit(1)
        .get();

    final data = DashboardData.fromDocs(snap.docs);
    await cache.set('dashboard_$childId', data.toJson(), ttl: const Duration(hours: 1));
    return data;
  },
);
```

### Offline Mode + Sync

```dart
// lib/core/sync/sync_engine.dart

class SyncEngine {
  // Queue operasi yang gagal saat offline
  final HiveBox<SyncOperation> _queue;
  
  Future<void> enqueue(SyncOperation op) async { ... }
  
  Future<void> processQueue() async {
    // Dipanggil saat koneksi kembali
    final ops = _queue.values.toList();
    for (final op in ops) {
      try {
        await op.execute();
        await _queue.delete(op.key);
      } catch (e) {
        op.retryCount++;
        if (op.retryCount > 3) await _queue.delete(op.key); // drop
      }
    }
  }
}
```

### Rate Limiter

```dart
// lib/core/network/rate_limiter.dart

class RateLimiter {
  final Map<String, List<DateTime>> _requests = {};
  static const int _maxRequests = 10;
  static const Duration _window = Duration(minutes: 1);
  
  bool allow(String key) {
    final now = DateTime.now();
    _requests[key] = (_requests[key] ?? [])
      ..removeWhere((t) => now.difference(t) > _window);
    if (_requests[key]!.length >= _maxRequests) return false;
    _requests[key]!.add(now);
    return true;
  }
}
```

### Caching System

```dart
// TTL-based cache dengan Hive
// Keys: 'who_data', 'kpsp_data_[usia]', 'children_[parentId]', 'dashboard_[childId]'

// Data WHO: cache selamanya (tidak berubah)
// Data KPSP: cache 30 hari
// Data anak: cache 1 jam
// Dashboard: cache 1 jam, invalidate saat ada input baru
```

### Version Control Client

```dart
// Cek saat app launch
Future<void> checkVersion() async {
  final doc = await FirebaseFirestore.instance
      .collection('app_config')
      .doc('min_version_android')
      .get();
  final minVersion = doc.data()?['value'] as String? ?? '1.0.0';
  final currentVersion = await PackageInfo.fromPlatform().then((p) => p.version);
  
  if (_isVersionLower(currentVersion, minVersion)) {
    // Tampilkan dialog force update, tidak bisa dismiss
    showForceUpdateDialog();
  }
}
```

---

## 📦 Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter_riverpod: ^2.5.1      # State management
  go_router: ^13.2.0            # Routing

  # Firebase — Backend utama
  firebase_core: ^3.3.0         # Inisialisasi Firebase
  firebase_auth: ^5.1.0         # Autentikasi (email, phone)
  cloud_firestore: ^5.2.0       # Database Firestore
  firebase_storage: ^12.1.0     # Storage (foto profil, opsional)
  firebase_messaging: ^15.0.4   # Push notification (FCM)
  firebase_analytics: ^11.2.0   # Analytics (opsional)
  firebase_crashlytics: ^4.0.4  # Crash reporting

  hive_flutter: ^1.1.0          # Local cache offline
  fl_chart: ^0.67.0             # Grafik Z-Score WHO
  google_fonts: ^6.2.1          # Plus Jakarta Sans
  shimmer: ^3.0.0               # Skeleton loading
  connectivity_plus: ^6.0.3     # Network check
  in_app_update: ^4.2.3         # Play Store update
  package_info_plus: ^5.0.1     # Versi app
  intl: ^0.19.0                 # Format tanggal/angka
  pdf: ^3.10.8                  # Export PDF admin
  excel: ^4.0.2                 # Export Excel admin
  image_picker: ^1.0.7          # Foto profil (opsional)
  share_plus: ^7.2.2            # Share hasil
  workmanager: ^0.5.2           # Background sync
  flutter_local_notifications: ^17.0.0  # Local notif

dev_dependencies:
  flutter_test: sdk: flutter
  mocktail: ^1.0.3
  golden_toolkit: ^0.15.0
```

### Setup Firebase

```dart
// main.dart — inisialisasi Firebase sebelum runApp()
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,  // dari flutterfire configure
  );
  runApp(const ProviderScope(child: MyApp()));
}
```

> 💡 **Catatan Setup:** Jalankan `flutterfire configure` untuk generate `firebase_options.dart` secara otomatis. Tambahkan `google-services.json` (Android) dan `GoogleService-Info.plist` (iOS) ke project.

---

## ✅ Checklist Vibe Coding

Sebelum push code, pastikan:

- [ ] Tidak ada warna hardcoded — semua pakai `AppColors.*`
- [ ] Tidak ada TextStyle hardcoded — semua pakai `AppTypography.*`
- [ ] Tidak ada padding/spacing angka asal — semua pakai `AppSpacing.*`
- [ ] Setiap screen punya skeleton state (loading), empty state, error state
- [ ] Setiap form field punya validasi dan pesan error
- [ ] Setiap aksi async punya loading indicator
- [ ] Tidak ada `print()` di production code — gunakan logger
- [ ] Semua string user-facing dalam Bahasa Indonesia
- [ ] Semua ikon konsisten (gunakan `Icons.*` Material, atau package `lucide_icons`)
- [ ] Border radius konsisten sesuai `AppRadius.*`