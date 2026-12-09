# 👶 Dokumen Desain Proyek: Growmon

Dokumen ini menjelaskan spesifikasi desain arsitektur, sistem visual, struktur data, alur bisnis, serta strategi sinkronisasi offline dari aplikasi **Growmon** (Aplikasi Pemantauan Tumbuh Kembang Anak usia 0–24 bulan).

---

## 📌 1. Gambaran Umum & Konseptual

**Growmon** dirancang untuk membantu orang tua dan tenaga kesehatan (kader posyandu/puskesmas) memantau status gizi serta perkembangan anak secara berkala dan presisi. 

### Acuan Standar Medis & Regulasi:
*   **Antropometri Anak**: Standar Antropometri Anak Kementerian Kesehatan RI (berdasarkan WHO Child Growth Standards) untuk penentuan status gizi berdasarkan indikator Berat Badan menurut Umur (BB/U), Panjang/Tinggi Badan menurut Umur (PB/U atau TB/U), dan Berat Badan menurut Panjang/Tinggi Badan (BB/PB atau BB/TB).
*   **Perkembangan**: Kuesioner Pra Skrining Perkembangan (KPSP) yang diterbitkan oleh Kemenkes RI untuk mendeteksi penyimpangan tumbuh kembang anak pada kelompok usia 6, 9, 12, 15, 18, 21, dan 24 bulan.
*   **Nutrisi & MPASI**: Panduan MPASI & Gizi Buku KIA (Kesehatan Ibu dan Anak) Kemenkes RI Edisi 2024.

---

## 🏗️ 2. Arsitektur Sistem

Aplikasi ini dibangun menggunakan arsitektur **Feature-First (Clean Architecture Style)** berbasis Flutter untuk memastikan modularitas, kemudahan pengujian, dan skalabilitas kode.

```mermaid
graph TD
    subgraph UI/Presentation Layer
        Widgets[Flutter UI Widgets] --> RiverpodProviders[Riverpod State Providers]
    end

    subgraph Domain & Business Logic Layer
        RiverpodProviders --> ZScoreCalc[Z-Score Calculator]
        RiverpodProviders --> KpspEngine[KPSP Engine]
        RiverpodProviders --> RecEngine[Recommendation Engine]
    end

    subgraph Data & Storage Layer
        RiverpodProviders --> SyncEngine[Sync Engine]
        SyncEngine --> SyncQueue[Sync Queue Box]
        RiverpodProviders --> HiveCache[Hive Cache Service]
        SyncEngine --> Firestore[Cloud Firestore]
        RiverpodProviders --> FirebaseAuth[Firebase Auth]
    end
    
    style UI/Presentation Layer fill:#fff0f5,stroke:#ff6b95,stroke-width:2px
    style Domain & Business Logic Layer fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style Data & Storage Layer fill:#e0f2f1,stroke:#00897b,stroke-width:2px
```

### Stack Teknologi Utama:
*   **Framework**: Flutter (Dart) SDK 3.7+
*   **State Management**: `flutter_riverpod` untuk manajemen state yang deklaratif, modular, dan mudah di-test.
*   **Routing**: `go_router` untuk routing deklaratif dengan dukungan Auth Guard dan deep linking.
*   **Penyimpanan Lokal (Offline Cache)**: `Hive` (database NoSQL lokal yang sangat cepat) untuk menyimpan data antropometri WHO, data pertanyaan KPSP, cache data anak, serta antrian sinkronisasi.
*   **Backend Cloud**: Firebase Suite (Authentication untuk login Google/Email, Cloud Firestore untuk database cloud realtime, Cloud Messaging untuk notifikasi, dan Firebase Remote Config untuk konfigurasi dinamis).

---

## 💾 3. Desain & Skema Basis Data

Aplikasi menggunakan pendekatan hybrid: **Cloud Firestore** untuk penyimpanan cloud terpusat dan **Hive** sebagai database cache lokal untuk fungsionalitas *offline-first*.

### A. Skema Cloud Firestore

```mermaid
erDiagram
    USERS ||--o{ CHILDREN : owns
    CHILDREN ||--o{ GROWTH_RECORDS : has
    CHILDREN ||--o{ KPSP_RESULTS : does

    USERS {
        string uid PK
        string full_name
        string phone
        string role "parent | admin"
        string fcm_token
        string auth_provider "google | email"
        timestamp created_at
        timestamp updated_at
    }

    CHILDREN {
        string id PK
        string parent_uid FK
        string name
        date birth_date
        string gender "L | P"
        string delivery_type "normal | caesar | other"
        list immunizations
        string photo_url
        string birth_province
        string birth_city
        string birth_district
        string birth_village
    }

    GROWTH_RECORDS {
        string id PK
        string child_id FK
        timestamp measured_at
        int age_months
        double weight_kg
        double height_cm
        double head_circumference_cm
        double zscore_wfa
        double zscore_lhfa
        double zscore_wfl
        double zscore_hcfa
        string nutritional_status
    }

    KPSP_RESULTS {
        string id PK
        string child_id FK
        timestamp evaluated_at
        int age_group
        map answers "q_no: boolean"
        int score
        string interpretation "appropriate | doubtful | deviation"
    }
```

### B. Penyimpanan & Box Hive Lokal
Penyimpanan offline menggunakan beberapa Box Hive terpisah dengan skema TTL (Time-To-Live) tertentu untuk menghindari data stale:
1.  **`who_data_box`**: Cache data JSON tabel referensi standar antropometri WHO (BB/U dan PB/U).
2.  **`kpsp_data_box`**: Cache data JSON daftar soal KPSP dan instruksi intervensi.
3.  **`children_cache_box`**: Cache data anak yang dimiliki user untuk akses instan tanpa loading internet.
4.  **`growth_cache_box`**: Cache riwayat antropometri anak per anak.
5.  **`sync_queue_box`**: Antrian operasi database lokal (Create, Update, Delete) yang akan diproses saat internet terdeteksi aktif.

---

## 🎨 4. Sistem Desain Visual (Design System)

Aplikasi Growmon memiliki karakteristik visual yang ramah anak, bersih, dan modern dengan menggunakan font **Plus Jakarta Sans** sebagai tipografi utama.

### A. Palet Warna Utama (`AppColors`)

| Kategori Warna | Kode Hex | Visual Representasi | Deskripsi & Kegunaan |
| :--- | :--- | :---: | :--- |
| **Primary (Muted Rose)** | `#880E4F` | 🟥 | Warna branding utama, tombol aksi primer, app bar |
| **Primary Light** | `#FFFF6B95` | 🟥 | Warna aksen hover, highlight positif |
| **Primary Container** | `#FFE4EC` | 🟥 | Background card minor, chip tidak aktif |
| **Secondary (Sage Teal)**| `#006B5F` | 🟩 | Keberhasilan, tombol sekunder, status normal |
| **Secondary Container**| `#E0F2EF` | 🟩 | Background badge status normal / berhasil |
| **Accent / Warning** | `#F06292` | 🟪 | Alert ringan, status risiko menengah |
| **Error / Critical** | `#E91E8C` | 🟥 | Alert bahaya, status gizi buruk/kurang |
| **Background** | `#FCF9F8` | ⬜ | Latar belakang seluruh halaman aplikasi |
| **Surface** | `#FFFFFF` | ⬜ | Latar belakang card, form input, modal |

#### Gradien Warna Pilihan:
*   `primaryGradient`: `#FFB1C2` ➡️ `#E91E8C` ➡️ `#880E4F` (Digunakan pada Welcome Card, CTA utama, dan ilustrasi utama).
*   `primaryGradientH`: `#E91E8C` ➡️ `#880E4F` (Digunakan secara horizontal pada tombol utama).

### B. Sistem Tipografi (`AppTypography`)
Menggunakan font keluarga **Plus Jakarta Sans** untuk kenyamanan membaca dalam bahasa Indonesia:
*   **Display Large**: `32px` | Extra Bold (`w800`) | Line Height `1.15` (Header onboarding)
*   **Display Medium**: `26px` | Extra Bold (`w800`) | Line Height `1.2` (Judul besar dashboard)
*   **Headline Medium**: `18px` | Bold (`w700`) | Line Height `1.35` (Header section & card)
*   **Body Large**: `16px` | Regular (`w400`) | Line Height `1.55` (Teks deskripsi rekomendasi)
*   **Body Medium**: `14px` | Regular (`w400`) | Line Height `1.55` (Teks isi form, dialog)
*   **Label Medium**: `13px` | Semi Bold (`w600`) | Line Height `1.3` (Badges, sub-informasi)

### C. Spacing & Radius (`AppSpacing` & `AppRadius`)
*   **Spacing**: `xs` (4dp) | `sm` (8dp) | `md` (12dp) | `lg` (16dp) | `xl` (20dp) | `xxl` (24dp)
*   **Screen Padding**: Horizontal `20.0`, Vertical `16.0`
*   **Radius**: `xs` (6dp) | `sm` (10dp) | `md` (14dp) | `lg` (16dp) | `xl` (20dp) | `xxl` (28dp) | `full` (100dp)

---

## 🔄 5. Fitur Utama & Logika Alur Bisnis

### A. Alur Routing & Otentikasi Berbasis Peran (Role-Based Routing)
Diatur oleh `GoRouter` melalui `app_router.dart`:

```mermaid
flowchart TD
    Start([Buka Aplikasi]) --> Splash[Splash Screen]
    Splash --> CheckAuth{Apakah Sudah Login?}
    CheckAuth -- Tidak --> Login[Screen Login]
    CheckAuth -- Ya --> FetchRole[Ambil Data User & Role dari Firestore]
    FetchRole --> CheckRole{Apakah Role Admin?}
    CheckRole -- Ya --> AdminDash[Dashboard Admin / Nakes]
    CheckRole -- Tidak --> UserDash[Dashboard Orang Tua]
```

### B. Mesin Perhitungan Z-Score (`ZScoreCalculator`)
Menghitung Z-Score berdasarkan data empiris WHO.
1.  **Input**: Jenis kelamin anak (L/P), Umur dalam bulan, Berat Badan (Kg), Tinggi/Panjang Badan (Cm).
2.  **Proses**:
    *   Mengambil nilai referensi SD (`-3SD`, `-2SD`, `-1SD`, `Median`, `+1SD`, `+2SD`, `+3SD`) untuk kelompok usia/gender dari data WHO.
    *   Jika usia anak di antara dua kelompok data referensi (misal 5.5 bulan), sistem melakukan **interpolasi linier** otomatis untuk menjaga presisi.
    *   Rumus Z-Score: 
        $$\text{Z-Score} = \frac{\text{Nilai Riil} - \text{Median}}{\text{Standard Deviation (SD)}}$$
3.  **Kategori Hasil**:
    *   **BB/U (Berat Badan menurut Umur)**: Berat Badan Sangat Kurang, Berat Badan Kurang, Normal, Risiko Berat Badan Lebih.
    *   **PB/U atau TB/U (Panjang/Tinggi Badan menurut Umur)**: Sangat Pendek, Pendek (Stunted), Normal, Tinggi.
    *   **BB/TB (Berat Badan menurut Panjang/Tinggi Badan)**: Gizi Buruk, Gizi Kurang, Gizi Baik, Berisiko Gizi Lebih, Gizi Lebih, Obesitas.

### C. Alur Skrining Perkembangan (KPSP Engine)
KPSP memantau 4 aspek perkembangan anak: Motorik Kasar, Motorik Halus, Sosialisasi & Kemandirian, serta Bicara & Bahasa.

```mermaid
sequenceDiagram
    participant User as Orang Tua / Nakes
    participant App as KpspScreen
    participant Engine as KpspEngine
    participant DB as Hive/Firestore

    User->>App: Pilih kelompok umur & mulai KPSP
    App->>Engine: getQuestions(usiaBulan)
    Engine-->>App: List 10 Soal KPSP + Gambar Panduan
    loop Tiap Soal
        App->>User: Tampilkan pertanyaan & gambar stimulasi
        User->>App: Jawab 'YA' atau 'TIDAK'
    end
    App->>Engine: calculateScore(answers)
    Engine-->>App: Skor (Jumlah jawaban YA) & Interpretasi
    Note over App,Engine: Skor >= 9: Sesuai (Appropriate)<br/>Skor 7-8: Meragukan (Doubtful)<br/>Skor < 7: Penyimpangan (Deviation)
    App->>DB: Simpan hasil tes & tampilkan intervensi/rekomendasi
```

### D. Daftar Halaman / Screen Aplikasi

Seluruh halaman (screens) yang terdaftar dalam routing (`app_router.dart`) terbagi menjadi 9 modul utama:

#### 1. Modul Splash & Autentikasi
*   **Splash Screen** (`Routes.splash`): Layanan inisialisasi awal, pengecekan session Firebase Auth, sinkronisasi data cache, dan pengalihan dinamis ke dashboard berdasarkan role (`parent` vs `admin`).
*   **Welcome Screen** (`Routes.welcome`): Landing page interaktif berisi pengantar aplikasi dan opsi masuk/daftar.
*   **Login Screen** (`Routes.login`): Halaman otentikasi dengan dukungan validasi form dan Social Login Google Sign-In.
*   **Register Screen** (`Routes.register`): Halaman pembuatan akun orang tua baru.
*   **Reset Password Screen** (`Routes.resetPassword`): Halaman permintaan link reset password via email.
*   **Reset Password Confirm Screen** (`Routes.resetPasswordConfirm`): Halaman perubahan password baru (dipicu tautan verifikasi).
*   **Verify Email Change Screen** (`Routes.verifyEmail` / `Routes.verifyEmailChange`): Halaman konfirmasi perubahan email utama.
*   **Verify Pending Email Screen** (`Routes.verifyPendingEmail`): Layanan penyelesaian perubahan email yang tertunda.
*   **Revert Email Change Screen** (`Routes.revertEmailChange`): Halaman pemulihan akun jika email diubah tanpa izin.

#### 2. Modul Onboarding & Profil Anak
*   **Child Form Screen** (`Routes.childForm`): Form pembuatan profil anak baru (nama, tanggal lahir, jenis kelamin, tipe persalinan, riwayat imunisasi dasar, dan foto).
*   **Edit Child Screen** (`/edit-child/:childId`): Form pembaruan profil dan data rekam anak.

#### 3. Modul Dashboard Utama (Orang Tua)
*   **Dashboard Screen** (`Routes.dashboard`): Halaman beranda orang tua yang menyajikan daftar anak, tips pertumbuhan harian, dan menu global.
*   **Child Dashboard Screen** (`/dashboard/child/:childId`): Beranda khusus pemantauan satu anak. Menampilkan grafik mini Z-Score terakhir, status KPSP terakhir, notifikasi tumbuh kembang terdekat, dan shortcut cepat ke faskes/MPASI/nutrisi.

#### 4. Modul Pemantauan Pertumbuhan (Growth Module)
*   **Growth Input Screen** (`Routes.growthInput`): Form entri pengukuran (Berat Badan, Tinggi Badan, Lingkar Kepala). Fitur validasi data input ekstrem dan perhitungan status gizi realtime.
*   **Growth Chart Screen** (`Routes.growthChart`): Representasi visual kurva pertumbuhan anak (BB/U, TB/U, BB/TB) berdasarkan standard deviasi WHO.
*   **Growth History Screen** (`/growth-history/:childId`): Halaman berisi tabel rekam riwayat pengukuran anak, mendukung pengeditan dan penghapusan data secara offline-first.

#### 5. Modul Skrining Perkembangan (KPSP Module)
*   **Kpsp Screen** (`Routes.kpsp`): Kuesioner interaktif 10 pertanyaan per rentang usia. Menyediakan ilustrasi panduan cara melakukan stimulasi/tes pada anak secara langsung.
*   **Kpsp Result Screen** (`Routes.kpspResult`): Analisis hasil skor KPSP (Sesuai, Meragukan, Penyimpangan) disertai rekomendasi tindak lanjut.

#### 6. Modul Hasil & Laporan (Result Module)
*   **Result Screen** (`Routes.result`): Ringkasan status kesehatan menyeluruh anak yang menggabungkan status gizi, hasil perkembangan KPSP, dan cakupan imunisasi.

#### 7. Modul Edukasi, MPASI & Lokasi
*   **Balanced Nutrition Menu Screen** (`Routes.balancedNutritionMenu`): Panduan praktis penyusunan piring makan sehat gizi seimbang bagi ibu hamil, menyusui, dan balita.
*   **Age Specific Nutrition Screen** (`Routes.ageSpecificNutrition`): Tips kebutuhan energi, jadwal pemberian, dan jenis nutrisi spesifik sesuai usia anak.
*   **Mpasi Guide Screen** (`Routes.mpasiGuide`): Panduan dasar MPASI Kemenkes RI 2024.
*   **Age Specific Mpasi Screen** (`Routes.ageSpecificMpasi`): Rekomendasi resep, frekuensi, tekstur porsi MPASI kelompok umur (6–8 bulan, 9–11 bulan, dan 12–23 bulan).
*   **Nearby Faskes Screen** (`Routes.nearbyFaskes`): Modul integrasi geolokasi untuk memetakan Puskesmas dan Posyandu terdekat dari posisi perangkat.

#### 8. Modul Pengaturan & Profil Pengguna
*   **Profile Screen** (`Routes.profile`): Menu utama akun, ganti bahasa, panduan aplikasi, dan tombol keluar.
*   **Complete Profile Screen** (`Routes.completeProfile`): Form pengisian profil lengkap orang tua (suku, tingkat pendidikan, pekerjaan, penghasilan).
*   **Edit Profile Screen** (`Routes.editProfile`): Form pengeditan data kontak orang tua.
*   **Change Password Screen** (`Routes.changePassword`): Ganti password pengguna.
*   **Change Email Screen** (`Routes.changeEmail`): Ganti alamat email aktif.
*   **Notification Screen** (`Routes.notifications`): Log pemberitahuan pengingat jadwal imunisasi, jadwal posyandu, dan notifikasi edukatif.
*   **About App Screen** (`Routes.aboutApp`): Tentang aplikasi Growmon dan kontributor/tim peneliti.

#### 9. Modul Khusus Admin / Kader Kesehatan
*   **Admin Dashboard Screen** (`Routes.adminDashboard`): Dashboard pemantauan agregat kader. Berisi statistik demografi, sebaran status gizi (Normal, Stunted, Obesitas), dan daftar seluruh anak terdaftar di wilayah posyandu.
*   **Admin Child Detail Screen** (`/admin/child/:childId`): Rekam medis anak dari sisi kader/nakes untuk memvalidasi pertumbuhan dan intervensi KPSP.

---

## 🌐 6. Strategi Sinkronisasi Offline (Sync Engine)


Aplikasi Growmon didesain agar dapat dioperasikan secara penuh di daerah terpencil tanpa koneksi internet (seperti saat kegiatan Posyandu).

1.  **Deteksi Jaringan**: `ConnectivityService` memantau status jaringan menggunakan `connectivity_plus`.
2.  **Operasi Saat Offline**: 
    *   Data baru (anak, antropometri, hasil KPSP) disimpan langsung di database lokal **Hive Cache**.
    *   Operasi database dibungkus ke dalam objek `SyncOperation` dan dimasukkan ke dalam antrian **`SyncQueue`** (Hive Box).
3.  **Sinkronisasi Saat Online**:
    *   Ketika koneksi internet terdeteksi aktif kembali, `syncOnConnectProvider` memicu `SyncEngine.processQueue()`.
    *   Setiap operasi dalam antrian dikirimkan ke Cloud Firestore.
    *   Jika pengiriman berhasil, operasi dihapus dari antrian dan cache lokal di-update.
    *   Mekanisme penanganan error (Retry Limit = 3) mencegah antrian stuck jika terjadi kegagalan server.

---

## 🧪 7. Strategi Pengujian (Testing)

Untuk menjamin keakuratan perhitungan medis, sistem dilengkapi dengan pengujian unit (`unit test`) otomatis di direktori `test/core/`:
*   `zscore_calculator_test.dart`: Memastikan perhitungan Z-Score dan interpolasi sesuai dengan tabel referensi WHO secara eksak.
*   `kpsp_engine_test.dart`: Menguji pemilihan soal berdasarkan rentang umur dan ketepatan skor interpretasi hasil.
*   `cache_service_test.dart`: Memverifikasi mekanisme caching data lokal dan kedaluwarsa (TTL) cache.
*   `rate_limiter_test.dart`: Menguji proteksi request berlebih pada sistem.

---

*Dokumen Desain Growmon - Diperbarui pada Juli 2026.*
