# DATA_PROYEK — Growmon

Dossier data faktual hasil pembacaan proyek `D:\project\Growmon-app`.
Setiap fakta disertai sumber `[Sumber: path — lokasi]`. Simpulan dari pembacaan kode diberi label **TURUNAN DARI KODE**. Hal yang tidak terbukti diberi label **TIDAK DITEMUKAN DI PROYEK**. Tidak ada nilai rahasia (password, API key, token, isi keystore) yang dituliskan — hanya nama variabel/field-nya.

**Cara penghitungan angka utama** (perintah yang dijalankan di `D:/project/Growmon-app`):
- File Dart: `find lib -name '*.dart' | wc -l` → **184** (0 file generated `.g.dart`; `git ls-files lib | wc -l` → 184).
- Baris kode: `find lib -name '*.dart' | xargs wc -l` → **53.490 baris** di `lib/`; `test/` → **1.306 baris**.
- Screen: `find lib -name '*_screen.dart' | wc -l` → **34**. Widgets: 73 file. Providers: 9 file. Repository: 14 file. Model: 5 file.
- Rute: `grep -c "GoRoute(" lib/core/router/app_router.dart` → **35** objek `GoRoute`.
- Entitas: dihitung dari `lib/core/firebase/firestore_schema.dart` (5 koleksi Firestore) dan `lib/core/cache/cache_keys.dart` (9 box Hive).
- Jumlah resep/KPSP: `python` `len()` pada `assets/resep_mpasi.json` dan `assets/data.json`.
- Git: `git log`, `git shortlog -sne --all`, `git rev-list --count`.

---

### A. IDENTITAS PROYEK

| Aspek | Data persis | Sumber |
|---|---|---|
| Judul README | "Growmon — Aplikasi Pemantauan Tumbuh Kembang Anak" | [Sumber: README.md — baris 1] |
| `name` paket | `growmon_app` | [Sumber: pubspec.yaml — baris 1] |
| `description` paket | "Aplikasi Pemantauan Tumbuh Kembang Anak - Growmon" | [Sumber: pubspec.yaml — baris 3] |
| Judul window aplikasi | `'Growmon'` | [Sumber: lib/main.dart — baris 71] |
| Konstanta nama | `AppConstants.appName = 'Growmon'` | [Sumber: lib/core/constants/app_constants.dart — baris 5] |
| Title halaman web | `<title>growmon_app</title>` (bukan "Growmon") | [Sumber: web/index.html — baris 33; hosting/public/index.html — baris 33] |
| Display name iOS | "Growmon App"; bundle name `growmon_app` | [Sumber: ios/Runner/Info.plist — baris 10, 18] |
| Nama di data JSON | `metadata.aplikasi = "Growmon"`, `metadata.tahun = 2026` | [Sumber: assets/data.json — key `metadata`] |
| Ada beberapa judul berbeda yang terbukti: `Growmon`, `growmon_app`, `Growmon App`. | — | daftar di atas |

**Versi aplikasi (beberapa nilai, semuanya dikutip):**
- `version: 1.0.0+4` — [Sumber: pubspec.yaml — baris 6]
- `AppConstants.appVersion = '1.0.0'` — [Sumber: lib/core/constants/app_constants.dart — baris 6]
- Teks hardcoded `'Versi 1.0.0'` di layar About — [Sumber: lib/features/profile/presentation/screens/about_app_screen.dart — baris 103]
- Artefak build web: `{"app_name":"growmon_app","version":"1.0.0","build_number":"2"}` — [Sumber: hosting/public/version.json]. Catatan: build_number artefak (2) berbeda dari pubspec (4). **TURUNAN DARI KODE**: artefak hosting di-commit terakhir sebelum penyesuaian versi, atau build memakai salinan pubspec berbeda — penyebab selisih tidak terbukti di proyek.

**Deskripsi singkat (kutipan, bukan karangan):**
> "Growmon membantu orang tua dan tenaga kesehatan memantau status gizi serta perkembangan anak. Aplikasi menghitung **Z-Score** dari pengukuran antropometri, menjalankan **skrining KPSP**, dan memberikan **rekomendasi gizi & stimulasi** yang dipersonalisasi. Seluruh antarmuka berbahasa Indonesia." [Sumber: README.md — baris 13]

> "Aplikasi mobile untuk memantau pertumbuhan dan perkembangan anak usia **0–24 bulan** berdasarkan **Standar Antropometri WHO**, **KPSP (Kuesioner Pra Skrining Perkembangan)**, serta panduan **MPASI & Gizi Buku KIA / Kemenkes 2024**." [Sumber: README.md — baris 3]

**Jenis aplikasi — ditentukan dari bukti, bukan asumsi:**
| Bukti | Kesimpulan |
|---|---|
| `pubspec.yaml` dependency `flutter: sdk: flutter`; `lib/main.dart` `runApp(const ProviderScope(child: GrowmonApp()))` | Aplikasi Flutter (Dart) [Sumber: pubspec.yaml — baris 12-15; lib/main.dart — baris 40] |
| Folder `android/` dengan `android/app/build.gradle.kts`, `applicationId = com.growmon.app` | Platform Android terkonfigurasi [Sumber: android/app/build.gradle.kts — baris 16, 35] |
| `lib/core/firebase/firebase_options.dart` hanya punya entri `web` (baris 25-32) dan `android` (baris 35-41); cabang iOS melempar `UnsupportedError('iOS belum dikonfigurasi')` (baris 13-16) | **Web + Android** yang terkonfigurasi Firebase; **iOS belum dikonfigurasi** [Sumber: lib/core/firebase/firebase_options.dart — baris 13-16, 25-41] |
| `web/` (index.html, manifest.json, auth-action.html) + artefak build di `hosting/public/` (159 file) + `firebase.json` `hosting.public: hosting/public` | Versi web ter-deploy via Firebase Hosting [Sumber: firebase.json — baris 7; hosting/public/version.json] |
| Folder `ios/`, `linux/`, `macos/`, `windows/` ada di disk; `.metadata` baris 14-20 hanya mencatat platform `root` dan `web` | Folder platform lain adalah template bawaan; hanya Android + Web yang terbukti dipakai [Sumber: .metadata — baris 14-20; hasil `ls`] |
| `ios/Runner.xcodeproj/project.pbxproj` baris 375: `PRODUCT_BUNDLE_IDENTIFIER = com.example.growmonApp;` | Bundle id iOS masih placeholder `com.example` [Sumber: ios/Runner.xcodeproj/project.pbxproj — baris 375] |

**Jenis: aplikasi mobile (Android) + aplikasi web, satu basis kode Flutter.** **TURUNAN DARI KODE** dari baris bukti di atas.

**Klien / perusahaan / instansi / alamat / penanggung jawab:**
- **TIDAK DITEMUKAN DI PROYEK — HARUS DIISI OLEH PEMILIK PROYEK.** Tidak ada dokumen kontrak/SKB/SPK, tidak ada nama instansi pengguna, tidak ada alamat, tidak ada penanggung jawab profesional yang tertulis.
- Data **terdekat** yang benar-benar ada (bukan pengganti data klien, dikutip apa adanya): daftar "Tim Peneliti" — Sukaisi, S.SiT, M.Biomed (Ketua); Zuraidah, S.SiT, M.Kes; Alfrianne, SST, MKM [Sumber: README.md — baris 181-184]. Nama yang sama ada di `assets/data.json` key `metadata.tim` {ketua, anggota[2]} dan dirender di footer aplikasi [Sumber: lib/shared/widgets/app_footer.dart — kreditor & teks `'Hibah Kemenkes RI © 2026'`].
- Institusi yang **disebut** di proyek (sebagai sumber standar, bukan sebagai klien): WHO, Kementerian Kesehatan RI, Buku KIA 2024, SDIDTK [Sumber: README.md — baris 179-180; DESAIN.md — baris 12-14]. Logo `assets/images/logokemkes.png` dan `assets/images/polkes.png` dipakai di footer [Sumber: lib/shared/widgets/app_footer.dart].
- **TIDAK DITEMUKAN DI PROYEK:** alamat instansi, nama penanggung jawab, nomor kontrak.

**Skema/kontrak/nilai proyek:** **TIDAK DITEMUKAN DI PROYEK.**

**Sumber pendanaan (satu-satunya kutipan terkait pembiayaan):** teks `'Hibah Kemenkes RI © 2026'` pada widget footer. [Sumber: lib/shared/widgets/app_footer.dart]. Tidak ada dokumen hibah/skema anggaran di repo → **TIDAK DITEMUKAN DI PROYEK**.

**Repositori & pembuat:**
- Remote: `origin https://github.com/Ikhzmi/Growmon-app.git` [Sumber: `git remote -v`]
- Total commit: **98** di HEAD; **99** di semua branch (`git rev-list --count --all`)
- Rentang tanggal commit: **2026-04-25** (pertama) s.d. **2026-06-30** (terakhir) [Sumber: `git log --pretty='%ad' --date=short | sort -u`]
- Penulis & jumlah commit (`git shortlog -sne --all`): `ikhzmi <m.ikhsanazmi123@gmail.com>` 67; `Sky-last <babangarif2403@gmail.com>` 27; `M. Ikhsan Azmi <45586763+Ikhzmi@users.noreply.github.com>` 5
- Branch: `main` (aktif), `feature/B-design-system`; remote: `origin/main`, `origin/feature/A-firebase-setup`, `origin/feature/B-design-system`
- **TURUNAN DARI KODE (bukan bukti pembagian kerja formal):** hanya 2 identitas penulis yang muncul di git (akhiran `ikhzmi`/`M. Ikhsan Azmi` adalah akun GitHub yang sama — disimpulkan dari alamat email dan commit merge "Merge pull request #1/#3 from Ikhzmi/..."). Pembagian tugas per orang **tidak** dinyatakan di dokumen mana pun → **TIDAK DITEMUKAN DI PROYEK — HARUS DIISI OLEH PEMILIK PROYEK**.
- Timeline "dibuat selama N bulan": **TIDAK DITEMUKAN DI PROYEK.** Yang terbukti hanya rentang commit 2026-04-25 → 2026-06-30 (±2 bulan) [Sumber: output `git log` di atas].

**File dokumen yang ada di repo (penting untuk pelacakan):**
| File | Git tracked? | Isi |
|---|---|---|
| README.md | YA | Identitas, fitur, teknologi, struktur, cara build [Sumber: README.md] |
| pubspec.yaml / pubspec.lock | YA | Dependensi & versi [Sumber: pubspec.yaml] |
| firestore.rules / firestore.indexes.json / firebase.json / .firebaserc | YA | Aturan keamanan, indeks, hosting [Sumber: firestore.rules] |
| email-templates/verify-email.html, reset-password.html | YA | Template email Firebase Auth [Sumber: email-templates/] |
| DESAIN.md | **TIDAK** | Dokumen arsitektur, skema DB, design system, flowchart, sequence diagram (mermaid). Ditandai "Diperbarui pada Juli 2026" [Sumber: DESAIN.md — baris 304; `git ls-files --error-unmatch DESAIN.md` gagal] |
| BLACKBOX_TESTING.md, BLACKBOX_TESTING.html | **TIDAK** | Dokumen 82 skenario black box testing [Sumber: `git ls-files` gagal] |
| PROFILE-README.md, PROFILE-snake.yml | **TIDAK** | README profil GitHub pribadi pengembang (`sky-last`) + workflow GitHub Actions snake — **bukan dokumen proyek** [Sumber: PROFILE-README.md — baris 3; PROFILE-snake.yml] |
| skills-lock.json, .agents/skills/, .claude/settings.local.json | YA | Konfigurasi tooling agen AI (skill Firebase/Genkit), bukan kode aplikasi [Sumber: skills-lock.json] |

**Catatan pelacakan:** karena `DESAIN.md` dan `BLACKBOX_TESTING.md` tidak di-commit, data yang hanya bersumber dari keduanya tidak terbukti di riwayat repository. Keduanya tetap dikutip di dossier ini dan status tracking-nya disebutkan.

---

### B. BAHAN MASALAH DAN RUANG LINGKUP

#### B.1 Masalah/kendala yang diselesaikan
Tidak ada dokumen "latar belakang masalah" (tidak ada issue tracker, tidak ada dokumen analisis kebutuhan, tidak ada folder docs/). Kalimat masalah **hanya** yang tertulis di README/DESAIN:

| Kutipan masalah/kebutuhan | Sumber |
|---|---|
| "Growmon membantu orang tua dan tenaga kesehatan memantau status gizi serta perkembangan anak." | [Sumber: README.md — baris 13] |
| "...memantau status gizi serta perkembangan anak secara berkala dan presisi." | [Sumber: DESAIN.md — baris 9] |
| "Aplikasi Growmon didesain agar dapat dioperasikan secara penuh di daerah terpencil tanpa koneksi internet (seperti saat kegiatan Posyandu)." | [Sumber: DESAIN.md — baris 280] |
| Acuan standar yang dipakai: Standar Antropometri Anak Kemenkes RI (WHO Child Growth Standards) untuk BB/U, PB/U-TB/U, BB/PB-BB/TB; KPSP untuk deteksi penyimpangan tumbuh kembang pada usia 6, 9, 12, 15, 18, 21, 24 bulan; MPASI & Gizi Buku KIA 2024 | [Sumber: DESAIN.md — baris 12-14] |
| "fitur rekomendasi gizi & MPASI saat ini dibatasi untuk anak usia **< 24 bulan**." | [Sumber: README.md — baris 121] |
| Target umur di metadata data: `"sasaran": "Anak usia 6-24 bulan"` | [Sumber: assets/data.json — key `metadata.sasaran`] |

**Kesenjangan yang terbukti antara dokumen dan kode (fakta, bukan opini):** README menyebut sasaran "0–24 bulan" [Sumber: README.md — baris 3] sedangkan `assets/data.json` `metadata.sasaran` = "Anak usia 6-24 bulan" [Sumber: assets/data.json]. Data antropometri di `assets/data.json` memang berisi `umur_bulan` 0–24 (25 baris per gender per indikator) — lihat Bagian D.1.

**Masalah sebagai "latar belakang BAB I":** **TIDAK DITEMUKAN DI PROYEK — HARUS DIISI OLEH PEMILIK PROYEK** (kutipan di atas hanyalah pernyataan tujuan, bukan uraian masalah lapangan/observasi).

#### B.2 Daftar fitur yang ADA di aplikasi (per modul, spesifik)

**Modul Splash & Inisialisasi** — [Sumber: lib/features/splash/presentation/screens/splash_screen.dart]
- Inisialisasi engine (RemoteConfig, ZScoreCalculator, GrowmonDataEngine, MpasiDataEngine, KpspEngine, NotificationService, `initializeDateFormatting('id_ID')`, `tz.initializeTimeZones()`) — `_initEngines` baris 144-160.
- Pengecekan versi & pemblokiran pemakaian bila `VersionStatus.updateRequired` (layar "Pembaruan Wajib!") — baris 64-75, UI 170-325; tombol membuka `RemoteConfigService.instance.appUpdateUrl` (baris 286-288).
- Routing otomatis berbasis sesi + verifikasi email + role (`_navigateByRole`, baris 90-142).
- Tampilan minimum splash dipaksa 3 detik (baris 79-87); logo `assets/images/icon.png`, tagline `'PANTAU TUMBUH KEMBANG ANAK'` (baris 385, 412).

**Modul Autentikasi** — [Sumber: lib/features/auth/**]
- Welcome screen (tombol Masuk → `Routes.login`, Daftar → `Routes.register`) — welcome_screen.dart baris 525, 564.
- Login email/password; deteksi input bernomor HP → pencarian akun via field `phone` — auth_repository_impl.dart `login` baris 81-117 (`_isPhoneNumber` 288-290; query `where(fPhone, isEqualTo: phone).limit(1)` 90-95).
- Login Google Sign-In — `signInWithGoogle` baris 306-360; `lib/core/auth/social_auth_service.dart` baris 9-48 (scopes `['email','profile']`).
- Registrasi akun parent dengan validasi berjenjang (lihat B.4) — register_screen.dart `_register` baris 91-167.
- Verifikasi email wajib sebelum masuk (`isEmailVerified` + dialog "Email Belum Diverifikasi", kirim ulang/resend) — login_screen.dart baris 82-88, 117-180.
- Lupa password (kirim link `ActionCodeSettings` dengan `handleCodeInApp: true`) — auth_repository_impl.dart `resetPassword` baris 120-138.
- Reset password via deep link + `oobCode` (`verifyPasswordResetCode`, `confirmPasswordReset`) — reset_password_confirm_screen.dart baris 92-193; auth_repository_impl.dart baris 446, 457.
- Ganti password dengan re-authentikasi kredensial email — auth_repository_impl.dart `changePassword` baris 141-165 (reauth 155-157).
- Ganti email + verifikasi perubahan + penyelesaian email tertunda + pembatalan/revert perubahan email — `verifyBeforeUpdateEmail` (baris 488); layar verify_email_change_screen.dart, verify_pending_email_screen.dart, revert_email_change_screen.dart.
- Logout (sign-out sosial + hapus 7 box Hive) — auth_repository_impl.dart `logout` baris 168-184.
- Simpan token FCM ke dokumen user — `updateFcmToken` baris 274-285 (dan `NotificationService.saveFcmToken`).

**Modul Onboarding & Profil Anak** — [Sumber: lib/features/onboarding/**]
- Form profil anak: nama, tanggal lahir, jenis kelamin `'L'`/`'P'`, tipe persalinan (normal/caesar/other), wilayah lahir 4 level (Provinsi → Kota/Kabupaten → Kecamatan → Kelurahan), riwayat imunisasi, pengisian otomatis alamat dari profil orang tua — child_form_screen.dart baris 88-98, 958-1010, 1277; loader wilayah baris 100-155 (data dari API wilayah, lihat B.2 modul Lokasi).
- Batas date picker kelahiran: `firstDate: DateTime(2020)` s.d. `DateTime.now()` — child_form_screen.dart baris 164-184.
- Edit profil anak (mempertahankan imunisasi/createdAt/photoUrl lama) — edit_child_screen.dart baris 239-383.
- Update profil sosio-ekonomi orang tua bertahap (stepper) — complete_profile_screen.dart; `saveParentProfile` menandai `onboarding_step` dan `onboarding_complete` (onboarding_repository_impl.dart baris 46-49).
- Hapus anak = **hard delete** dokumen Firestore — `onboarding_repository_impl.dart deleteChild` baris 343-365 (`.delete()` di baris 353).

**Modul Dashboard Orang Tua** — [Sumber: lib/features/dashboard/**]
- Daftar anak + pilih anak aktif + ganti anak — dashboard_screen.dart baris 318-334; `selectedChildProvider`.
- Kartu ringkasan status gizi (Z-Score BB/U, PB/U-TB/U, BB/PB-BB/TB) per anak — child_dashboard_screen.dart baris 1483-1572.
- Tips tumbuh kembang harian: 3 tips statis berotasi tiap klik (`(_idx+1)%3`) dari 22 tips hardcoded — tips_hari_ini_card.dart baris 58; tip.dart `kWeeklyTips` baris 23.
- Quick menu 4 aksi (Input Pertumbuhan, Tes KPSP, Grafik, Riwayat) + tombol "Lihat Hasil & Rekomendasi" — child_dashboard_screen.dart baris 1598-1661.
- Cek daftar & update imunisasi anak (9 jenis, progress ring, bottom sheet update → `updateChild`) — child_dashboard_screen.dart baris 1663-1785, 2034-2268.
- Status perkembangan kognitif dari hasil KPSP terakhir — child_dashboard_screen.dart baris 1787-1976 (`kpspResultProvider`).
- Tambah anak dengan guard profil orang tua harus lengkap — dashboard_screen.dart baris 326-333, 446-503.
- Hapus anak dengan dialog konfirmasi — dashboard_screen.dart baris 505-580.
- Pull-to-refresh.invalidate provider — dashboard_screen.dart baris 212-227.
- Badge notifikasi belum dibaca ('9+') — dashboard_screen.dart baris 427.
- Banner "profil belum lengkap" + banner "izin notifikasi" — dashboard_screen.dart baris 293-311.
- Bottom navigation 4 tab (Beranda / Menu Gizi / MPASI / Profil) — lib/shared/widgets/app_bottom_nav.dart baris 9.

**Modul Pemantauan Pertumbuhan** — [Sumber: lib/features/growth/**]
- Input pengukuran berat & panjang/tinggi + tanggal ukur; label otomatis PB (<24 bln) vs TB (≥24 bln) — growth_input_screen.dart baris 120-190, 608-613, 651-663, 1435-1438.
- Mode edit rekaman lama (route membawa `recordId` + `existingData`) — app_router.dart baris 246-256; growth_input_screen.dart baris 59.
- Perhitungan Z-Score BB/U, PB/U-TB/U, BB/PB-BB/TB + label status gizi otomatis sebelum simpan — growth_repository_impl.dart `_enrichWithZScore` baris 557-590, `_mapStatusToString` baris 592-607.
- Kartu rentang normal referensi (min–max BB/TB) per usia & jenis kelamin — growth_input_screen.dart baris 719-800; `ZScoreCalculator.getNormalRange` (zscore_calculator.dart baris 467-478).
- Akordeon panduan pengukuran — growth_input_screen.dart baris 853.
- Grafik kurva pertumbuhan 3 indikator dengan garis referensi WHO −3SD/−2SD/Median/+2SD/+3SD — growth_chart_screen.dart baris 313-373, `_generateReferenceLines` 1853-1927, `_generateBBTBReferenceLines` 1782-1819.
- Tooltip titik data (tanggal, BB, TB, Z-Score) — growth_chart_screen.dart `_selectedSpots` baris 28-32.
- Riwayat pengukuran urut terbaru + edit + hapus per entri — growth_history_screen.dart baris 61-177.
- Notifikasi lokal/peringatan otomatis setelah simpan (4 skenario, id 9001-9004) — growth_provider.dart `_triggerCelebratoryAndRecommendation` baris 119-229.

**Modul Skrining Perkembangan (KPSP)** — [Sumber: lib/features/kpsp/**]
- Pemilihan kelompok usia otomatis dari usia anak (`KpspEngine.getEffectiveAgeGroup`) atau manual — kpsp_screen.dart baris 81; kpsp_engine.dart baris 155.
- Kuesioner wizard 10 soal, satu soal per layar, transisi geser/fade, tombol Ya/Tidak berbentuk pil — kpsp_screen.dart baris 25-37, 551-650; answer_pill.dart.
- Ilustrasi/gambar panduan stimulasi per soal (`assets/images/kpsp/kpsp_{usia}_{nomor}.png`) — kpsp_engine.dart `getImagePath` baris 125-128; aset 70 file PNG terverifikasi ada.
- Blokir navigasi bila soal belum dijawab; blokir submit bila belum lengkap — kpsp_screen.dart baris 724-732, 774-782.
- Hitung skor = jumlah jawaban "YA", interpretasi 3 tingkat, layar hasil + daftar intervensi — kpsp_screen.dart baris 87-95; kpsp_result_screen.dart baris 54-400; `KpspResultModel._interpretScore` (kpsp_result_model.dart baris 68-72).
- Simpan hasil (offline-first) dan riwayat — kpsp_repository_impl.dart baris 45-208.

**Modul Hasil & Rekomendasi** — [Sumber: lib/features/result/**, lib/features/recommendation/**]
- Layar ringkasan kesehatan gabungan status gizi + KPSP + rekomendasi gizi + stimulasi + imunisasi — result_screen.dart baris 309-1150.
- Rekomendasi gizi & stimulasi otomatis berdasarkan status gizi + interpretasi KPSP + kelompok usia — recommendation_engine.dart `generate` baris 11-107; data dari `assets/growmondata.json` via GrowmonDataEngine, fallback data statis recommendation_data.dart.
- Tingkat urgensi 3 level (`normal`/`warning`/`danger`) — recommendation_engine.dart baris 123-136.
- Cache hasil rekomendasi (Hive, TTL 1 jam) — recommendation_repository_impl.dart baris 24-48.

**Modul Edukasi Gizi & MPASI** — [Sumber: lib/features/dashboard/presentation/screens/]
- Menu Gizi Seimbang "Isi Piringku" 4 tab (ibu hamil, menyusui, 6-23 bln dll) dari `assets/growmondata.json` `rekomendasi_gizi` — balanced_nutrition_menu_screen.dart baris 79-105.
- Kebutuhan gizi spesifik usia (energi, tekstur, porsi, frekuensi, cairan, komponen makanan) — age_specific_nutrition_screen.dart baris 42-81, 445-477.
- Panduan MPASI 4 tab usia (0–6, 6–8, 9–11, 12–23 bulan) dari `assets/mpasi_gizi_kia2024.json` — mpasi_guide_screen.dart baris 42-47, 311-336.
- MPASI spesifik usia + resep (bahan, takaran, cara membuat, nilai gizi, buah pendamping, gambar resep) dari `assets/resep_mpasi.json` — age_specific_mpasi_screen.dart baris 96-143, 412-444; mpasi_guide_screen.dart baris 315-327, 1401-1574.
- Suplemen wajib & makanan selingan untuk kelompok 12–23 bulan — mpasi_guide_screen.dart baris 334, 381, 684-714; age_specific_mpasi_screen.dart baris 1467.

**Modul Faskes Terdekat** — [Sumber: lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart]
- Daftar fasilitas kesehatan (Puskesmas/Pustu/Posyandu) + alamat + badge jenis + tombol "Petunjuk Arah (Maps)" yang membuka tautan Google Maps via `url_launcher` — baris 14-70, 77-94, 650-653, 773-805.
- Filter berbasis kecamatan orang tua — baris 168-192 (lihat batasannya di B.3).

**Modul Notifikasi** — [Sumber: lib/core/notifications/**, lib/features/auth/presentation/providers/notification_provider.dart]
- 3 channel Android: `growmon_main` "Growmon Notifikasi", `growmon_achievement` "Pencapaian Si Kecil", `growmon_tips` "Tips & Gizi" — notification_service.dart baris 74-96.
- Pengingat penimbangan bulanan (interval/judul/body dari Remote Config, placeholder `{childName}`) — `scheduleMonthlyReminder` baris 318-353.
- Pengingat H-1 imunisasi — `scheduleImmunizationReminder` baris 356-387.
- Pengingat milestone KPSP usia 6/9/12/15/18/21/24 bulan pukul 08:00 — `scheduleKpspMilestoneReminder` baris 391-429; `notification_provider.dart` baris 140.
- Pengingat ulang tahun anak pukul 08:00 — `scheduleBirthdayReminder` baris 432-471.
- Pengingat "anniversary" bulanan pemakaian (12 id) — `scheduleMonthlyAnniversaryReminders` baris 487-528.
- Pesan pencapaian/risiko lokal setelah input pertumbuhan — growth_provider.dart baris 194-229.
- Inbox riwayat notifikasi (maks 50 item, dedup 60 menit, kategori otomatis) + layar log — notification_service.dart `saveNotification` baris 588-634; notification_screen.dart baris 32-105.
- Permintaan izin notifikasi (Android 13+ `requestNotificationsPermission`, iOS provisional settings), deteksi `permanentlyDenied`, tombol ke pengaturan app — notification_service.dart baris 152-240; notification_permission_sheet.dart; notification_permission_banner.dart.
- FCM foreground+background handler — notification_service.dart baris 26-56.

**Modul Profil & Pengaturan** — [Sumber: lib/features/profile/**]
- Halaman profil dengan header, badge verifikasi, kartu akun, kartu sosial-ekonomi — profile_screen.dart, sliver_profile_header.dart baris 74-82, akun_card.dart, sosial_ekonomi_card.dart.
- Edit profil (nama, no. HP, domisili, umur, pendidikan, pekerjaan, penghasilan) — edit_profile_screen.dart baris 362-474.
- Lengkapi profil sosiodemografi bertahap — complete_profile_screen.dart.
- Ganti password — change_password_screen.dart baris 41-83.
- Ganti email dengan verifikasi — change_email_screen.dart.
- Halaman Tentang Aplikasi (versi, acuan standar, tim peneliti) — about_app_screen.dart baris 103, 194-216.
- Logout dengan dialog konfirmasi — logout_button.dart, confirm_dialog.dart.

**Modul Admin / Tenaga Kesehatan** — [Sumber: lib/features/admin/**]
- Dashboard agregat dengan 3 tab: **Dashboard**, **Statistik**, **Laporan** — admin_dashboard_tab.dart baris 16-20.
- 8 kartu statistik (termasuk "Belum Diukur", "Belum Tes") — admin_dashboard_data_tab.dart `_buildStatCards` baris 242-288.
- Grafik distribusi status gizi: donut, bar vertikal, bar horizontal (label 7 kategori: Gizi Baik, Gizi Kurang, Gizi Buruk, Berisiko Gizi Lebih, Gizi Lebih, Obesitas, Belum Diukur) — charts/pie_donut_chart.dart, bar_status_chart.dart baris 26, horizontal_bar.dart baris 24.
- Tile cakupan imunisasi per anak — charts/vaccine_tile.dart.
- Tabel "DATA ANAK TERDAFTAR" dengan pagination murni klien (10 baris/halaman), search nama anak/ibu, sort Terbaru/Terlama, filter status gizi — admin_dashboard_data_tab.dart baris 41-48, 145-149, 710-928.
- Detail rekam anak per anak (2 tab: Riwayat Pertumbuhan, Riwayat KPSP) + profil orang tua + status imunisasi — admin_child_detail_screen.dart baris 63, 184-185, 78-132, 1143-1175.
- Ekspor **PDF** dan **Excel** daftar anak + dibagikan via share sheet — admin_repository_impl.dart `exportPdf` baris 214-354, `exportExcel` baris 373-534; admin_dashboard_report_tab.dart baris 28-80.
- Refresh manual, banner gagal muat, skeleton loading — admin_dashboard_data_tab.dart baris 153-155, 186, 750-819.
- Logout dari tab admin — admin_dashboard_tab.dart baris 57.

**Modul Sinkronisasi Offline (infrastruktur fitur)** — [Sumber: lib/core/sync/**]
- Deteksi koneksi riil (DNS lookup + GET `clients3.google.com/generate_204`, timer 10 detik) — connectivity_service.dart baris 74, 104-118.
- Operasi tulis dibungkus `SyncOperation` dan masuk antrean Hive `sync_queue` (FIFO urut `createdAt`) — sync_queue.dart baris 7-16, 94-114.
- Proses antrean otomatis saat online — `syncOnConnectProvider` (sync_engine.dart baris 128-133), dipicu `ref.watch(syncOnConnectProvider)` di main.dart baris 68.
- Retry maks 3, invalidasi cache per tipe operasi — sync_engine.dart baris 16, 52-109.

**Fitur ekspor (hanya ada di modul admin):** PDF (`pdf` package, A4 landscape, 8 kolom, footer `'© 2026 Growmon'`) dan Excel (sheet `'Data Anak Growmon'`, ringkasan agregat), dibagikan dengan `Share.shareXFiles`. [Sumber: lib/features/admin/data/admin_repository_impl.dart — baris 214, 373; lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart — baris 28-80]. **TIDAK DITEMUKAN DI PROYEK:** ekspor PDF/Excel di sisi orang tua (growth, kpsp, result).

#### B.3 Daftar fitur yang TIDAK ADA / BELUM JADI / MASIH DALAM RENCANA

| Status | Item | Bukti |
|---|---|---|
| Belum jadi (guard eksplisit, ada teks "masih dalam tahap pengembangan") | Rekomendasi gizi untuk anak ≥ 24 bulan | [Sumber: lib/core/router/app_router.dart — baris 350-360, `_FeatureUnavailableScreen`] |
| Belum jadi (guard eksplisit) | Panduan MPASI untuk anak ≥ 24 bulan | [Sumber: lib/core/router/app_router.dart — baris 380-390] |
| Beta/terbatas | Dashboard anak menampilkan banner "VERSI BETA" menggantikan isi saat `ageMonths >= 25` | [Sumber: lib/features/dashboard/presentation/screens/child_dashboard_screen.dart — baris 210, 219-228, 267-621] |
| Belum jadi | Faskes hanya tersedia untuk kecamatan "pantai labu" dan "polonia"; kecamatan lain menampilkan layar "SEGERA HADIR" | [Sumber: lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart — baris 168-192, 269-479] |
| **UI hantu / stub** | Filter wilayah admin (Provinsi/Kota/Kecamatan/Kelurahan): 4 fungsi loader hanya `Future.delayed(500ms)` lalu mengembalikan list kosong; bottom sheet hanya merender judul + tombol "Terapkan Filter" tanpa satu pun dropdown | [Sumber: lib/features/admin/presentation/screens/admin_dashboard_data_tab.dart — `_loadProvinces` baris 1158-1172 (berisi `// TODO: Implement location loading` baris 1161), `_loadCities` 1174-1187, `_loadDistricts` 1189-1202, `_loadVillages` 1204-1217, `build` 1219-1274] |
| **Parameter mati** | `provinceFilter`, `kecamatanFilter`, `kelurahanFilter`, `sortBy` pada interface admin tidak pernah diteruskan ke repository | [Sumber: lib/features/admin/presentation/providers/admin_provider.dart — `_fetchPage` baris 220-254 (hanya mengirim 4 argumen, baris 225-230); lib/features/admin/domain/admin_repository.dart — baris 16-26] |
| **Paginasi semu** | `getChildrenPage` menarik SELURUH collectionGroup `children` tanpa `limit`; `const hasMore = false` | [Sumber: lib/features/admin/data/admin_repository_impl.dart — baris 79-89] |
| **Stub** | `getStats()` mengembalikan `AdminStats.empty`; statistik sebenarnya dihitung di klien oleh `computeStatsFromEntries` | [Sumber: lib/features/admin/data/admin_repository_impl.dart — baris 21-24] |
| **No-op** | `_applyClientFilters` pada tab Laporan hanya `return allEntries;` → ekspor mengabaikan filter aktif di layar | [Sumber: lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart — baris 24-26] |
| **Tidak bisa dipakai dari UI** | Hapus akun: `reauthenticateAndDeleteAccount` terdefinisi tapi **nol call-site**; baris menu "Hapus Akun" dibuat tanpa `onTap` sehingga tidak bisa ditekan | [Sumber: lib/features/auth/presentation/providers/auth_provider.dart — baris 180-282; lib/features/profile/presentation/widgets/cards/akun_card.dart — baris 36-44; lib/shared/widgets/common/info_row.dart — baris 67] |
| **Flag mati** | `isAdminExportEnabled` (Remote Config `feature_admin_export_enabled`) tidak pernah dibaca kode | [Sumber: lib/core/remote_config/remote_config_service.dart — baris 93; hasil grep: 1 kemunculan (definisi) saja] |
| **Provider mati** | `exportPdfProvider` / `exportExcelProvider` tidak dipakai (tab laporan memanggil repository langsung) | [Sumber: lib/features/admin/presentation/providers/admin_provider.dart — baris 258, 264] |
| **Fungsi mati** | `updateProfile` + `_updateProfileOffline` (auth repo) dan `getUserRole` tidak pernah dipanggil | [Sumber: lib/features/auth/data/auth_repository_impl.dart — baris 221-271, 407-415] |
| **Modul terisolasi (dead code)** | Seluruh `lib/features/profile/{domain,data,providers}` (profile_repository.dart, profile_repository_impl.dart, profile_provider.dart) tidak diimpor file mana pun | [Sumber: hasil grep `ProfileRepository` — 5 kemunculan semuanya di dalam slice itu sendiri] |
| **Dead code** | `lib/features/growth/data/models/zscore_info.dart` (`ZScoreInfo`, `ChartLegendItem`, `kZScoreLegendItems`) tidak dipakai; komentar di chart: "ChartLegendItem class removed - using _ZInfo instead" | [Sumber: lib/features/growth/data/models/zscore_info.dart — baris 5-36; lib/features/growth/presentation/screens/growth_chart_screen.dart — baris 1963] |
| **Filter mati** | Chip filter waktu grafik ("3 Bln" / "6 Bln" / "Semua") punya fungsi `_filterRecords` & `_buildFilterChips` tetapi `_buildFilterChips` tidak dipanggil dalam `_buildContent` | [Sumber: lib/features/growth/presentation/screens/growth_chart_screen.dart — baris 25-26, 124, 963, 233-311] |
| **Widget mati** | `_buildRecommendationSection`, `_buildStatusGuideCard`, `_buildNutritionCard`, `_buildStimulationCard` didefinisikan tapi tidak dipanggil | [Sumber: lib/features/growth/presentation/screens/growth_chart_screen.dart — baris 619, 673, 771, 867] |
| **Widget shared tidak terpakai** | `AppCard`, `AppCheckboxList`, `AppPillSelector`/`PillOption`, `EmptyState`, `ErrorState` (setiap layar membuat versi privat sendiri) | [Sumber: grep — `AppCard` hanya muncul di lib/shared/widgets/app_card.dart; `AppCheckboxList` lib/shared/widgets/app_checkbox_list.dart baris 6; `AppPillSelector` app_pill_selector.dart baris 7,15; `app_states.dart` baris 7,68] |
| **Widget orphan** | `HealthcareSection` + `FacilityCard` (pemakaian `LocationConstants.puskesmasList/posyanduList`) tidak dipakai layar mana pun | [Sumber: grep `HealthcareSection`/`FacilityCard` — hanya merujuk satu sama lain di lib/features/dashboard/presentation/widgets/facility/*] |
| **Data field tidak pernah diisi** | `head_circumference_cm` dan `zscore_hcfa` ada di skema tetapi tidak ada field-nya di model & tidak pernah ditulis/dibaca | [Sumber: lib/core/firebase/firestore_schema.dart — baris 49, 53; lib/shared/models/growth_data_model.dart — tidak punya field lingkar kepala; hasil grep 0 pemakaian] |
| **Fitur tidak diimplementasikan sama sekali** | Unggah/ambil foto anak: package `image_picker` dideklarasikan tetapi **0 import** di `lib/`; `FirebaseStorage` 0 pemakaian; variabel `String? photoUrl;` di form anak dideklarasikan tapi tidak pernah dipakai | [Sumber: pubspec.yaml — baris 47, 41; hasil grep `ImagePicker|image_picker|FirebaseStorage|pickImage` di lib → **0 hasil**; lib/features/onboarding/presentation/screens/child_form_screen.dart — baris 218] |
| **Data field tidak pernah ditulis** | Field `photo_url` anak hanya terisi untuk akun Google (orang tua), bukan anak | [Sumber: lib/features/auth/data/auth_repository_impl.dart — baris 321-348] |
| **Komentar vs kode tidak cocok** | `deleteChild` dikomentari "soft delete" tetapi melakukan `.delete()` (hard delete); filter `deleted` dibaca tetapi field `deleted` tidak pernah ditulis | [Sumber: lib/features/onboarding/presentation/providers/onboarding_provider.dart — baris 114; lib/features/onboarding/data/onboarding_repository_impl.dart — baris 343-365; lib/features/auth/presentation/providers/auth_provider.dart — baris 52] |
| **Komentar vs kode tidak cocok** | Komentar `getImagePath` menyebut "Hanya usia 6 dan 9 bulan yang memiliki gambar", kodenya mengembalikan path untuk 7 kelompok usia | [Sumber: lib/core/utils/kpsp_engine.dart — baris 122-128] |
| **Prompt sengaja dihapus** | Prompt izin notifikasi dipindah/dihapus dari splash (komentar migrasi) | [Sumber: lib/features/splash/presentation/screens/splash_screen.dart — baris 157-158; lib/features/dashboard/presentation/widgets/notification_permission_sheet.dart — baris 7] |
| **Cabul tak terjangkau** | `profile_screen.dart` `final isGoogle = false;` (didahului `// TODO: Add isGoogle check via AuthNotifier or auth provider`) → cabang UI akun Google mati | [Sumber: lib/features/profile/presentation/screens/profile_screen.dart — baris 154-155] |
| **UI error tak terjangkau** | `revert_email_change_screen.dart`: `_isError` tidak pernah di-set `true`; `_errorMessage` dideklarasikan `final` | [Sumber: lib/features/profile/presentation/screens/revert_email_change_screen.dart — baris 26-27, 144, 339, 532] |
| **Tidak ada fitur tulis** | Dashboard admin **read-only murni**: tidak ada satu pun `.set(`/`.update(`/`.add()` di `lib/features/admin`, dan tidak ada `TextField`/`TextEditingController` di layar detail anak → **tidak ada form catatan intervensi nakes** | [Sumber: hasil grep di lib/features/admin → 0 hasil (kecuali `.delete()` objek Excel baris 376); lib/features/admin/presentation/screens/admin_child_detail_screen.dart — 2155 baris tanpa input field] |
| **Konsisten tapi tidak lengkap** | `pageSize = 20` dideklarasikan & didokumentasikan ("20 per halaman") tetapi admin memakai `_kPageSize = 10` | [Sumber: lib/core/constants/app_constants.dart — baris 115; lib/features/admin/domain/admin_repository.dart — baris 11; lib/features/admin/presentation/screens/admin_dashboard_data_tab.dart — baris 48] |
| **CTA disembunyikan** | Tombol/CTA YouTube pada kartu ASI grup 0 disembunyikan di dua layar edukasi | [Sumber: lib/features/dashboard/presentation/screens/mpasi_guide_screen.dart — baris 146; balanced_nutrition_menu_screen.dart — baris 140; aset `assets/icons/youtube.png` tersedia] |
| **iOS** | Konfigurasi Firebase iOS belum ada (melempar `UnsupportedError`) → build iOS tidak dapat berjalan dengan backend | [Sumber: lib/core/firebase/firebase_options.dart — baris 13-16] |
| **TIDAK DITEMUKAN DI PROYEK** | Dokumen rencana/rekan kerja/roadmap (tidak ada file plan; `plan.md` 518 baris pernah ada lalu dihapus pada commit `9eb1de0` "Penyesuaian akhir") | [Sumber: `git log --numstat` commit 9eb1de0 — `-518 plan.md`] |
| **Dinyatakan sebagai rencana oleh pengembang (bukan dokumen proyek)** | "Menyelesaikan **Growmon** sampai rilis stabil di Play Store" | [Sumber: PROFILE-README.md — baris 49; file tidak git-tracked, merupakan README profil GitHub pribadi] |

Jumlah TODO/FIXME aktual di kode: **2** (`grep -rn "TODO\|FIXME" lib --include='*.dart' | wc -l`) — keduanya dikutip di tabel atas (`admin_dashboard_data_tab.dart:1161`, `profile_screen.dart:154`).

#### B.4 Pengguna aplikasi: daftar peran persis dari kode

| Peran (nilai persis) | konstanta | Cara ditulis |
|---|---|---|
| `parent` | `AppConstants.roleParent = 'parent'` [Sumber: lib/core/constants/app_constants.dart — baris 60] | Ditulis saat registrasi email [Sumber: lib/features/auth/data/auth_repository_impl.dart — baris 59] dan saat sign-in Google (default model `role = 'parent'`) [Sumber: lib/shared/models/parent_model.dart — baris 29] |
| `admin` | `AppConstants.roleAdmin = 'admin'` [Sumber: lib/core/constants/app_constants.dart — baris 61] | **TIDAK ADA KODE YANG PERNAH MENULIS `role = 'admin'`.** **TURUNAN DARI KODE:** akun admin harus dibuat/diubah manual di Firebase Console. |

Hak akses yang **terbukti di aturan backend** [Sumber: firestore.rules]:
| Aksi | `parent` (owner) | `admin` | anonim/belum login |
|---|---|---|---|
| Baca `users/{uid}` milik sendiri | YA (`isOwner(uid)` baris 26) | YA (baris 26 via `isAdmin()`) | TIDAK |
| Buat `users/{uid}` sendiri | YA (baris 29) | TIDAK (harus owner) | TIDAK |
| Update profil sendiri | YA, **dengan larangan mengubah key `uid` dan `role`** (baris 32-34) | TIDAK (bukan owner) | TIDAK |
| Hapus profil sendiri | YA (baris 37) | TIDAK | TIDAK |
| CRUD subcollection `children`, `growth_records`, `kpsp_results` milik sendiri | YA (baris 42, 46, 51 `read, write: if isOwner(uid)`) | **TIDAK ada tulis** untuk data milik orang lain | TIDAK |
| **Baca lintas pengguna** (collectionGroup `children` / `growth_records` / `kpsp_results`) | TIDAK (hanya subtree miliknya) | YA (baris 58-68) | TIDAK |
| Baca `app_config/{key}` | YA bila login (baris 73) | YA | TIDAK |
| Tulis `app_config/{key}` | TIDAK | YA (baris 75) | TIDAK |

Catatan: `isAdmin()` membaca dokumen `users/{uid}.data.role == 'admin'`, **bukan custom claims** [Sumber: firestore.rules — baris 18-21, komentar baris 17].

**Peran ketiga yang tidak terdokumentasi tapi dibedakan di kode:** akun "belum diverifikasi email"-nya `parent` — diblokir router & login sebelum masuk dashboard [Sumber: lib/core/router/app_router.dart — baris 86-88; lib/features/auth/presentation/screens/login_screen.dart — baris 82-88; lib/features/splash/presentation/screens/splash_screen.dart — baris 111-113].

**Jumlah peran pengguna: 2** (`parent`, `admin`) — dihitung dari konstanta di `app_constants.dart` baris 60-61 dan dari cabang `role` di `firestore.rules`/`splash_screen.dart`.

---

### C. TEKNOLOGI DAN ALAT

Versi pada kolom "Versi Persis" adalah **versi hasil resolusi** yang tercatat di `pubspec.lock` (bukan constraint di `pubspec.yaml`), kecuali disebutkan lain. Fungsi "terbukti dari kode" ditandai dengan file yang meng-`import package:...` — jumlah file pengguna hasil `grep -rl "package:<nama>/" lib --include='*.dart' | wc -l`.

#### C.1 Bahasa, framework, dan runtime

| Nama | Versi Persis | Fungsi di Proyek Ini (terbukti) | Sumber |
|---|---|---|---|
| Dart SDK | Constraint proyek `sdk: ^3.7.2`; lock meminta `>=3.10.3 <4.0.0` | Bahasa pemrograman seluruh `lib/` (184 file `.dart`) | [Sumber: pubspec.yaml — baris 8-9; pubspec.lock — blok `sdks`] |
| Flutter SDK | Lock `flutter: ">=3.38.4"`; `flutter` & `flutter_test` = entri SDK (`0.0.0` di lock) | Framework UI; `runApp`, `MaterialApp.router` | [Sumber: pubspec.yaml — baris 12-15; pubspec.lock — blok `sdks`; lib/main.dart — baris 40, 70] |
| Flutter/Dart pada mesin development | Flutter **3.41.9** channel stable (revision 00b0c91f06), Dart **3.11.5**, DevTools 2.54.2 | Nilai ini dari perintah `flutter --version` di mesin ini, **bukan** pin versi di repo → hanya membuktikan toolchain yang dipakai saat berkas diperiksa | [Sumber: eksekusi `flutter --version` 2026-11-04] |
| flutter_localizations | (SDK, `0.0.0`) | Locale `id_ID` untuk widget Material (date picker) — 9 file mengimpor `intl` | [Sumber: pubspec.yaml — baris 14-15; lib/main.dart — baris 4, 76-85] |
| Material 3 | Tema manual | `AppTheme.lightTheme`, `useMaterialFonts` | [Sumber: lib/core/theme/app_theme.dart — baris 10-142; lib/main.dart — baris 73] |

#### C.2 State management, routing, UI

| Nama | Versi Persis | Fungsi (bukti) | Sumber |
|---|---|---|---|
| flutter_riverpod | 2.6.1 | State/DI: `ProviderScope` (main.dart:40), 9 file provider di `lib/features/*/presentation/providers/` | [Sumber: pubspec.yaml — baris 23; pubspec.lock; lib/main.dart — baris 5] |
| go_router | 15.1.3 | `GoRouter` deklaratif + `redirect` auth guard + 35 `GoRoute` | [Sumber: pubspec.yaml — baris 24; pubspec.lock; lib/core/router/app_router.dart — baris 58-413] |
| fl_chart | 0.70.2 | Grafik pertumbuhan (line chart + garis referensi SD) dan grafik dashboard admin | [Sumber: pubspec.yaml — baris 19; lib/features/growth/presentation/screens/growth_chart_screen.dart; lib/features/admin/presentation/widgets/charts/*] |
| shimmer | 3.0.0 | Skeleton loading; 9 file import | [Sumber: pubspec.yaml — baris 18; grep: 9 file, mis. lib/features/admin/presentation/widgets/shimmer_box.dart] |
| font_awesome_flutter | 11.0.0 | Ikon; dipakai 4 file | [Sumber: pubspec.yaml — baris 33; grep: 4 file] |
| flutter_svg | 2.2.4 (lock) | **Deklarasi saja — 0 file `lib/` mengimpornya** | [Sumber: pubspec.yaml — baris 20; pubspec.lock; grep `package:flutter_svg/` = 0] |
| cupertino_icons | 1.0.9 | Aset ikon Cupertino (dipakai implisit oleh widget Material/Cupertino, 0 import eksplisit) | [Sumber: pubspec.yaml — baris 32; grep = 0 import] |
| Plus Jakarta Sans | 14 file TTF (ExtraLight→ExtraBold + italic) | Font utama, `fontFamily: 'PlusJakartaSans'`, fallback `Roboto` | [Sumber: pubspec.yaml — baris 112-142; lib/core/theme/app_typography.dart — baris 5, 12, 73-96; hasil `ls assets/fonts`] |

#### C.3 Backend Firebase

| Nama | Versi Persis | Fungsi (bukti) | Sumber |
|---|---|---|---|
| firebase_core | 3.15.2 | `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` | [Sumber: pubspec.yaml — baris 36; pubspec.lock; lib/main.dart — baris 23-25] |
| firebase_auth | 5.7.0 | Login/register/verifikasi email/reset password/reauth; `setLanguageCode('id')` | [Sumber: pubspec.yaml — baris 37; lib/features/auth/data/auth_repository_impl.dart (24 metode, baris 30-497); lib/main.dart — baris 26] |
| cloud_firestore | 5.6.12 | Database cloud utama; `collectionGroup`, `Timestamp`, `FieldValue.serverTimestamp()` | [Sumber: pubspec.yaml — baris 38; lib/features/admin/data/admin_repository_impl.dart — baris 79-81; lib/core/sync/sync_engine.dart — baris 52-72] |
| firebase_messaging | 15.2.10 | FCM push + background handler + `requestPermission` | [Sumber: pubspec.yaml — baris 39; lib/core/notifications/notification_service.dart — baris 26-36, 152-195] |
| firebase_remote_config | 5.5.0 | Konfigurasi dinamis: 11 kunci (versi minimum, feature flag, reminder, maintenance) | [Sumber: pubspec.yaml — baris 40; lib/core/remote_config/remote_config_service.dart — baris 9-35, 54-64] |
| firebase_storage | 12.4.10 | **Deklarasi saja — 0 file `lib/` mengimpornya; `storageBucket` hanya tercantum di firebase_options** | [Sumber: pubspec.yaml — baris 41; grep `package:firebase_storage/` = 0; lib/core/firebase/firebase_options.dart — baris 31, 40] |
| google_sign_in | 6.3.0 | Social login; `GoogleSignIn(scopes: ['email','profile'], serverClientId: <nama field: serverClientId — nilai tidak ditampilkan>)` | [Sumber: pubspec.yaml — baris 44; lib/core/auth/social_auth_service.dart — baris 9-48] |

Identitas proyek Firebase (bukan rahasia; nilai field `apiKey` pada kedua entri **tidak ditampilkan**): `projectId: growmon-app`, `authDomain: growmon-app.firebaseapp.com`, `messagingSenderId: 724207295483`, `storageBucket: growmon-app.firebasestorage.app`, Android `appId: 1:724207295483:android:b025899b87a6b7df0bc95e`. [Sumber: lib/core/firebase/firebase_options.dart — baris 25-41; .firebaserc — baris 3]. **Temuan faktual:** entri `web` memakai `appId` dengan prefix `android:` (baris 27-28) → **TURUNAN DARI KODE**: diduga salin-tempel dari blok android; konsekuensinya tidak dapat diverifikasi dari repo.

#### C.4 Basis data & penyimpanan lokal

| Nama | Versi Persis | Fungsi (bukti) | Sumber |
|---|---|---|---|
| Cloud Firestore | (NoSQL dokumen, serverless; versi server tidak tercatat di proyek) | Database utama: 5 koleksi, subcollection per user, 5 komposit indeks, aturan keamanan `rules_version = '2'` | [Sumber: firestore.rules; firestore.indexes.json; lib/core/firebase/firestore_schema.dart — baris 5-9] |
| hive | 2.2.3 | Database NoSQL lokal (offline cache + antrean sinkronisasi), 9 box | [Sumber: pubspec.yaml — baris 51; lib/core/cache/cache_keys.dart — baris 5-13] |
| hive_flutter | 1.1.0 | `Hive.initFlutter()` di `main()` | [Sumber: pubspec.yaml — baris 50; lib/main.dart — baris 6, 28] |
| hive_generator | 2.0.1 (dev) | Generator adapter Hive — **0 file `.g.dart` ada di `lib/`** → **TURUNAN DARI KODE:** adapter tidak dipakai; data disimpan sebagai `Map`/`jsonEncode` polos | [Sumber: pubspec.yaml — baris 79; `find lib -name '*.g.dart' \| wc -l` = 0; lib/core/cache/hive_cache_service.dart — baris 37-45] |
| shared_preferences | 2.5.5 | Flag preferensi sederhana, mis. `'notif_prompt_shown'` | [Sumber: pubspec.yaml — baris 52; lib/features/auth/presentation/providers/notification_provider.dart — baris 14, 18-45] |
| Enkripsi at-rest Hive | — | **TIDAK DITEMUKAN DI PROYEK** — `Hive.openBox` dipakai tanpa `AESCipher`/`isSecure` | [Sumber: lib/core/cache/hive_cache_service.dart — `initBoxes` baris 103-115] |

#### C.5 Library fungsional penting (hanya yang benar-benar diimpor)

| Nama | Versi Persis | Fungsi (bukti) | Sumber |
|---|---|---|---|
| connectivity_plus | 6.1.5 | Deteksi online/offline pemicu sync | [Sumber: pubspec.yaml — baris 55; lib/core/network/connectivity_service.dart — 1 file import] |
| flutter_local_notifications | 18.0.1 | Notifikasi lokal, 3 channel, `zonedSchedule` | [Sumber: pubspec.yaml — baris 58; lib/core/notifications/notification_service.dart] |
| timezone | 0.9.4 | `initializeTimeZones()`, TZ `Asia/Jakarta` untuk penjadwalan | [Sumber: pubspec.yaml — baris 59; lib/main.dart — baris 14, 32; lib/core/notifications/notification_service.dart — baris 541-544] |
| permission_handler | 11.4.0 | Cek status izin notifikasi Android (`Permission.notification.status`) | [Sumber: pubspec.yaml — baris 60; grep: 1 file; lib/core/notifications/notification_service.dart — baris 224-226] |
| path_provider | 2.1.5 | Direktori temp untuk file ekspor | [Sumber: pubspec.yaml — baris 28; lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart — baris 40, 69] |
| pdf | 3.12.0 | Ekspor PDF laporan admin (`pw.Document`, `MultiPage`, A4 landscape) | [Sumber: pubspec.yaml — baris 67; grep: 1 file; lib/features/admin/data/admin_repository_impl.dart — `exportPdf` baris 214-354] |
| excel | 4.0.6 | Ekspor XLSX (`excel.delete('Sheet1')`, `encode()`) | [Sumber: pubspec.yaml — baris 68; grep: 1 file; lib/features/admin/data/admin_repository_impl.dart — `exportExcel` baris 373-534] |
| share_plus | 10.1.4 | Share sheet file ekspor (`Share.shareXFiles`) | [Sumber: pubspec.yaml — baris 27; grep: 1 file; lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart — baris 42-44, 71] |
| url_launcher | 6.3.2 | Membuka tautan Google Maps arah faskes & tautan update aplikasi | [Sumber: pubspec.yaml — baris 69; grep: 6 file; lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart — `_launchMaps` baris 77-94] |
| http | 1.6.0 | Pemanggilan API wilayah Indonesia (provinsi s.d. desa) | [Sumber: pubspec.yaml — baris 70; grep: 2 file; lib/core/location/location_service.dart — baris 48, 98-132] |
| intl | 0.20.2 | Format tanggal Indonesia (`dd MMMM yyyy`), 9 file | [Sumber: pubspec.yaml — baris 29; lib/core/utils/date_utils.dart — baris 28-38] |
| package_info_plus | 8.3.1 | Versi aplikasi untuk pengecekan force update | [Sumber: pubspec.yaml — baris 64; grep: 1 file; lib/core/remote_config/app_version_service.dart] |
| image_picker | 1.2.2 (lock) | **Deklarasi saja — 0 import di `lib/`** (fitur ambil foto tidak diimplementasikan) | [Sumber: pubspec.yaml — baris 47; grep `package:image_picker/` = 0] |
| in_app_update | 4.2.5 (lock) | **Deklarasi saja — 0 import di `lib/`**; update ditangani lewat Remote Config + `url_launcher` | [Sumber: pubspec.yaml — baris 63; grep = 0; lib/features/splash/presentation/screens/splash_screen.dart — baris 286-288] |

#### C.6 Alat pendukung yang terbukti dipakai

| Alat | Versi Persis | Bukti pemakaian | Sumber |
|---|---|---|---|
| Flutter CLI (`flutter pub get`, `flutter test`, `flutter build`, `flutter analyze`) | 3.41.9 pada mesin ini | Perintah terdokumentasi di README; `flutter test` benar-benar dijalankan saat dossier ini dibuat | [Sumber: README.md — baris 55-64, 136-160; eksekusi nyata di Bagian E.3] |
| `dart run build_runner build` | (bagian dari SDK Dart) | Terdokumentasi untuk generate adapter Hive | [Sumber: README.md — baris 60] |
| Package manager | pub (Dart) | `pubspec.yaml` + `pubspec.lock` | [Sumber: pubspec.lock] |
| Gradle | 8.14-all | `distributionUrl` wrapper | [Sumber: android/gradle/wrapper/gradle-wrapper.properties] |
| Android Gradle Plugin | 8.11.1 | `settings.gradle.kts` | [Sumber: android/settings.gradle.kts — baris 21-27] |
| Kotlin Android plugin | 2.2.0 | `settings.gradle.kts`; `jvmTarget = JVM_17` | [Sumber: android/settings.gradle.kts — baris 21-27; android/app/build.gradle.kts — baris 30] |
| Java toolchain | `VERSION_17` | `compileOptions`/`jvmTarget` | [Sumber: android/app/build.gradle.kts — baris 21-22, 30] |
| google-services plugin | 4.4.2 | plugin yang dideklarasikan | [Sumber: android/settings.gradle.kts — baris 21-27] |
| Firebase BoM (Android) | 34.12.0 | dependensi BoM + auth/firestore/messaging/config/analytics | [Sumber: android/app/build.gradle.kts — baris 80, 83-87] |
| Crashlytics plugin | 3.0.2 | **dideklarasikan tetapi DI-COMMENT/dinonaktifkan** di `app/build.gradle.kts` baris 11-12 | [Sumber: android/settings.gradle.kts — baris 21-27; android/app/build.gradle.kts — baris 11-12] |
| MultiDex | androidx.multidex:multidex:2.0.1 | diaktifkan `multiDexEnabled` | [Sumber: android/app/build.gradle.kts — baris 42, 90] |
| desugar_jdk_libs | 2.0.4 | `coreLibraryDesugaring` | [Sumber: android/app/build.gradle.kts — baris 93] |
| flutter_launcher_icons | 0.14.4 (dev) | Generate ikon Android/iOS/Web, `image_path: assets/images/icon.png` | [Sumber: pubspec.yaml — baris 81, 83-91] |
| firebase CLI (firebase-tools) | Versi **TIDAK DITEMUKAN DI PROYEK** | **TURUNAN DARI KODE:** adanya `firebase.json`, `.firebaserc`, `firestore.rules`, `firestore.indexes.json` dan cache deploy `.firebase/hosting.*.cache` | [Sumber: firebase.json; .firebaserc; hasil `ls -a .firebase/`] |
| flutter_lints | 6.0.0 (dev) | `analysis_options.yaml` hanya `include: package:flutter_lints/flutter.yaml` (0 aturan custom, 0 ignore eksplisit) | [Sumber: pubspec.yaml — baris 77; analysis_options.yaml] |
| mocktail | 1.0.5 (dev) | **Deklarasi saja — 0 file test mengimpornya** | [Sumber: pubspec.yaml — baris 80; grep `package:mocktail/` di test = 0] |
| build_runner | 2.4.13 (dev) | code-gen (lihat catatan `.g.dart` di C.4) | [Sumber: pubspec.yaml — baris 78] |
| GitHub Actions | `Platane/snk@v3`, `crazy-max/ghaction-github-pages@v3.1.0`, cron `0 0 * * *` | Berkas `PROFILE-snake.yml` adalah workflow untuk repo profil pribadi, dan folder `.github/` **TIDAK ADA** di repo ini. workflow `integration_tests.yml` (162 baris) **pernah ada lalu dihapus** pada commit `9eb1de0` | [Sumber: PROFILE-snake.yml — baris komentar atas & step; `ls .github` = tidak ada; `git log --numstat` commit 9eb1de0] |
| Tooling agen AI (bukan bagian aplikasi) | `skills-lock.json` versi 1 mengunci skill dari repo GitHub `firebase/agent-skills` (Genkit Dart/Go/JS/Python, Firebase basics dsb.); `.agents/skills/` berisi salinan SKILL.md; `.claude/settings.local.json` berisi allowlist permission Bash | [Sumber: skills-lock.json; .agents/skills/; .claude/settings.local.json] |
| Postman / CI / Docker / k6 / alat uji lain | **TIDAK DITEMUKAN DI PROYEK** | — |

#### C.7 Server / hosting / domain (hanya yang terbukti)

| Item | Nilai persis | Sumber |
|---|---|---|
| Proyek Firebase | `growmon-app` (`projects.default`) | [Sumber: .firebaserc — baris 3] |
| Layanan | Firebase Hosting (static), Cloud Firestore, Firebase Auth, Cloud Messaging, Remote Config | [Sumber: firebase.json — baris 2-8; pubspec.yaml — baris 36-41] |
| Direktori publik hosting | `hosting/public` | [Sumber: firebase.json — baris 7] |
| Domain aplikasi web | `https://growmon-app.web.app` (dipakai sebagai default Remote Config `app_update_url` dan di tautan email) | [Sumber: lib/core/remote_config/remote_config_service.dart — baris 23-35; lib/features/auth/data/auth_repository_impl.dart — baris 122-129; email-templates/reset-password.html — baris 20] |
| Aturan rewrite hosting | 5 aturan: `/__/auth/action`→`/auth-action.html`, `/auth-action`→`/auth-action.html`, `/reset-password/confirm` & `/reset-password/confirm/*`→`/index.html`, `**`→`/index.html` (SPA) | [Sumber: firebase.json — baris 11-34] |
| `appAssociation` | `AUTO` (Android App Links) | [Sumber: firebase.json — baris 35] |
| Artefak build web yang di-commit | 159 file di `hosting/public` termasuk `main.dart.js`, `flutter_service_worker.js`, `canvaskit/`, `version.json`, `.last_build_id` | [Sumber: hasil `ls hosting/public`; `git ls-files hosting/public \| wc -l` = 159] |
| Storage/CDN khusus, VPS, dedicated domain, App Hosting | **TIDAK DITEMUKAN DI PROYEK** | — |
| Rilis Play Store | **TIDAK DITEMUKAN DI PROYEK** (hanya ada aspirasi di README profil pribadi, bukan dokumen proyek — lihat B.3) | [Sumber: PROFILE-README.md — baris 49] |

#### C.8 Konfigurasi build Android (fakta angka)

| Parameter | Nilai | Sumber |
|---|---|---|
| `namespace` / `applicationId` | `com.growmon.app` | [Sumber: android/app/build.gradle.kts — baris 16, 35] |
| `minSdk` | 24 | [Sumber: android/app/build.gradle.kts — baris 36] |
| `targetSdk` / `compileSdk` / `ndkVersion` | mengikuti `flutter.targetSdkVersion` / `flutter.compileSdkVersion` / `flutter.ndkVersion` | [Sumber: android/app/build.gradle.kts — baris 17, 18, 37] |
| `minifyEnabled` / `shrinkResources` | `false` / `false` → ProGuard efektif **tidak berjalan** meski `proguardFiles(...)` dideklarasikan dan `android/app/proguard-rules.pro` ada & di-commit | [Sumber: android/app/build.gradle.kts — baris 61-66] |
| Signing | membaca `android/key.properties`; nama properti yang dirujuk: `keyAlias`, `keyPassword`, `storeFile`, `storePassword` (**nilai tidak ditampilkan**); bila file tidak ada → fallback `signingConfigs.getByName("debug")` | [Sumber: android/app/build.gradle.kts — baris 48-60] |
| Keystore | `android/app/upload-keystore.jks` ada di disk (2.744 B) tetapi **UNTRACKED** dan tercakup `.gitignore` (`*.jks`, `*.keystore`, `**/key.properties`, `android/key.properties`, `android/app/upload-keystore.jks`) | [Sumber: hasil `ls -la`; `git ls-files --error-unmatch`; .gitignore] |
| `abiFilters` / split APK per ABI | **TIDAK DITEMUKAN** (`grep abiFilters android/**/*.kts` kosong) | [Sumber: hasil grep] |
| `android/gradle.properties` — nama properti | `org.gradle.jvmargs`, `android.useAndroidX`, `org.gradle.daemon`, `org.gradle.parallel`, `org.gradle.workers.max`, `flutter.versionName`, `kotlin.incremental`, `kotlin.incremental.java`, `kotlin.incremental.js`, `android.enableJetifier`, `android.suppressUnsupportedCompileSdk` | [Sumber: android/gradle.properties] |
| `android/local.properties` (untracked) — nama | `sdk.dir`, `flutter.sdk`, `flutter.buildMode`, `flutter.versionName`, `flutter.versionCode` | [Sumber: android/local.properties] |

---

### D. PERANCANGAN SISTEM

#### D.1 Basis data

**A. Cloud Firestore — 5 koleksi** [Sumber: lib/core/firebase/firestore_schema.dart — baris 5-9; lib/core/constants/app_constants.dart — baris 8-12]

Struktur hierarki (terbukti dari `firestore.rules` baris 24-53 dan dari path di kode):
```
users/{uid}
  └── children/{childId}
        ├── growth_records/{recordId}
        └── kpsp_results/{resultId}
app_config/{key}
```
Koleksi `children`, `growth_records`, `kpsp_results` **adalah subcollection** dari dokumen user (bukan koleksi root) — sumber: [firestore.rules — baris 40, 45, 50] dan [lib/features/growth/data/growth_repository_impl.dart — `_growthCol` baris 33-41]. Dashboard admin membacanya sebagai `collectionGroup` (query lintas semua user) — [lib/features/admin/data/admin_repository_impl.dart — baris 79-81].

**(1) `users/{uid}`** — profil orang tua / admin. Field persis [Sumber: lib/core/firebase/firestore_schema.dart — baris 11-26; lib/shared/models/parent_model.dart — `toMap` baris 107-125]:

| Field | Tipe Dart di model | Sumber/notes |
|---|---|---|
| `uid` | `String` (required) — PK logis = document id | firestore_schema.dart:11; parent_model.dart:107-125 |
| `full_name` | `String` (required, di-`StringUtils.toTitleCase` di konstruktor) | firestore_schema.dart:12; parent_model.dart:35 |
| `phone` | `String` (required) | firestore_schema.dart:13 |
| `age` | `int?` | firestore_schema.dart:14 |
| `ethnicity` | `String?` | firestore_schema.dart:15 |
| `education` | `String?` (opsi `SD, SMP, SMA/SMK, D3, S1, S2, S3`) | firestore_schema.dart:16; app_constants.dart:82-90 |
| `occupation` | `String?` | firestore_schema.dart:17 |
| `income_range` | `String?` (5 opsi `< Rp 1.000.000` … `> Rp 10.000.000`) | firestore_schema.dart:18; app_constants.dart:92-98 |
| `address` | `String?` | firestore_schema.dart:19 |
| `city` | `String?` | firestore_schema.dart:20 |
| `province` | `String?` | firestore_schema.dart:21 |
| `district`, `village` | `String?` (ada di model, **tidak ada konstantanya di FirestoreSchema**) | parent_model.dart (field `district`,`village`) |
| `role` | `String` default `'parent'`; nilai `parent`\|`admin`; **PK/FK: tidak ada** | firestore_schema.dart:22; parent_model.dart:29, 130 |
| `fcm_token` | `String?` | firestore_schema.dart:23 |
| `auth_provider` | `String?` — nilai terbukti `'google'` | firestore_schema.dart:24; auth_repository_impl.dart:337 |
| `created_at`, `updated_at` | `DateTime?` di model; ditulis sebagai `FieldValue.serverTimestamp()` **hanya saat register** (`toMap` model tidak menulis keduanya) | firestore_schema.dart:25-26; auth_repository_impl.dart:62-68; parent_model.dart:107-125 |
| `email` | `String` — **ditulis sebagai string literal, tidak punya konstanta di schema** | auth_repository_impl.dart:65 |
| `email_verified` | `bool` — ditulis `false` saat register jalur email; **tidak pernah ditulis saat jalur Google** | auth_repository_impl.dart:65, 306-360 |
| `onboarding_step`, `onboarding_complete` | `int`, `bool` (`step >= 3`) — literal, tanpa konstanta | onboarding_repository_impl.dart:46-49 |
| `fcmToken`, `fcmTokenUpdatedAt` | **nama field kedua untuk token** (camelCase) yang ditulis NotificationService, berbeda dari `fcm_token` di skema | lib/core/notifications/notification_service.dart:266-271 vs app_constants.dart:28 |
| `kecamatan`, `kelurahan`, `birth_place` | field legacy yang **dihapus eksplisit** saat update (`FieldValue.delete()`) | onboarding_repository_impl.dart:46-47, 198-200 |
| `deleted` | dibaca & difilter, **tidak pernah ditulis di mana pun** | auth_provider.dart:52; onboarding_repository_impl.dart:398-407 |

**(2) `users/{uid}/children/{childId}`** — anak [Sumber: lib/core/firebase/firestore_schema.dart — baris 28-43; lib/shared/models/child_model.dart — `toMap` baris 87-101]:

| Field | Tipe | Ket |
|---|---|---|
| `id` (konstanta `FirestoreSchema.fChildId = 'id'`) | `String` — PK logis, diisi dengan document id hasil `collection(...).doc().id` | firestore_schema.dart:28; onboarding_repository_impl.dart:151-155 |
| `parent_uid` | `String` — **FK** implisit ke `users/{uid}` (Firestore tidak punya FK enforcement) | firestore_schema.dart:29 |
| `name` | `String` (toTitleCase) | firestore_schema.dart:30 |
| `birth_date` | `DateTime` (default `DateTime.now()` saat parse) | firestore_schema.dart:31; child_model.dart:68 |
| `gender` | `String` — nilai `L`\|`P`, default `'L'` saat parse | firestore_schema.dart:32; app_constants.dart:63-64; child_model.dart:69 |
| `delivery_type` | `String` — `normal`\|`caesar`\|`other`, default `'normal'` | firestore_schema.dart:33; app_constants.dart:66-68; child_model.dart:26 |
| `delivery_type_other` | `String?` | firestore_schema.dart:34 |
| `immunizations` | `List` (default `const []`) | firestore_schema.dart:35; child_model.dart:28 |
| `photo_url` | `String?` — **tidak pernah diisi untuk anak** (lihat B.3) | firestore_schema.dart:36 |
| `birth_province`, `birth_city`, `birth_district`, `birth_village` | `String?` | firestore_schema.dart:40-43 |
| `district`, `village` | konstanta juga tersedia (`fDistrict`,`fVillage`) untuk bentuk non-`birth_*` | firestore_schema.dart:37-38 |
| `created_at` | hanya ditulis pada jalur cache (`toCacheMap`), **tidak pada `toMap`** | child_model.dart:87-120 |

**(3) `.../growth_records/{recordId}`** — riwayat antropometri [Sumber: lib/core/firebase/firestore_schema.dart — baris 45-54; lib/shared/models/growth_data_model.dart — `toMap` baris 60-72]:

| Field | Tipe | Ket |
|---|---|---|
| `id` | `String` — key childId ditulis sebagai `'id'` (`FirestoreSchema.fChildId`), bukan `child_id` | growth_data_model.dart:61 |
| `measured_at` | `Timestamp` | firestore_schema.dart:45 |
| `age_months` | `int` (default 0 saat parse) | firestore_schema.dart:46 |
| `weight_kg` | `double` (default 0.0) | firestore_schema.dart:47 |
| `height_cm` | `double` (default 0.0) | firestore_schema.dart:48 |
| `head_circumference_cm` | `double?` — **TIDAK PERNAH DITULIS/DIBACA** | firestore_schema.dart:49 |
| `zscore_wfa` | `double?` (BB/U) | firestore_schema.dart:50 |
| `zscore_lhfa` | `double?` (PB/U-TB/U) | firestore_schema.dart:51 |
| `zscore_wfl` | `double?` (BB/PB-BB/TB) | firestore_schema.dart:52 |
| `zscore_hcfa` | `double?` — **TIDAK PERNAH DITULIS/DIBACA** | firestore_schema.dart:53 |
| `nutritional_status` | `String` — nilai terbukti `good`,`under`,`severe`,`risk`,`over`,`obese`,`tall` | firestore_schema.dart:54; growth_repository_impl.dart:592-607 |
| `created_at` | `FieldValue.serverTimestamp()` (selalu) | growth_data_model.dart:71 |
| `updated_at` | konstanta tersedia | firestore_schema.dart (bagian field umum) |

**(4) `.../kpsp_results/{resultId}`** [Sumber: lib/core/firebase/firestore_schema.dart — baris 56-60; lib/shared/models/kpsp_result_model.dart — `toMap` baris 119-126]:

| Field | Tipe | Nilai persis |
|---|---|---|
| `id` | `String` | doc id |
| `evaluated_at` | `Timestamp` | `DateTime.now()` saat `fromScore` |
| `age_group` | `int` | 6/9/12/15/18/21/24; **default 6 saat parse gagal** |
| `answers` | `Map<String,bool>` | key terbukti `'q1'`,`'q2'`,… |
| `score` | `int` | jumlah `true`, 0–10 |
| `interpretation` | `String` | `appropriate` \| `doubtful` \| `deviation` (enum `KpspInterpretation`, `code` baris 31-40); **default `'deviation'`** |

**(5) `app_config/{key}`** — key terbukti: `min_version_android`, `latest_version`, `force_update` [Sumber: lib/core/firebase/firestore_schema.dart — baris 62-64; lib/core/constants/app_constants.dart — baris 109-111]. **Isi koleksi ini TIDAK DITEMUKAN DI PROYEK** (tidak ada seed/export data Firestore di repo).

**Relasi antar tabel (TURUNAN DARI KODE — tidak ada constraint FK di Firestore):**
- `users` 1 → N `children` lewat `children.parent_uid = users.uid` [Sumber: firestore_schema.dart:29; path di growth_repository_impl.dart:33-41]
- `children` 1 → N `growth_records` lewat subcollection path + field `id`(childId) [Sumber: growth_data_model.dart:61]
- `children` 1 → N `kpsp_results` lewat subcollection path + field child id [Sumber: kpsp_repository_impl.dart:28-36]
- Diagram ERD **sudah ada** di proyek: blok mermaid `erDiagram` dengan 4 entitas (USERS, CHILDREN, GROWTH_RECORDS, KPSP_RESULTS) [Sumber: DESAIN.md — baris 62-118]. **Catatan:** ERD tersebut memakai field `list immunizations` dan tidak memuat `email`/`email_verified`/`onboarding_*` yang benar-benar ditulis kode → tidak 100% sinkron dengan kode.

**B. Hive — 9 box** [Sumber: lib/core/cache/cache_keys.dart — baris 5-40]

| Box | Key | TTL | Isi (terbukti dari pemakaian) |
|---|---|---|---|
| `who_data` | `who_reference_data` | `ttlOneHour` | cache tabel referensi WHO dari `assets/data.json` [Sumber: lib/core/utils/zscore_calculator.dart — `initialize` baris 144-169] |
| `kpsp_data` | `kpsp_questions`; juga `kpsp_result_{childId}`, `kpsp_result_{childId}_history` | `ttlOneHour` | daftar soal+intervensi KPSP, dan cache hasil KPSP [Sumber: lib/core/utils/kpsp_engine.dart — baris 65-92; lib/features/kpsp/data/kpsp_repository_impl.dart — baris 112-133, 161-166] |
| `children_cache` | `children_{parentUid}` | `ttlOneHour` | daftar anak milik user [Sumber: cache_keys.dart:20; onboarding_repository_impl.dart:77-121] |
| `growth_cache` | `latest_growth_{childId}`, `growth_history_{childId}`, `dashboard_{childId}`, `recommendation_{childId}_{status}_{kpsp}_{ageMonths}`, `range_{ageMonths}_{gender}` | `ttlOneHour` | cache riwayat pertumbuhan + rekomendasi [Sumber: lib/features/growth/data/growth_repository_impl.dart — baris 360-372, 417-422; lib/features/recommendation/data/recommendation_repository_impl.dart — baris 24-48] |
| `sync_queue` | id operasi | permanen | antrean operasi offline (JSON) [Sumber: lib/core/sync/sync_queue.dart — baris 94-104] |
| `user_profile` | `profile_{uid}` | `ttlOneHour` | cache profil orang tua [Sumber: cache_keys.dart:29; onboarding_repository_impl.dart:77-121] |
| `admin_dashboard` | `admin_entries_v2`, `admin_last_offset_v2`, `dashboard_{childId}` | `ttlAdminDashboard` = 30 menit | cache daftar anak & entri admin [Sumber: cache_keys.dart:33-40; lib/features/admin/presentation/providers/admin_provider.dart — baris 196-217] |
| `location_cache` | `api_provinces`, `api_regencies_{id}`, `api_districts_{id}`, `districts_{city}`, `villages_{districtId}` | `ttlThirtyDays` = 30 hari | cache wilayah dari API eksternal [Sumber: lib/core/location/location_service.dart — baris 110-115, 226-231, 256, 284, 312] |
| `notifications` | `notif_list_v2_{uid}`, `notifications_list` | permanen | inbox riwayat notifikasi [Sumber: cache_keys.dart:15; lib/core/notifications/notification_service.dart — baris 563-566; lib/features/dashboard/presentation/screens/notification_screen.dart — baris 52-72] |

Mekanisme TTL: setiap key disimpan sebagai pasangan `{key}_data` (jsonEncode) dan `{key}_expiry` (ms epoch); `get()` membuang entri kedaluwarsa; key tanpa expiry tidak pernah kedaluwarsa; eviction hanya on-read + `clearBox`, tidak ada eviction berbasis ukuran [Sumber: lib/core/cache/hive_cache_service.dart — baris 15-16, 37-45, 54-86, 97-100].
Saat logout, 7 box dibersihkan [Sumber: lib/features/auth/data/auth_repository_impl.dart — baris 174-180].

**C. Data referensi statis dalam `assets/` (6 file JSON)** — ukuran & struktur hasil pembacaan langsung + `python` `len()`:

| File | Ukuran | Baris | Top-level keys | Konten terhitung |
|---|---|---|---|---|
| `assets/data.json` | 34.008 B | 324 | `metadata`, `kategori_status_gizi`, `standar_antropometri`, `intervensi_kpsp`, `kpsp` | Antropometri: 2 gender × 2 indikator (`BB_per_U`, `PB_per_U`) × **25 baris** (`umur_bulan` 0–24, min 0 / max 24). Kolom SD: `minus3SD, minus2SD, minus1SD, median, plus1SD, plus2SD, plus3SD`. KPSP: **7 kelompok usia** × **10 pertanyaan** = **70 soal** (field `no`, `pemeriksaan`, `domain`). `intervensi_kpsp.penilaian` = 3 level (`9-10`→SESUAI, `7-8`→MERAGUKAN, `<6`→PENYIMPANGAN) + `tindakan` 3 kunci |
| `assets/growmondata.json` | 21.221 B | 489 | `metadata`, `rekomendasi_gizi`, `rekomendasi_stimulasi`, `interpretasi_kpsp`, `rekomendasi_gizi_berdasar_status`, `panduan_pemberian_asi` | `rekomendasi_gizi` 4 kelompok usia; `rekomendasi_stimulasi` 7 kelompok; `interpretasi_kpsp` 3 kunci; `rekomendasi_gizi_berdasar_status` 4 kunci (`gizi_baik`,`gizi_kurang`,`gizi_buruk`,`risiko_gizi_lebih`). `metadata.sumber` = ["Buku KIA 2024", "Pedoman SDIDTK Revisi 2022"], `sasaran_usia` "6–24 bulan", `versi` "1.0", `tanggal_dibuat` "2026-05-02" |
| `assets/bb_per_pb_laki_laki.json` | 20.582 B | 152 | `metadata`, `keterangan_kolom`, `data` | **131 record** `panjang_badan_cm` 45.0–110.0 + 7 kolom SD; tanpa field umur |
| `assets/bb_per_pb_perempuan.json` | 20.563 B | 152 | sama | **131 record**, rentang sama |
| `assets/mpasi_gizi_kia2024.json` | 22.992 B | 594 | `metadata`, `panduan_mpasi`, `gizi_seimbang_ibu_menyusui`, `ringkasan_panduan_mpasi` | `panduan_mpasi` **4 kelompok usia** (field `id, kelompok_usia, usia_bulan_min/max, label, sumber, ringkasan, asi, posisi_dan_pelekatan_menyusui, penyimpanan_asi_perah[6], mpasi, makanan_dihindari`; kelompok ke-4 menambah `suplemen_wajib[2]`). ISBN metadata 978-623-301-149-5, terbit 2024 |
| `assets/resep_mpasi.json` | 75.889 B | 1.464 | `metadata`, `persiapan_menyiapkan_makanan`, `prinsip_pemberian_mpasi`, `tabel_pemberian_makan`, `panduan_gizi_per_kelompok_usia`, `resep`, `keterangan_satuan` | **24 resep** total: `mpasi_6_8_bulan`=5, `mpasi_9_11_bulan`=5, `mpasi_12_23_bulan`=5, `usia_2_5_tahun`=4, `ibu_hamil`=5. `panduan_gizi_per_kelompok_usia`=5 item. ISBN 978-623-301-396-3, terbit 2023 |

**Aset gambar/font:** `assets/images/` 5 file (`baby.png`, `icon.png`, `icon_google.png`, `logokemkes.png`, `polkes.png`) + 3 subfolder; `assets/images/avatar/` 7 file (pola `{0-6,6-9,9-12,12-15,15-18,18-21}.png` + `mom.png`); `assets/images/kpsp/` **70 file PNG** pola `kpsp_{usia}_{nomor}.png` (7 usia × 10 nomor, terverifikasi 10 per usia); `assets/images/mpasi/` 3 subfolder (`6-8`, `9-11`, `12-23`) masing-masing **5 gambar** (`.jpeg` untuk 6-8 & 9-11, `.jpg` untuk 12-23); `assets/icons/` 1 file (`youtube.png`); **`assets/illustrations/` KOSONG (0 file)**; `assets/fonts/` 14 TTF Plus Jakarta Sans. [Sumber: hasil `ls` per folder; deklarasi aset di pubspec.yaml baris 95-110]

Jumlah tabel/entitas: **5 koleksi Firestore + 9 box Hive = 14 struktur penyimpanan**; **6 file data referensi JSON**.

#### D.2 Rute halaman dan endpoint API

**Semua rute dideklarasikan di `lib/core/router/app_router.dart` (GoRouter, `initialLocation: Routes.splash`, baris 59).** Konstanta path di `lib/core/constants/route_names.dart` baris 4-35.

| # | Metode (aksi navigasi) | Path/Rute | Fungsi / Handler (Widget atau fungsi) | Peran yang boleh mengakses (terbukti) | Sumber |
|---|---|---|---|---|---|
| 1 | GET/rute | `/splash` | `SplashScreen` — inisialisasi + routing role | semua (publik) | app_router.dart:97-101; route_names.dart:4 |
| 2 | GET/rute | `/` (welcome) | `WelcomeScreen` | semua (publik) | app_router.dart:102-106; route_names.dart:5 |
| 3 | GET/rute | `/login` | `LoginScreen` | semua (publik) | app_router.dart:107-111 |
| 4 | GET/rute | `/register` | `RegisterScreen` | semua (publik) | app_router.dart:112-116 |
| 5 | GET/rute | `/reset-password` | `ResetPasswordScreen` | semua (publik) | app_router.dart:117-121 |
| 6 | GET/deep-link | `/__/auth/action` | pageBuilder membaca query `mode` → `VerifyEmailChangeScreen` / `VerifyPendingEmailScreen` / `RevertEmailChangeScreen` / `ResetPasswordConfirmScreen`; default `SplashScreen` | semua (publik) | app_router.dart:122-152 |
| 7 | GET/deep-link | `/auth-action` | sama seperti #6 | semua (publik) | app_router.dart:153-184 |
| 8 | GET/rute | `/reset-password/confirm` | `ResetPasswordConfirmScreen(oobCode)` | semua (publik) | app_router.dart:185-194 |
| 9 | GET/rute | `/verify-email` | `EmailVerificationScreen(oobCode)` | semua (publik) | app_router.dart:195-204 |
| 10 | GET/rute | `/verify-pending-email` | `VerifyPendingEmailScreen(oobCode)` | semua (publik) | app_router.dart:205-214 |
| 11 | GET/rute | `/revert-email-change` | `RevertEmailChangeScreen(oobCode)` | semua (publik) | app_router.dart:215-224 |
| 12 | GET/rute | `/child-form` | `ChildFormScreen` | login + email terverifikasi | app_router.dart:226-230 |
| 13 | GET/rute | `/dashboard` | `DashboardScreen` | login terverifikasi (parent) | app_router.dart:231-235 |
| 14 | GET/rute (nested) | `/dashboard/child/:childId` | `ChildDashboardScreen(childId)` | parent pemilik anak | app_router.dart:236-242 |
| 15 | GET/rute | `/growth-input` | `GrowthInputScreen(recordId, existingData)` via `state.extra` | parent | app_router.dart:245-256 |
| 16 | GET/rute | `/growth-chart` | `GrowthChartScreen` | parent | app_router.dart:257-261 |
| 17 | GET/rute | `/kpsp` | `KpspScreen` | parent | app_router.dart:262-265 |
| 18 | GET/rute | `/kpsp-result` | `KpspResultScreen(childId, result)` via `extra` | parent | app_router.dart:266-277 |
| 19 | GET/rute | `/result` | `ResultScreen` | parent | app_router.dart:278-282 |
| 20 | GET/rute | `/admin` | `AdminDashboardScreen` | **seharusnya `admin`, tetapi TIDAK di-guard router** (lihat catatan) | app_router.dart:283-287 |
| 21 | GET/rute | `/admin/child/:childId?parentUid=` | `AdminChildDetailScreen(childId, parentUid)` | seharusnya `admin`, tidak di-guard router | app_router.dart:288-295 |
| 22 | GET/rute | `/profile` | `ProfileScreen` | login | app_router.dart:296-300 |
| 23 | GET/rute | `/about-app` | `AboutAppScreen` | login | app_router.dart:301-305 |
| 24 | GET/rute | `/edit-profile` | `EditProfileScreen` | login | app_router.dart:307-311 |
| 25 | GET/rute | `/change-password` | `ChangePasswordScreen` | login | app_router.dart:312-316 |
| 26 | GET/rute | `/change-email` | `ChangeEmailScreen` | login | app_router.dart:317-321 |
| 27 | GET/rute | `/complete-profile` | `CompleteProfileScreen` | login | app_router.dart:322-326 |
| 28 | GET/rute | `/edit-child/:childId` | `EditChildScreen(childId)` | parent | app_router.dart:327-333 |
| 29 | GET/rute | `/nutrition-menu` | `BalancedNutritionMenuScreen` | login | app_router.dart:334-337 |
| 30 | GET/rute | `/age-specific-nutrition` | `AgeSpecificNutritionScreen(ageMonths, birthDate)`; **guard: `ageMonths >= 24` → `_FeatureUnavailableScreen`** | login (anak <24 bln) | app_router.dart:338-363 |
| 31 | GET/rute | `/mpasi-guide` | `MpasiGuideScreen` | login | app_router.dart:364-367 |
| 32 | GET/rute | `/age-specific-mpasi` | `AgeSpecificMpasiScreen(ageMonths, birthDate)`; **guard `ageMonths >= 24` → `_FeatureUnavailableScreen`** | login (anak <24 bln) | app_router.dart:368-393 |
| 33 | GET/rute | `/nearby-faskes` | `NearbyFaskesScreen(child)` dari `state.extra as ChildModel` | login | app_router.dart:394-400 |
| 34 | GET/rute | `/growth-history/:childId` | `GrowthHistoryScreen(childId)` | parent | app_router.dart:401-407 |
| 35 | GET/rute | `/notifications` | `NotificationScreen` | login | app_router.dart:408-412 |

**Total rute: 35 objek `GoRoute`** — dihitung dengan `grep -c "GoRoute(" lib/core/router/app_router.dart` = 35 (34 rute top-level + 1 nested `child/:childId`). Konstanta `Routes` berjumlah **32 `static const`** + **4 builder dinamis** (`editChildWithId`, `childDashboard`, `growthHistoryWithId`, `kpspResultWithId`) [Sumber: route_names.dart — baris 4-40].

**Temuan pada rute (fakta):**
- `Routes.verifyEmailChange = '/verify-email-change'` didaftarkan sebagai **public route** (app_router.dart:51) dan dijadikan **target redirect** (app_router.dart:70), tetapi **tidak ada `GoRoute` dengan path tersebut** → **TURUNAN DARI KODE:** mode deep-link `mode=verifyEmail` diarahkan ke path yang tidak memiliki route.
- `Routes.kpspResultWithId(childId)` (`/kpsp-result/{id}`) terdefinisi tetapi **tidak pernah dipakai**; navigasi nyata memakai `Routes.kpspResult` + `extra` [Sumber: route_names.dart:40; lib/features/kpsp/presentation/screens/kpsp_screen.dart:117].
- **Tidak ada guard role di router.** Fungsi `redirect` hanya memeriksa `loggedIn` (baris 62), `isVerified` (baris 63), dan deep-link (baris 66-78); **tidak ada `refreshListenable`** → **TURUNAN DARI KODE:** rute `/admin` dapat dimasuki user `parent`; satu-satunya penolakan ada di dalam layar (`admin_dashboard_screen.dart:_checkUserData` baris 28-50) yang berjalan pada `Future.microtask` **setelah** tab dibangun, sehingga data admin sempat ter-fetch/ter-render sebelum user diarahkan ke dashboard parent.
- Rute publik lengkap (12 entri) di `app_router.dart` baris 43-56.

**Endpoint HTTP eksternal yang dipanggil aplikasi (bukan API milik proyek):**

| Metode | URL | Fungsi | Kunci/API key | Sumber |
|---|---|---|---|---|
| GET | `https://www.emsifa.com/api-wilayah-indonesia/api/provinces.json` | daftar provinsi untuk dropdown wilayah lahir/domisili | tanpa kunci | [Sumber: lib/core/location/location_service.dart — `_baseUrl` baris 48, endpoint baris 98] |
| GET | `.../regencies/{provinceId}.json` | kabupaten/kota | tanpa kunci | [Sumber: location_service.dart — baris 166, 188] |
| GET | `.../districts/{regencyId}.json` | kecamatan | tanpa kunci | [Sumber: location_service.dart — baris 210, 252] |
| GET | `.../villages/{districtId}.json` | desa/kelurahan | tanpa kunci | [Sumber: location_service.dart — baris 280, 308] |
| GET | `https://clients3.google.com/generate_204` + DNS lookup `google.com` | uji koneksi internet sebenarnya (timeout 2 s / 3 s) | — | [Sumber: lib/core/network/connectivity_service.dart — baris 104-118] |

**Backend API milik sendiri (Cloud Function / REST / GraphQL / server custom): TIDAK DITEMUKAN DI PROYEK.** Seluruh operasi data dilakukan client langsung ke Firestore (lihat `firebase.json` yang tidak punya blok `functions`, dan hasil grep `httpsCallable`/`FirebaseFunctions` = 0).

**Google Maps / Places API: TIDAK DITEMUKAN DI PROYEK.** Tidak ada `geolocator`, `geocoding`, `google_maps_flutter`, maupun Places NearbySearch. Data faskes berupa **5 entri statis hardcoded** dengan tautan Maps pendek (`https://maps.app.goo.gl/...`) di `nearby_faskes_screen.dart` baris 14-70, plus 5 entri statis lain (`puskesmasList` 2 item + `posyanduList` 3 item dengan jarak string hardcode `'0.8 km'`, `'0.3 km'`, dst.) di `lib/core/constants/location_constants.dart` baris 8-52 yang **tidak dipakai layar mana pun** (widget orphan, lihat B.3).

**Perhitungan jarak / sorting by distance: TIDAK DITEMUKAN DI PROYEK.** Tidak ada fungsi hitung jarak; yang ada hanya pencocokan kecamatan (lihat D.3 alur 8).

**Firestore index ter-deploy (5):** [Sumber: firestore.indexes.json]
1. `growth_records` (COLLECTION): `child_id` ASC + `measured_at` DESC
2. `kpsp_results` (COLLECTION): `child_id` ASC + `evaluated_at` DESC
3. `children` (COLLECTION_GROUP): `parent_uid` ASC + `name` ASC
4. `children` (COLLECTION_GROUP): `nutritional_status` ASC + `name` ASC
5. `children` (COLLECTION_GROUP): `parent_uid` ASC + `created_at` DESC
`fieldOverrides: []`. **Catatan faktual:** query nyata `getChildrenPage` memakai `collectionGroup('children')` tanpa `orderBy` [admin_repository_impl.dart:79-81], sedangkan filter `nutritional_status` dilakukan in-memory [baris 150-154] → **TURUNAN DARI KODE:** indeks #3 dan #4 tidak terbukti dipakai query di kode yang diperiksa.

#### D.3 Alur utama (flow) — langkah persis mengikuti kode

**Alur 1 — Buka aplikasi / splash (role-based routing)** [Sumber: lib/features/splash/presentation/screens/splash_screen.dart]
1. `main()` → `WidgetsFlutterBinding.ensureInitialized()`; `configureUrl()` (path strategy di web, no-op di non-web) — main.dart:19-21.
2. `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` — main.dart:23-25.
3. `FirebaseAuth.instance.setLanguageCode('id')` — main.dart:26.
4. `Hive.initFlutter()` + `HiveCacheService.initBoxes()` (9 box) — main.dart:28-29.
5. `tz_data.initializeTimeZones()` — main.dart:32.
6. Pasang `NotificationService.onNotificationTapped` (badan handler kosong, komentar "Navigation akan ditangani oleh app router") — main.dart:35-38.
7. `runApp(ProviderScope(child: GrowmonApp()))`; `GrowmonApp.build` me-`watch(syncOnConnectProvider)` — main.dart:40, 68.
8. Bila salah satu langkah 1-7 melempar → `catch (e, stackTrace)` menampilkan `MaterialApp` darurat berisi teks `'Terjadi Kesalahan saat inisialisasi:\n$e\n\n$stackTrace'` (stack trace ditampilkan ke layar user) — main.dart:41-59.
9. SplashScreen `_initializeApp`: `_initEngines()` (baris 61) → `AppVersionService.instance.checkVersion()` (baris 64) → bila `VersionStatus.updateRequired`: set state & **`return` (navigasi diblokir total)** (baris 65-75) → seluruh blok dibungkus `try { … } catch (_) {}` (baris 77) → tunggu minimum 3 detik (baris 79-87) → `_navigateByRole`.
10. `_initEngines`: `Future.wait` [RemoteConfig, ZScoreCalculator, GrowmonDataEngine, MpasiDataEngine, KpspEngine, NotificationService, `initializeDateFormatting('id_ID')`] lalu `tz.initializeTimeZones()`; **seluruh isi dalam `catch (_) {}`** (baris 146-159).
11. `_navigateByRole` berurutan: (a) bila path router ≠ `/splash` → return (baris 95-98); (b) `getCurrentUserId() == null` → `Routes.welcome` (105-109); (c) `!isEmailVerified()` → `Routes.login` (111-113); (d) jeda `Future.delayed(500ms)` (116); (e) `getCurrentUserRole().timeout(15s, onTimeout: () => null)` (118-121); (f) role `null` → `repo.logout()` lalu `Routes.welcome` (125-129); (g) role `admin` → `Routes.adminDashboard`, selainnya `Routes.dashboard` (132-136); (h) `catch` terluar → **`Routes.dashboard`** (137-141) → **TURUNAN DARI KODE:** kegagalan infrastruktur apa pun diperlakukan sebagai "user adalah parent".
12. Guard GoRouter `redirect` berlaku di atas semua itu: belum login & bukan rute publik → `/login`; login tapi email belum verifikasi & bukan rute publik → `/verify-email`; login di `/` → `/splash` — app_router.dart:60-95.

**Alur 2 — Login** [Sumber: lib/features/auth/**]
1. User mengetik email/password pada `LoginScreen`; submit → `_submit` (baris 202-245); validasi hanya "keduanya harus diisi" (`'Email dan password harus diisi'`, baris 204).
2. `AuthNotifier.login` (auth_provider.dart:100) → `AuthRepositoryImpl.login` (auth_repository_impl.dart:81-117).
3. Bila input terdeteksi nomor HP (`startsWith('0') || startsWith('+62')`, baris 289-290) → query `users` `where('phone', isEqualTo: phone).limit(1)` (baris 90-95); tidak ditemukan → `AuthException.phoneNotFound()` (baris 98); ditemukan → pakai `docData['email']` (baris 101).
4. `signInWithEmailAndPassword` Firebase Auth; galat Firebase dipetakan `AuthException.fromFirebaseCode` (app_exception.dart:63-76).
5. `AuthNotifier._navigateByRole` (login_screen.dart:79-114): (1) `if (!repo.isEmailVerified())` → dialog "Email Belum Diverifikasi" dengan tombol 'Batal'(logout)/'Kirim Ulang' → `return` (baris 82-88, 117-180); (2) `getCurrentUserRole()` dengan `.timeout(8s, onTimeout: () => 'parent')` (baris 91-94); (3) `role == 'admin'` → `context.go(Routes.adminDashboard)` else `Routes.dashboard` (baris 98-101); (4) **`catch (_) { context.go(Routes.dashboard); }`** (baris 112).
6. Jalur Google: tombol (login_screen.dart:672-705) → `signInWithGoogle`; **`SocialAuthServiceImpl` memanggil `_googleSignIn.signOut()` sebelum SETIAP sign-in** (social_auth_service.dart:17).

**Alur 3 — Registrasi → verifikasi → profil anak** [Sumber: lib/features/auth/**, lib/features/onboarding/**]
1. `RegisterScreen._register` (register_screen.dart:91-167) validasi berurutan: nama kosong → `'Nama lengkap wajib diisi'`; email kosong → `'Email wajib diisi'`; `!email.contains('@') || !email.contains('.')` → `'Format email tidak valid'`; HP kosong → `'Nomor HP wajib diisi'`; `phone.length < 10` → `'Nomor HP terlalu pendek'`; `pass.length < 8` → `'Kata sandi minimal 8 karakter'`; `validatePasswordStrength(pass)`; `pass != repass` → `'Kata sandi tidak cocok'`.
2. `AuthRepositoryImpl.register` (baris 33-78): `createUserWithEmailAndPassword` → validasi telepon dengan **`RegExp(r'^08\d{8,12}$')`** (baris 294) → pesan `'Format nomor HP tidak valid. Gunakan format 08xxxxxxxxxx.'` (baris 44) → `sendEmailVerification()` (baris 53) → tulis dokumen `users/{uid}` = `{...profile.toMap(), 'email': email, 'email_verified': false, created_at: serverTimestamp, updated_at: serverTimestamp}` dengan `role: AppConstants.roleParent` (baris 59-68).
3. Sukses → `context.go(Routes.verifyEmail)` (register_screen.dart:151).
4. `EmailVerificationScreen` polling status tiap 3 detik (email_verification_screen.dart:76-87); `debugPrint` menampilkan nilai oobCode (baris 90-92); **tidak pernah navigasi ke dashboard setelah verifikasi sukses** (baris 209-217 hanya `_goToLogin`).
5. **Cabang berbeda:** registrasi Google `_registerWithGoogle` langsung `context.go(Routes.dashboard)` (register_screen.dart:183) → **melewati verifikasi email dan routing role**; akun Google dibuat dengan `phone: ''`, `photo_url`, `auth_provider: 'google'` dan **tanpa field `email_verified`** (auth_repository_impl.dart:321-348).
6. Dashboard guard memaksa lengkapi profil sebelum tambah anak (dashboard_screen.dart:326-333, 446-503) → `CompleteProfileScreen` (stepper) → `saveParentProfile` dengan `set(merge: true)` menulis `onboarding_step`/`onboarding_complete` dan menghapus `kecamatan`/`kelurahan` legacy (onboarding_repository_impl.dart:32-74).
7. `ChildFormScreen._save` (baris 190-251): validasi (lihat D.5/B.4) → bangun `ChildModel` → `ChildNotifier.addChild` → `addChild` (onboarding_repository_impl.dart:131-168) menulis `users/{uid}/children/{docId}` + field `id: docId`; bila offline → `_saveChildOffline` (baris 261); sukses → set `selectedChildProvider` + `context.go(Routes.dashboard, extra: {'addedChildName': …})` (baris 240-241).
   **Fakta penting:** objek `ChildModel` yang dibangun di baris 220-231 **tidak mengisikan `immunizations`, `deliveryType`, `deliveryTypeOther`, `photoUrl`**, padahal `_jenisPersalinan` ikut divalidasi (baris 203) dan `_imunisasi` dikumpulkan (baris 1277) → **TURUNAN DARI KODE:** data persalinan & imunisasi yang diinput pada form registrasi anak pertama tidak tersimpan; jalur `edit_child_screen.dart` (baris 341-343, 364-366) **melakukan** menyimpan keduanya.

**Alur 4 — Input pengukuran pertumbuhan (inti perhitungan Z-Score)** [Sumber: lib/features/growth/**]
1. `GrowthInputScreen` → user mengisi BB, PB/TB, dan tanggal ukur; input dibatasi `FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))` (baris 1435-1438); date picker `firstDate = now-365 hari`, `lastDate = now` (baris 659-660).
2. `_submit` (baris 120-190) validasi: tanggal masa depan → `'Tanggal tidak boleh di masa depan'`; kosong → `'Lengkapi data berat dan ${child.ageMonths<24?'panjang':'tinggi'} badan'`; non-numerik → `'Format angka tidak valid'`. **Tidak ada batas bawah/atas nilai** (lihat E.5).
3. `GrowthNotifier.saveRecord` (growth_provider.dart:67) ambil `prevRecord` → `GrowthRepositoryImpl.saveRecord` (growth_repository_impl.dart:78).
4. Repository: cek rate limit `RateLimiter.allow(RateLimitKeys.saveGrowthRecord)` → `NetworkException('Terlalu banyak permintaan. Tunggu sebentar.')`; cek `parentUid == null` → `NetworkException('Sesi tidak ditemukan. Silakan login ulang.')` (baris 46-55).
5. `_enrichWithZScore` (baris 557-590): `calculateZScore(indicator:'BB_per_U', gender, ageMonths, weightKg)`, `'PB_per_U'` untuk height, dan `calculateZScoreWeightForHeight(gender, weightKg, heightCm)`; `nutritional_status` disimpan **hanya** dari `interpretWeightForHeight(zWfl)` yang dipetakan `_mapStatusToString` (baris 592-607).
6. `ageMonths` dihitung `days / 30` (baris 195); `docId = millisecondsSinceEpoch` (baris 133).
7. Online: `doc(id).set({...toMap(), created_at: serverTimestamp()})` (baris 139-142). **Bila melempar: `catch (_) {}` menelan error lalu diam-diam jatuh ke `_saveOffline`** (baris 146-150).
8. Offline (`_saveOffline`, baris 310-381): tulis ke Hive box `growth_cache` key `latest_growth_{childId}` / `growth_history_{childId}` + `SyncQueue.enqueue(SyncOperation(type: createGrowthRecord, path: 'users/{uid}/children/{cid}/growth_records/{id}'))`; kegagalan enqueue hanya `debugPrint` (baris 346, 373-381).
9. Notifier meng-invalidate `growthHistoryProvider`, `latestGrowthProvider`, `dashboardSummaryProvider` (baris 98+), lalu `_triggerCelebratoryAndRecommendation` (baris 119-229) mengirim notifikasi lokal: id 9001 (perbaikan status, judul 'Luar Biasa, Ayah & Bunda! 🎉'), 9002 (BB kurang), 9003 (TB pendek), 9004 (ideal).
10. Sukses → `_showSuccessAnimation` → `context.go(Routes.childDashboard(childId))` (baris 1291).
11. Update (mode edit) memakai `updateRecord` (repository baris 155-252) — **metode ini selalu `return true` meskipun pengiriman online gagal** (baris 252).
12. Sync engine memproses saat online (Alur 7).

**Rumus Z-Score yang benar-benar dijalankan** [Sumber: lib/core/utils/zscore_calculator.dart — `calculateZScore` baris 237-303]:
1. Normalisasi gender: `startsWith('l')`/`'male'` → `L`; `startsWith('p')`/`'female'` → `P`; selain itu → `return null` (baris 246-252).
2. Ambil baris referensi untuk `umur_bulan` persis; bila tidak ada → **interpolasi linier** `t = (ageMonths - lower) / (upper - lower)`, diterapkan pada `median`, `minus1SD`, `plus1SD`: `a + t*(b-a)` (baris 271-278).
3. Penyebut **bukan SD populasi**, tetapi jarak 1SD asimetris: bila `value >= median` → `sd = plus1SD - median`; bila `<` → `sd = median - minus1SD` (baris 280-300).
4. `z = (value - median) / sd`; bila `sd <= 0` → `null`; bila `_initialized == false` → `null` (baris 243, 282-298).
5. BB/PB-BB/TB memakai sumbu `panjang_badan_cm` dan file `assets/bb_per_pb_*.json`; pada extrapolasi `lower == null` → pakai `upper`, `upper == null` → pakai `lower` (baris 305-337).
6. **Klasifikasi** (baris 368-463):
   - BB/U: `z < -3` "Berat Badan Sangat Kurang"; `-3 ≤ z < -2` "Berat Badan Kurang"; `-2 ≤ z ≤ 1` "Berat Badan Normal"; `z > 1` "Risiko Berat Badan Lebih".
   - PB/U-TB/U: `z < -3` "Sangat Pendek"; `-3 ≤ z < -2` "Pendek (Stunted)"; `-2 ≤ z ≤ 3` label "Normal" (enum `tallStature`); `z > 3` "Tinggi".
   - BB/PB-BB/TB: `z < -3` "Gizi Buruk"; `-3 ≤ z < -2` "Gizi Kurang"; `-2 ≤ z ≤ 1` "Gizi Baik"; `1 < z ≤ 2` "Berisiko Gizi Lebih"; `2 < z ≤ 3` "Gizi Lebih"; `z > 3` "Obesitas".
7. `getNormalRange` (baris 467-478): `minWeight = BB/U.minus2SD`, `maxWeight = BB/U.plus1SD`, `minHeight = PB/U.minus2SD`, `maxHeight = PB/U.plus3SD`.
8. `getWflReferenceValue` (baris 485-525) hanya mendukung sdKey `minus3SD, minus2SD, median, plus2SD, plus3SD`; `plus1SD`/`minus1SD` → `null`.
9. **Duplikasi ambang:** `growth_chart_screen.dart` (baris 1081-1120) dan `result_screen.dart` (baris 949-1069) mendefinisikan ulang ambang/label/warna sendiri, dan `growmon_data_engine.dart` (baris 104-137) punya salinan keempat → **TURUNAN DARI KODE:** empat tempat ambang klasifikasi yang harus dijaga tetap sinkron; salah satunya (`_interpretTBU` chart) memberi warna merah untuk "Gizi Lebih" pada rentang berbeda dari `interpretWeightForHeight`.

**Alur 5 — Skrining KPSP** [Sumber: lib/features/kpsp/**]
1. `KpspScreen` memuat `kpspQuestionsProvider(child.ageMonths)` → `KpspEngine.getQuestions(ageMonths)` (kpsp_engine.dart:133): fallback ke kelompok ≤ usia; di bawah 6 bulan → `kpspAgeGroups.first` (baris 147-148).
2. Tiap soal dirender dengan gambar `KpspEngine.getImagePath(ageGroup, no)` = `assets/images/kpsp/kpsp_{usia}_{no}.png` (baris 125-128) + placeholder bila error (kpsp_screen.dart:576, 608).
3. User jawab 'YA'/'TIDAK' via `AnswerPill`; `_answer` menyimpan ke `_answers` dan auto-lanjut setelah 300 ms (baris 53-57).
4. `_next` memblokir bila soal belum dijawab → snackbar `'Harap jawab pertanyaan ini terlebih dahulu'` (baris 724-732); `_submitAndShowResult` memblokir bila `_answers.length != questions.length` → `'Harap jawab semua pertanyaan KPSP'` (baris 774-782).
5. `effectiveAgeGroup = KpspEngine.getEffectiveAgeGroup` (baris 81); skor = `_answers.values.where((v)=>v).length` (baris 87); interpretasi inline: `>=9` appropriate, `>=7` doubtful, else deviation (baris 89-95).
6. `KpspNotifier.submit` (kpsp_provider.dart:72-120): user `null` → `NetworkException('User tidak terautentikasi')`; buat `KpspResultModel.fromScore` (`score = jumlah true`, `evaluatedAt = DateTime.now()`) → `saveResult` → `getLatestResult` → invalidate 2 provider.
7. Repository (`kpsp_repository_impl.dart:45-110`): rate limit hanya saat online; `doc().set({...toMap(), created_at: serverTimestamp})` ke `users/{uid}/children/{cid}/kpsp_results`; **galat Firestore hanya `debugPrint` lalu jatuh ke `_saveKpspOffline`** yang enqueue `SyncOperation(type: createKpspResult)` (baris 75-80, 100-110).
8. Navigasi ke `Routes.kpspResult` dengan `extra {childId, result}` (kpsp_screen.dart:116-122).
9. `KpspResultScreen` menampilkan skor selalu dengan penyebut `/10` hardcoded (baris 149-151) + daftar intervensi: prioritas `GrowmonDataEngine.getKpspIntervensi(key)`, fallback teks hardcoded per interpretasi (baris 378-400).
10. Ambang 9/7 terduplikasi di 3 tempat: `kpsp_result_model.dart:68-72`, `kpsp_screen.dart:89-95`, dan `AppConstants.kpspScoreAppropriateMin=9`/`kpspScoreDoubtfulMin=7` (app_constants.dart:102-103) — **konstanta `AppConstants` tidak dibaca kode KPSP** (**TURUNAN DARI KODE:** nilai diubah di 2 tempat literal, bukan 1 konstanta).
11. `KpspEngine.calculateScore` (baris 164-166) terdefinisi tetapi **tidak dipakai jalur submit nyata**.

**Alur 6 — Rekomendasi gizi & stimulasi** [Sumber: lib/features/recommendation/**, lib/core/utils/recommendation_engine.dart]
1. `recommendationProvider` (recommendation_provider.dart:11-44): butuh user login; `latestGrowthProvider` `null` → hasil `null`; `kpspInterpretation` default `appropriate`; `nutritionalStatus` default `'good'`; memanggil `getRecommendation(..., zscoreWfl: latestGrowth.zscoreWfl)`.
2. `RecommendationRepositoryImpl.getRecommendation` (baris 17-50): baca cache Hive box `growth_cache` key `recommendation_{childId}_{status}_{kpsp}_{ageMonths}` (TTL 1 jam); miss → `RecommendationEngine.generate(...)` → simpan cache. **Tidak ada try/catch** → galat melempar ke provider.
3. `RecommendationEngine.generate` (baris 11-107): bila `GrowmonDataEngine.isInitialized` → `getStatusGuideFromZScore(zscoreWfl)` bila zWfl ada, else `getStatusGuide(status)`; ambil maks **5 tips gizi** + `take(3)` ekstra (baris 32-40); tambahkan `'⚠ ${tindakLanjut}'` (baris 43); stimulasi = `getStimulasiForAge` + `getKpspIntervensi(kpspKey)` + `stimulasiTambahan` (baris 52-74); fallback data statis `NutritionRecommendationData`/`StimulationRecommendationData` (baris 46, 76-80).
4. `urgency = _maxUrgency(gizi, kpsp)` dengan urutan `['normal','warning','danger']` (baris 132); `_normalizeStatus` default → `good` (baris 109-119).
5. `_buildSummary` (baris 138-166): severe/deviation → teks "SEGERA konsultasikan…"; bukan good/doubtful → "…perlu perhatian…"; selainnya teks apresiasi.

**Alur 7 — Offline → sinkronisasi** [Sumber: lib/core/sync/**, lib/core/network/connectivity_service.dart]
1. `main.dart:68` me-`watch(syncOnConnectProvider)` → provider memasang listener `ConnectivityService.instance.isOnline` (sync_engine.dart:128-133).
2. `ConnectivityService` singleton, state awal `false` (baris 52), listener sistem + `Timer.periodic` 10 detik (baris 74); verifikasi riil: DNS lookup `google.com` (timeout 2 s) dan GET `https://clients3.google.com/generate_204` mengharapkan status 204 (timeout 3 s) (baris 104-118); di web (`kIsWeb`) selalu dianggap `true` (lihat E.5).
3. Saat offline, tiap repository memanggil jalur `*Offline`: data ditulis ke Hive + `SyncOperation` di-enqueue ke box `sync_queue` (key = id operasi, value = `jsonEncode`).
4. `SyncOperationType` punya **8 nilai persis**: `createGrowthRecord`, `updateGrowthRecord`, `deleteGrowthRecord`, `createKpspResult`, `updateUserProfile`, `createChild`, `updateChild`, `deleteChild`; nilai tak dikenal saat deserialisasi jatuh ke `createGrowthRecord` (sync_queue.dart:7-16, 60-63).
5. Payload diserialisasi khusus: `Timestamp` → `{'__type__':'Timestamp', seconds, nanoseconds}`, `DateTime` → `{'__type__':'DateTime', iso}`, rekursif untuk Map/List (baris 121-159).
6. `SyncEngine.processQueue()` (baris 28-50): loop **sekuensial** (tanpa konkurensi) atas `getAll()` yang terurut `createdAt` **ASC (FIFO)**; tiap operasi → `_execute`.
7. `_execute` (baris 52-72): `create` → `docRef.set(payload)`; `update` → `docRef.update(payload)`; `delete` → `docRef.delete()`.
8. Sukses → `_queue.remove(id)`. Gagal → `retryCount+1`; **bila `retryCount >= _maxRetry (3)` operasi DIHAPUS dari antrean** tanpa dead-letter, tanpa log, tanpa notifikasi ke user (baris 16, 52-72) → **TURUNAN DARI KODE:** data offline yang gagal 3 kali hilang diam-diam.
9. `_invalidateCacheForOp` (baris 74-109) menghapus cache terkait per tipe operasi (growth → `growth_cache`, kpsp → `kpsp_data`, child → `children_cache`); `parentUid` di-parse dari path (`_extractParentUidFromPath`, baris 111-117).

**Alur 8 — Faskes terdekat** [Sumber: lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart]
1. Dashboard → ServiceCard → `context.push(Routes.nearbyFaskes, extra: child)`; router me-cast `state.extra as ChildModel` (app_router.dart:397).
2. Layar memuat profil parent (`parentUid`); user/parent `null` → layar "SEGERA HADIR" (baris 162-165); loading → shimmer (baris 161).
3. Ambil **kecamatan orang tua** dari field `district`, dinormalisasi lowercase (baris 168-192).
4. **Hanya** nilai `'pantai labu'` atau `'polonia'` yang punya data (5 entri statis `_allFaskes`, baris 14-70); sisanya → `_buildComingSoon` (baris 269-479).
5. Render kartu: badge jenis (`Induk` → warna puskesmas, selainnya posyandu) (baris 650-653), alamat/desa, tombol "Petunjuk Arah (Maps)" → `_launchMaps(mapsUrl)` via `url_launcher` (baris 77-94, 773-805).
6. **Tidak ada permintaan izin lokasi GPS, tidak ada koordinat, tidak ada perhitungan jarak** → **TURUNAN DARI KODE:** nama fitur "Faskes Terdekat" tidak mencerminkan mekanisme "terdekat" di kode. (Catatan: `BLACKBOX_TESTING.md` baris 159-161 mendeskripsikan izin GPS & jarak km; klaim itu tidak sejalan dengan kode — lihat E.3.)

**Alur 9 — Reset password via email (deep link)** [Sumber: lib/features/auth/**, lib/core/router/app_router.dart, firebase.json]
1. `ResetPasswordScreen._sendReset` (baris 74-117): validasi `'Email harus diisi'` + cek `@`/`.` → `sendPasswordResetEmail(email, ActionCodeSettings)`.
2. `ActionCodeSettings`: url `https://growmon-app.web.app/__/auth/action?email=...`, `androidPackageName`/`iOSBundleId` = `com.growmon.app`, `androidMinimumVersion: '21'`, `handleCodeInApp: true` (auth_repository_impl.dart:122-129).
3. Firebase Hosting me-rewrite `/__/auth/action` → `/auth-action.html` (firebase.json:14-17); GoRouter `redirect` membaca query `mode`/`oobCode` dan mengarahkan `mode=resetPassword` → `/reset-password/confirm?oobCode=…` (app_router.dart:66-78).
4. `ResetPasswordConfirmScreen._getOobCode` (baris 92-107): pakai parameter widget, atau (web) baca `getPlatformStorage().getItem('auth_oobCode')` dari `sessionStorage`.
5. `_verifyResetCode` (baris 118-137) → `checkActionCode`; `_resetPassword` (baris 139-193): `'Link reset tidak valid'`, `'Kata sandi harus diisi'`, `< 8` → `'Kata sandi minimal 8 karakter'`, `validatePasswordStrength`, `'Konfirmasi kata sandi tidak cocok'` → `confirmPasswordReset(oobCode, pass)`.

**Alur 10 — Ubah email + revert** [Sumber: lib/features/profile/**]
1. `ChangeEmailScreen` → `repo.verifyBeforeUpdateEmail(newEmail)` (auth_repository_impl.dart:488).
2. Tautan menghasilkan `mode=verifyAndChangeEmail` → redirect `/verify-pending-email` (app_router.dart:71-72) atau `mode=recoverEmail` → `/revert-email-change` (baris 75-76).
3. `VerifyEmailChangeScreen`: `_startVerification` (baris 72-86), `_checkIfAlreadyVerified` (88-100), `_startPolling` interval 2 s (102-117), `_verifyFromLink` (143-182) dengan `applyActionCode`; kembali → `Routes.profile` (baris 205).
4. **Fakta:** `_verifyPendingEmail` (verify_pending_email_screen.dart:99-109) dan `_revertEmailChange` (revert_email_change_screen.dart:114-123) **men-set `_isSuccess = true` bahkan di dalam blok `catch`** → kegagalan dilaporkan berhasil ke user. **Tidak ada pembaruan field `email` pada dokumen `users/{uid}`** → **TURUNAN DARI KODE:** alamat email di Firestore tetap lama setelah email akun berubah.

**Alur 11 — Ekspor data admin (PDF/Excel)** [Sumber: lib/features/admin/**]
1. Tab "Laporan" (`admin_dashboard_report_tab.dart`) tombol ekspor → `_exportPdf` (baris 28-53) / `_exportExcel` (baris 55-80).
2. **Sebelum ekspor, `_applyClientFilters(allEntries)` hanya `return allEntries;` (baris 24-26)** → filter aktif diabaikan.
3. `AdminRepositoryImpl.exportPdf` (baris 214-354): `pw.Document` + `MultiPage`, A4 landscape, 8 kolom, header/footer `'© 2026 Growmon'`; `exportExcel` (baris 373-534): sheet `'Data Anak Growmon'`, `excel.delete('Sheet1')`, ringkasan agregat di kolom 10/11, `excel.encode() ?? []`.
4. Simpan ke `getTemporaryDirectory()` → `laporan_growmon.pdf` / `data_anak_growmon.xlsx` → `Share.shareXFiles` (baris 40-44, 69-71).
5. Data kosong → pesan `'Tidak ada data untuk diekspor'` (baris 35, 62). `catch` → snackbar generik (baris 46, 73).
6. **Batasan portabilitas:** file ini meng-`import 'dart:io'` (baris 1) yang **tidak tersedia di Flutter Web** → **TURUNAN DARI KODE:** jalur ekspor tidak dapat berjalan pada build web yang ada di `hosting/public`.

**Alur 12 — Force update** [Sumber: lib/core/remote_config/app_version_service.dart, lib/features/splash/**]
1. `AppVersionService.checkVersion()` membandingkan `PackageInfo.version` dengan `RemoteConfigService.minVersionAndroid` memakai pembanding semver `_isVersionLower` (baris 41-51); status `upToDate`/`updateRequired`; **saat error → `upToDate`** (baris 34-35).
2. Splash memblokir navigasi dan menampilkan layar `'Pembaruan Wajib!'` dengan `'Versi Anda: …'`, `'Versi Minimum: …'`, tombol membuka `appUpdateUrl` (splash_screen.dart:65-75, 210, 241, 259, 286-288).
3. Duplikasi sumber nilai: key Remote Config (`min_version_android`, `app_update_url`) dan field Firestore `app_config/{min_version_android, latest_version, force_update}` keduanya dideklarasikan [app_constants.dart:105-111; firestore_schema.dart:62-64]. **TURUNAN DARI KODE:** hanya jalur Remote Config yang terbukti dibaca di splash; jalur `app_config` Firestore tidak terbukti dipakai untuk keputusan force-update di file yang diperiksa.

#### D.4 Diagram yang sudah ada di proyek

| Jenis diagram | Format | Lokasi persis | Catatan |
|---|---|---|---|
| Arsitektur layered (UI/Presentation → Domain/Business Logic → Data/Storage), mermaid `graph TD` | Mermaid | [Sumber: DESAIN.md — baris 22-45] | Menunjukkan Widgets→Riverpod→{ZScoreCalc, KpspEngine, RecEngine}, SyncEngine→SyncQueueBox/Firestore, HiveCache, FirebaseAuth |
| **ERD** `erDiagram` 4 entitas (USERS, CHILDREN, GROWTH_RECORDS, KPSP_RESULTS) + relasi `owns`/`has`/`does` | Mermaid | [Sumber: DESAIN.md — baris 62-118] | Field pada ERD tidak mencakup `email`, `email_verified`, `onboarding_*` yang benar-benar ditulis kode (lihat D.1) |
| Flowchart routing & otentikasi berbasis peran (`flowchart TD`) | Mermaid | [Sumber: DESAIN.md — baris 173-182] | Alur Splash→CheckAuth→FetchRole→CheckRole→AdminDash/UserDash |
| Sequence diagram skrining KPSP (`sequenceDiagram`, aktor Orang Tua/Nakes, App, Engine, DB) | Mermaid | [Sumber: DESAIN.md — baris 200-218] | Memuat ambang skor ≥9 / 7-8 / <7 |
| Struktur folder `lib/` | Blok kode teks | [Sumber: README.md — baris 70-103] | — |
| Tabel design system (warna, tipografi, spacing/radius) | Tabel | [Sumber: DESAIN.md — baris 136-164] | Nilai aktual ada di `lib/core/theme/app_colors.dart` (lihat D.5) |
| Daftar halaman/screen per modul | Daftar berpoin | [Sumber: DESAIN.md — baris 222-273] | 9 modul |
| File gambar diagram (PNG/SVG/EXD/PDF) | — | **TIDAK ADA DIAGRAM BERUPA FILE GAMBAR DI PROYEK** (`assets/illustrations/` kosong, 0 file) | [Sumber: hasil `ls assets/illustrations`] |
| Use Case diagram, Activity diagram, UI mockup/wireframe | — | **TIDAK DITEMUKAN DI PROYEK** | — |

Karena Use Case / Activity diagram tidak ada, berikut **data mentah untuk membuatnya** — semuanya **TURUNAN DARI KODE** (aktor dari peran & layar, use case dari rute/fitur), bukan diagram asli proyek:

**Aktor:** `Pengguna Anonim` (belum login), `Orang Tua (parent)`, `Orang Tua belum terverifikasi email`, `Tenaga Kesehatan/Admin (nakes)`, `Sistem Firebase (Auth/Firestore/FCM)`, `Sistem Penyimpanan Lokal (Hive + SyncEngine)`, `API Wilayah Indonesia (emsifa.com)`.

**Use case — Anonim:** membuka splash; melihat welcome; login email/password; login Google; registrasi; lupa password; reset password via tautan; membuka tautan verifikasi/revert email.
**Use case — Parent belum terverifikasi:** melihat layar verifikasi email; resend verifikasi; menunggu polling verifikasi.
**Use case — Parent:** masuk dashboard; tambah/lihat/pilih/edit/**hapus** anak; lengkapi profil sosiodemografi; edit profil; ganti password; ganti email; input pengukuran BB/TB; edit & hapus rekaman; lihat grafik; lihat riwayat; jalankan skrining KPSP; lihat hasil KPSP & intervensi; lihat ringkasan hasil & rekomendasi; lihat panduan gizi seimbang; lihat gizi spesifik usia; lihat panduan MPASI; lihat resep MPASI; buka faskes (hanya 2 kecamatan); baca & hapus notifikasi; izin notifikasi; lihat tentang aplikasi; logout.
**Use case — Admin:** masuk dashboard admin; lihat 8 kartu statistik; lihat grafik donut/bar; lihat tabel anak (search, filter status, sort, pagination klien, refresh); lihat detail anak (2 tab riwayat + imunisasi); ekspor PDF; ekspor Excel; logout.
**Use case — Sistem:** hitung Z-Score; interpretasi status gizi; hitung skor & interpretasi KPSP; generate rekomendasi; cache TTL; enqueue & process sync queue; kirim & jadwalkan notifikasi; cek versi aplikasi.

#### D.5 Rancangan antarmuka (UI) — apa yang ada, tanpa penilaian

**Design system yang terdefinisi di kode:**
- Warna (`lib/core/theme/app_colors.dart` baris 6-156, ±90 konstanta). Nilai kunci: `primary #880E4F`, `primaryLight #FF6B95`, `primaryContainer #FFE4EC`, `secondary #006B5F`, `secondaryContainer #E0F2EF`, `accent #880E4F`, `success #4CAF50`, `warning #F06292`, `error #E91E8C`, `background #FCF9F8`, `surface #FFFFFF`, `textPrimary #1A0A10`, `textSecondary #5C3347`, `textHint #A07080`; gradien `#FFB1C2→#E91E8C→#880E4F` dan `#E91E8C→#880E4F`; warna Z-Score `zScoreMinus3 #DC2626`, `zScoreMinus2 #EA580C`, `zScoreMedian #006B5F`, `zScorePlus2 #1E40AF`, `zScorePlus3 #DC2626`; warna KPSP `kpspAppropriate #247A48`, `kpspDoubtful #DEA805`, `kpspDeviation #B51D1D`; faskes `puskesmaColor #1565C0`/`puskesmaBg #E3F2FD`, `posyanduColor #00897B`/`posyanduBg #E0F2F1`.
  **Temuan faktual:** `error = #E91E8C` identik dengan `primaryLight`/`accent` dalam nuansa pink; `warning = #F06292` juga pink — **TURUNAN DARI KODE**: warna "error/warning" tidak dibedakan secara hue dari warna brand. DESAIN.md baris 143-144 mencatat nilai yang sama (`Accent/Warning #F06292`, `Error/Critical #E91E8C`).
- Tipografi (`app_typography.dart` baris 11-69): `displayLarge 32/w800/ls-0.8`, `displayMedium 26/w800`, `displaySmall 22/w700`, `headlineLarge 20/w700`, `headlineMedium 18/w700`, `headlineSmall 16/w600`, `bodyLarge 16/w400`, `bodyMedium 14/w400`, `bodySmall 12/w400`, `labelLarge 15/w600`, `labelMedium 13/w600`, `labelSmall 11/w600/ls0.3`. **Beda dengan DESAIN.md baris 154-159** yang menyebut `Body Large/Medium line height 1.55` dan `Label Medium 13/w600` — baris-tinggi tidak dicantumkan sebagai properti di `app_typography.dart` pada style yang diperiksa.
- Spacing/radius (`app_spacing.dart` baris 6-29): xs4 sm8 md12 lg16 xl20 xxl24 xxxl32 huge48; screenPadding h20/v16; cardPadding 16; radius xs6 sm10 md14 lg16 xl20 xxl28 full100; AppShadows card/elevated/button/glass.
- Tema (`app_theme.dart` baris 10-142): Material 3, `ColorScheme` manual, radius kartu `AppRadius.xl`, tinggi minimum tombol 56.
- Transisi antar layar: `CustomTransitionPage` Fade 300 ms maju / 250 ms mundur, `Curves.easeIn` untuk semua rute [Sumber: app_router.dart — `_fadeTransition` baris 417-431].
- Bahasa: `locale: Locale('id','ID')`, `supportedLocales: [id_ID, en_US]` [Sumber: lib/main.dart — baris 76-80].

**Daftar 34 layar (file `*_screen.dart`) + elemen utama:**

| Modul | File layar | Elemen utama yang ada di kode |
|---|---|---|
| splash | splash_screen.dart (435) | logo `assets/images/icon.png`, tagline `'PANTAU TUMBUH KEMBANG ANAK'`, gradien `#880E4F→#4A0027`, layar `'Pembaruan Wajib!'`, kredit `'Dibuat oleh Tim Growmon App'` |
| auth | welcome_screen.dart (630) | badge statis `'Standar WHO'`/`'KPSP'`/`'Gizi'`, tombol Masuk/Daftar, `AppFooter` |
| auth | login_screen.dart (887) | field email/HP + password dengan ikon mata, tombol Google, dialog "Email Belum Diverifikasi", link lupa password & daftar |
| auth | register_screen.dart (833) | field nama, email, HP, password + konfirmasi, validator, tombol Google, teks `'Mulai pantan tumbuh kembang si kecil'` (typo baris 443) |
| auth | reset_password_screen.dart (721) | field email, state `_sent` mengubah isi body (baris 338) |
| auth | reset_password_confirm_screen.dart (899) | field password baru + konfirmasi, indikator kekuatan, status verifikasi link |
| onboarding | child_form_screen.dart (1416) | field nama, date picker, pil gender L/P, jenis persalinan, 4 dropdown wilayah, checklist imunisasi, dialog blokir offline, CTA simpan |
| onboarding | edit_child_screen.dart (1276) | form sama + `_formKey.validate()`, prefill data lama |
| dashboard | dashboard_screen.dart (~800) | HeroSection (chip 'AKTIF SEKARANG'/'MODE OFFLINE'), ProfileIncompleteBanner, NotificationPermissionBanner, daftar anak vertikal, TipsHariIniCard, bell '9+', bottom nav, sheet tambah anak, dialog hapus |
| dashboard | child_dashboard_screen.dart (~2300) | CompactStatusCard 'STATUS GIZI', 2 StatusCard (BB, PB/TB), 4 QuickActionTile, AnimatedButton 'Lihat Hasil & Rekomendasi', seksi Imunisasi (9 item + CircularProgress + bottom sheet), seksi Kognitif KPSP, 3 ServiceCard (Gizi/MPASI/Faskes), banner `_buildBetaNoticeSection` 'VERSI BETA' untuk ≥25 bln |
| dashboard | growth_history_screen.dart | daftar kartu riwayat urut desc, chip status, label umur saat ukur, aksi edit/hapus + dialog, empty state 'Belum ada data pengukuran' |
| dashboard | notification_screen.dart | banner izin, daftar log dengan timestamp relatif, aksi hapus semua + dialog, kartu notifikasi (`onTap` kosong) |
| dashboard | nearby_faskes_screen.dart | daftar kartu faskes + badge jenis + alamat + 'Petunjuk Arah (Maps)', shimmer loading, layar 'SEGERA HADIR' |
| dashboard | mpasi_guide_screen.dart | 4 tab usia (0–6/6–8/9–11/12–23 Bulan), kartu ringkasan/prinsip/makanan dihindari/suplemen, kartu resep dengan gambar, bottom nav |
| dashboard | age_specific_mpasi_screen.dart | tabel tekstur/frekuensi/porsi, contoh menu, bahan & cara membuat, nilai gizi per porsi, resep `usia_2_5_tahun` |
| dashboard | age_specific_nutrition_screen.dart | kartu ASI khusus <6 bln, kebutuhan energi, cairan, komponen makanan, `take(7)` |
| dashboard | balanced_nutrition_menu_screen.dart | 4 tab gizi seimbang, `komponen_makanan`, `makanan_dihindari`, bottom nav |
| growth | growth_input_screen.dart (1473) | `_heroZone`, 2 `_CleanInputCard` (BB, PB/TB), `_buildDateSelector`, `_buildReferenceCard` (rentang normal), `_buildGuideAccordion`, `_buildCTA`, skeleton, `_errorScaffold` 'Sesi Berakhir' |
| growth | growth_chart_screen.dart (2271) | 3 kartu grafik (BB/Umur, PB-Umur/TB-Umur, BB/PB-BB/TB) dengan garis referensi SD + legenda, `_buildStatusGrid` dengan `Z = toStringAsFixed(2)`, banner status per grafik, tooltip titik, empty state, `_buildError` 'Terjadi Kesalahan' |
| kpsp | kpsp_screen.dart (837) | progress bar, kartu soal + gambar stimulasi 200 px, pil YA/TIDAK, bottom bar, dialog bantuan (`_buildHelpTipItem`), `PopScope(canPop:false)` |
| kpsp | kpsp_result_screen.dart (402) | `_buildResultCard` skor `x/10` + badge warna, `_buildIntervensiCard`, CTA 'Kembali' |
| result | result_screen.dart (1621) | `_buildHeroHeader`, `_buildStatusCards` (3 kartu), `_MetricTile`, `_ArcPainter`, `_ExpandableCard`, `_ReminderBanner`, `_PillButton`, seksi rekomendasi gizi & stimulasi, seksi imunisasi, `_ShimmerBox` |
| profile | profile_screen.dart (235) | sliver header + avatar + badge, `AkunCard`, `SosialEkonomiCard`, tips card, logout button, `ErrorView`, skeleton |
| profile | complete_profile_screen.dart (1198) | `AppStepper`, `AppTextField`, `AppDropdown`, `AppButton` (satu-satunya layar yang memakai widget shared ini), 12 field sosiodemografi |
| profile | edit_profile_screen.dart (970) | form kontak & domisili, skeleton, dropdown pendidikan/pekerjaan/penghasilan |
| profile | change_password_screen.dart (405) | 3 field password + validator |
| profile | change_email_screen.dart | field email baru + konfirmasi + password |
| profile | email_verification_screen.dart (741) | status polling, tombol kirim ulang, 'Kembali ke Login' |
| profile | verify_email_change_screen.dart (658) | spinner verifikasi, sukses/gagal, kembali ke profil |
| profile | verify_pending_email_screen.dart | status & polling 2 s |
| profile | revert_email_change_screen.dart | layar sukses (cabang error tak terjangkau) |
| profile | about_app_screen.dart | versi hardcoded, daftar acuan standar, tim peneliti dengan peran hardcoded, footer |
| admin | admin_dashboard_screen.dart (50) | `Future.microtask(_checkUserData)` + `AdminDashboardTab` |
| admin | admin_dashboard_tab.dart (234) | IndexedStack 3 tab, bottom nav blur, dialog logout, spinner ekspor |
| admin | admin_dashboard_stats_tab.dart (44) | PieDonutChart, BarStatusChart, HorizontalBarChart |
| admin | admin_dashboard_data_tab.dart (1275) | 8 stat card, search 'Cari nama anak atau ibu...', dropdown status, sort Terbaru/Terlama, tombol filter wilayah (tanpa dropdown), tabel 'DATA ANAK TERDAFTAR', skeleton/error/kosong, footer pagination 'Halaman X dari Y', RefreshIndicator, AppFooter |
| admin | admin_dashboard_report_tab.dart (181) | baris ringkasan, 2 kartu tombol ekspor PDF/Excel, pesan 'Tidak ada data untuk diekspor' |
| admin | admin_child_detail_screen.dart (2155) | header anak, TabController 2 tab ('Riwayat Pertumbuhan', 'Riwayat KPSP'), ringkasan Z-Score, timeline, tile imunisasi 9 item, `_buildEmptyState` |

Jumlah file layar: **34** (dihitung dengan `find lib -name '*_screen.dart' | wc -l`), ditambah `_FeatureUnavailableScreen` yang didefinisikan inline di `app_router.dart` baris 434-545 (bukan file terpisah).

---

### E. HASIL, PENGUJIAN, DAN KEKURANGAN

#### E.1 Hasil per modul/fitur

| Modul | File & baris | Yang SUDAH bisa dilakukan (terbukti di kode) | Rute/halaman terkait |
|---|---|---|---|
| Splash/inisialisasi | 1 file / 435 baris | Inisialisasi 7 engine, cek versi & blokir force-update, routing 4 cabang (welcome/login/dashboard/admin), tampilan minimum 3 detik | `/splash` [Sumber: lib/features/splash/presentation/screens/splash_screen.dart] |
| Autentikasi | 9 file / 5.138 baris | Login email & HP, login Google, registrasi dengan 8 validasi berjenjang, verifikasi email + resend, reset password in-app, ganti password dengan reauth, logout bersih (7 box), simpan FCM token | `/login`, `/register`, `/reset-password`, `/reset-password/confirm`, `/verify-email`, `/auth-action` [Sumber: lib/features/auth/**] |
| Onboarding & anak | 5 file / 3.300 baris | Buat/edit/**hard-delete** anak, wilayah lahir 4 level dari API eksternal, prefilled alamat, immunization checklist, stepper profil sosiodemografi orang tua, penanda `onboarding_complete` | `/child-form`, `/edit-child/:childId`, `/complete-profile` [Sumber: lib/features/onboarding/**] |
| Dashboard parent | (bagian dashboard, 40 file) | Daftar & pilih anak, tambah/hapus anak dengan guard & konfirmasi, pull-refresh, tips harian, quick actions, progres imunisasi, badge notifikasi, bottom nav | `/dashboard`, `/dashboard/child/:childId` [Sumber: lib/features/dashboard/presentation/screens/dashboard_screen.dart, child_dashboard_screen.dart] |
| Pertumbuhan (growth) | 6 file / 4.824 baris | Input & edit & hapus pengukuran; hitung 3 Z-Score + status gizi sebelum simpan; tampilkan rentang normal; 3 grafik kurva + garis referensi SD + tooltip; riwayat; 4 notifikasi otomatis pasca-simpan | `/growth-input`, `/growth-chart`, `/growth-history/:childId` [Sumber: lib/features/growth/**] |
| KPSP | 6 file / 1.730 baris | 70 soal (7 kelompok × 10), wizard per soal dengan gambar, blokir soal kosong, skor & 3 interpretasi, layar hasil + daftar intervensi, simpan offline-first | `/kpsp`, `/kpsp-result` [Sumber: lib/features/kpsp/**] |
| Rekomendasi | 3 file / 111 baris | Generate tips gizi (maks 5+3) & stimulasi, tingkat urgensi 3 level, ringkasan teks, cache TTL 1 jam | dipakai oleh `/result` [Sumber: lib/features/recommendation/**] |
| Hasil/summary | 1 file / 1.621 baris | Layar gabungan status gizi + KPSP + rekomendasi + imunisasi, menghitung ulang Z-Score dengan fallback berjenjang, kartu dapat dibuka-tutup, banner pengingat | `/result` [Sumber: lib/features/result/presentation/screens/result_screen.dart] |
| Edukasi gizi & MPASI | (di dashboard) | 4 tab MPASI, gizi seimbang 4 tab, gizi & MPASI spesifik usia, 24 resep dengan bahan/takaran/cara/nilai gizi/gambar, suplemen wajib kelompok 12–23 bln | `/nutrition-menu`, `/age-specific-nutrition`, `/mpasi-guide`, `/age-specific-mpasi` [Sumber: lib/features/dashboard/presentation/screens/mpasi_guide_screen.dart dkk.] |
| Faskes | 1 file | Daftar statis 5 faskes untuk 2 kecamatan, tautan arah Google Maps, layar "SEGERA HADIR" untuk kecamatan lain | `/nearby-faskes` [Sumber: lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart] |
| Notifikasi | 1 file service + provider | 3 channel, 5 jenis penjadwalan (bulanan, imunisasi H-1, milestone KPSP, ulang tahun, anniversary), inbox maks 50 + dedup 60 menit, alur izin + buka pengaturan, FCM foreground & background | `/notifications` [Sumber: lib/core/notifications/notification_service.dart, lib/features/dashboard/presentation/screens/notification_screen.dart] |
| Profil | 30 file / 7.205 baris | Lihat & edit profil, ganti password, ganti email + verifikasi + pending + revert, layar about, logout, badge verifikasi | `/profile`, `/edit-profile`, `/change-password`, `/change-email`, `/verify-email-change`, `/verify-pending-email`, `/revert-email-change`, `/about-app` [Sumber: lib/features/profile/**] |
| Admin | 23 file / 6.617 baris | Dashboard agregat 3 tab, 8 stat card, 3 grafik, tabel anak dengan search/filter-status/sort/pagination klien, detail anak 2 tab, ekspor PDF & Excel | `/admin`, `/admin/child/:childId` [Sumber: lib/features/admin/**] |
| Sync/offline | 2 file | 8 tipe operasi, antrean FIFO di Hive, serialisasi Timestamp/DateTime, retry 3×, invalidasi cache per tipe, pemicu otomatis saat online | berjalan di latar (main.dart:68) [Sumber: lib/core/sync/**] |
| Infrastruktur wilayah | 2 file | Ambil & cache provinsi/kabupaten/kecamatan/desa dari API eksternal, TTL 30 hari, normalisasi nama | dipakai form anak & profil [Sumber: lib/core/location/location_service.dart, lib/core/data/indonesia_locations.dart] |
| Design system & widget shared | 4 file theme + 15 file shared | Tema Material 3, 35 rute dengan fade transition, widget form/nav/state bersama | seluruh aplikasi [Sumber: lib/core/theme/**, lib/shared/widgets/**] |

#### E.2 Screenshot yang HARUS diambil dari aplikasi berjalan

Belum ada satu pun screenshot di proyek (**TIDAK DITEMUKAN DI PROYEK** — folder `assets/illustrations/` kosong dan tidak ada file tangkapan layar). Daftar yang perlu diambil:

| Nama Screenshot | Halaman/Fitur yang ditampilkan | Langkah menampilkannya |
|---|---|---|
| Splash | Logo + tagline 'PANTAU TUMBUH KEMBANG ANAK' | Jalankan aplikasi (`flutter run`), tampil ≤3 detik sebelum routing |
| Force update (opsional, perlu Remote Config) | Layar 'Pembaruan Wajib!' + Versi Anda/Versi Minimum | Set Remote Config `min_version_android` > versi paket, buka aplikasi |
| Welcome | Landing + tombol Masuk/Daftar + footer kreditor | Logout, atau buka aplikasi tanpa sesi |
| Login | Form email/password + ikon mata + tombol Google | Klik 'Masuk' di Welcome |
| Dialog email belum diverifikasi | Judul 'Email Belum Diverifikasi' + Batal/Kirim Ulang | Login dengan akun yang `emailVerified == false` |
| Register | Form 4 field + pesan validasi | Klik 'Daftar' di Welcome; submit kosong untuk memunculkan pesan |
| Verifikasi email | Layar polling + tombol kirim ulang | Selesai registrasi (menuju `/verify-email`) |
| Reset password (terkirim) | State `_sent` menggantikan body form | Submit email valid di `/reset-password` |
| Reset password confirm | Field password baru + konfirmasi | Buka tautan email `/reset-password/confirm?oobCode=…` |
| Lengkapi profil orang tua (stepper) | 12 field sosiodemografi per langkah | Login akun baru, buka dashboard, pilih 'tambah anak' → dialog guard → `/complete-profile` |
| Form profil anak | Field nama, date picker, pil L/P, jenis persalinan, 4 dropdown wilayah, checklist imunisasi | Setelah profil orang tua lengkap, klik tambah anak |
| Dashboard orang tua | Hero card, daftar anak, tips harian, bell, bottom nav | Login akun parent dengan ≥1 anak |
| Dashboard anak | Kartu status gizi, quick actions, imunisasi + progress ring, seksi kognitif, 3 service card | Klik salah satu anak |
| Input pertumbuhan | 2 kartu input + tanggal + kartu rentang normal + akordeon panduan | Klik 'Input Pertumbuhan' |
| Hasil perhitungan Z-Score | Kartu status dengan nilai `Z = …` | Simpan pengukuran, buka `/growth-chart` |
| Grafik BB/U | Kurva + garis referensi −3SD…+3SD + tooltip titik | `/growth-chart` saat anak punya ≥2 rekaman |
| Grafik BB/PB (atau BB/TB) | Kartu grafik ketiga | gulir pada halaman yang sama |
| Riwayat pertumbuhan | Daftar rekaman + chip status + aksi edit/hapus | `/growth-history/:childId` |
| KPSP — soal dengan gambar | Kartu soal + ilustrasi stimulasi + pil YA/TIDAK | Klik 'Tes KPSP' (usia anak 6–24 bln) |
| KPSP — pesan blokir | Snackbar 'Harap jawab pertanyaan ini terlebih dahulu' | Klik 'Berikutnya' tanpa menjawab |
| Hasil KPSP 'Sesuai' | Badge hijau + skor `x/10` + intervensi | Jawab 10 YA |
| Hasil KPSP 'Meragukan' | Badge kuning | Jawab 7–8 YA |
| Hasil KPSP 'Penyimpangan' | Badge/warna merah + intervensi | Jawab ≤6 YA |
| Hasil & Rekomendasi | Header hero, 3 kartu status, ring KPSP, daftar tips gizi & stimulasi | Klik 'Lihat Hasil & Rekomendasi' |
| MPASI Guide 4 tab | Tab 0–6/6–8/9–11/12–23 Bulan + kartu prinsip | Menu MPASI di bottom nav |
| Resep MPASI dengan gambar | Kartu resep: bahan, bumbu, cara membuat, nilai gizi, foto | Buka daftar resep pada kelompok 6–8/9–11/12–23 |
| Gizi spesifik usia | Tabel energi, tekstur, porsi, frekuensi, cairan | ServiceCard 'Gizi' di dashboard anak (usia <24 bln) |
| Gizi seimbang (Isi Piringku) | 4 tab komponen makanan | Menu 'Gizi' di bottom nav |
| Guard 'Fitur Sedang Dikembangkan' | Layar `_FeatureUnavailableScreen` judul 'Panduan MPASI' | Set anak usia ≥24 bln lalu buka MPASI spesifik usia |
| Faskes (daftar + tombol arah) | 5 kartu faskes + 'Petunjuk Arah (Maps)' | Login akun parent dengan `district` = 'Pantai Labu' atau 'Polonia' |
| Faskes 'SEGERA HADIR' | Layar coming-soon | Akun dengan `district` di luar 2 nilai itu |
| Notifikasi | Banner izin + daftar log + timestamp relatif | Menu lonceng di dashboard |
| Profil | Header + badge + kartu akun + kartu sosial-ekonomi | Tab 'Profil' di bottom nav |
| Tentang aplikasi | Versi, acuan WHO/Kemenkes, daftar tim peneliti | Menu 'Tentang Aplikasi' di Profil |
| Dashboard Admin — tab Dashboard | 8 stat card + tabel 'DATA ANAK TERDAFTAR' + footer pagination | Login `nakes`/admin → `/admin` |
| Dashboard Admin — tab Statistik | Donut chart + 2 bar chart distribusi status gizi | Tab 'Statistik' |
| Dashboard Admin — tab Laporan | Baris ringkasan + 2 tombol ekspor | Tab 'Laporan' |
| Dialog/sheet ekspor (share sheet) | Share system dengan file `laporan_growmon.pdf` | Klik ekspor PDF (butuh perangkat Android/iOS, lihat catatan `dart:io` di D.3 alur 11) |
| Filter wilayah admin (bukti kekurangan) | Bottom sheet hanya berisi judul 'Filter Wilayah' + tombol 'Terapkan Filter' tanpa dropdown | Klik ikon filter wilayah di tab Dashboard admin |
| Detail anak versi nakes | Header + 2 tab riwayat + tile imunisasi | Klik baris anak di tabel admin |
| Mode offline | Chip 'MODE OFFLINE' di Hero section + dialog blokir offline | Aktifkan mode pesawat, buka dashboard / form anak |
| Antrian sync kosong terisi (bukti) | Isi box `sync_queue` | Setelah input saat offline, nyalakan kembali internet lalu cek log `SyncEngine.processQueue` |

#### E.3 Pengujian — hanya yang terbukti

**a) Test otomatis yang ADA di proyek: 5 file unit test, 1.306 baris** [Sumber: hasil `find test -type f`]

| File | Kelas yang diuji | `group(` | `test(` | Yang diuji |
|---|---|---|---|---|
| test/core/utils/zscore_calculator_test.dart (568 baris) | `ZScoreCalculator`, enum `NutritionalStatus` | 10 | 38 | Perhitungan Z-Score BB/U, PB/U, BB/PB; interpretasi 12 status; `getNormalRange`; interpolasi; edge case (belum init, gender 'X', indikator 'INVALID') |
| test/core/utils/kpsp_engine_test.dart (206) | `KpspEngine` | 5 | 31 | Pemetaan kelompok usia (13→12, 7→6, 8→6, 20→18, 30→24, 4→6), skor 10/9/8/7/6/0 & interpretasi, `kpspAgeGroups == [6,9,12,15,18,21,24]`, fallback kode tak dikenal |
| test/core/utils/recommendation_engine_test.dart (231) | `RecommendationEngine`, `RecommendationResult`, `KpspInterpretation` | 5 | 19 call-site (1 di antaranya loop 7 usia → 7 test) | Tingkat urgensi per kombinasi status×KPSP, isi teks summary, normalisasi string status |
| test/core/cache/cache_service_test.dart (153) | `HiveCacheService` | 5 | 12 | Set/get string/map/list, key hilang → null, TTL kedaluwarsa → null + entri terhapus, `delete`, `clearBox` |
| test/core/network/rate_limiter_test.dart (148) | `RateLimiter`, `RateLimitKeys` | 5 | 15 | 10 request pertama lolos, ke-11 ditolak; `timeUntilNextAllowed`; `reset`/`resetAll`; 5 key unik & tidak kosong |

Assert nilai penting yang terbaca langsung:
- fixture WHO internal `_buildTestJson()` (baris 12-177): BB/U L 12 bln → `median 9.6`, `plus1SD 10.8`, `minus1SD 8.6`, `minus2SD 7.7`, `minus3SD 6.9`, `plus2SD 12.0`, `plus3SD 13.3`; P 12 bln `median 8.9`, `plus1SD 10.1`; PB/U L 6 bln `median 67.6`.
- Assert z: nilai median → `closeTo(0.0, 0.01)`; `plus1SD` → `closeTo(1.0, 0.01)`; `minus1SD` → `closeTo(-1.0, 0.01)`; `minus2SD` → `lessThan(-1.0)`; `z = -3.5` → `severelyUnderweight`; `+1.5` → `overweightRisk`; PB/U `-2.5` → `stunted`; BB/PB `-3.5` → `severelyWasted` dengan `statusLabel == 'Gizi Buruk'`; `+3.5` → `obese`.
- `getNormalRange(12,'L')` → `minWeight 7.7`, `maxWeight 10.8`, `minHeight 71.0`, `maxHeight 82.9`; `(12,'P')` → `minWeight 7.0`; usia 7 → `null`.
- Rate limit: 10 request `isTrue`, request ke-11 `isFalse` (baris 24-35); window 1 menit.
- **Tidak ada test untuk** lapisan repository, provider, screen/widget, sinkronisasi (SyncEngine/SyncQueue), NotificationService, LocationService, RemoteConfig, auth, admin, maupun MPASI engine → **TIDAK DITEMUKAN DI PROYEK** untuk bagian-bagian tersebut.
- **Tidak ada widget test** (`grep testWidgets` = 0), **tidak ada `integration_test/`**, **tidak ada folder `coverage/`** dan tidak ada konfigurasi coverage di `pubspec.yaml`/`analysis_options.yaml`. Catatan: workflow GitHub `integration_tests.yml` (162 baris) pernah di-commit lalu **dihapus** pada commit `9eb1de0`.

**b) Hasil eksekusi test — dijalankan nyata saat dossier ini dibuat** (perintah `flutter test` di `D:/project/Growmon-app`, Flutter 3.41.9 / Dart 3.11.5):

```
00:02 +120 -1: Some tests failed.
```
- **121 test tereksekusi: 120 LULUS, 1 GAGAL.**
- Test yang gagal, persis dari output:
```
interpretHeightForAge z = 0 → normal [E]
  Expected: NutritionalStatus:<NutritionalStatus.normal>
    Actual: NutritionalStatus:<NutritionalStatus.tallStature>
  test\core\utils\zscore_calculator_test.dart 451:7
```
  **Fakta pendukung dari kode:** `interpretHeightForAge` mengembalikan enum `tallStature` untuk rentang `-2 ≤ z ≤ 3` (label "Normal") — zscore_calculator.dart baris 397-422 → **TURUNAN DARI KODE:** kegagalan test bersumber dari penggunaan enum `tallStature` sebagai pembawa label "Normal", sementara test mengharapkan `NutritionalStatus.normal`.

**c) Dokumen pengujian manual yang ADA (self-reported):**
`BLACKBOX_TESTING.md` (57.983 B untuk versi `.html`-nya; keduanya **tidak git-tracked**) berisi **82 skenario** Black Box Testing dalam tabel `No | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan`, dikelompokkan dalam 11 modul, dengan ringkasan akhir: "Total Skenario Test Case: **82**", "Hasil Pengujian Valid (Sesuai Harapan): **82 Skenario (100%)**", "Temuan Defect / Error: **0 (Nihil)**", status "**SIAP DIPAKAI (PRODUCTION READY)**". [Sumber: BLACKBOX_TESTING.md — baris 3, 200-205]
- Dokumen mencantumkan "Daftar Akun Pengujian" dengan email dan password akun uji (baris 9-17). **Nilai kredensial tidak dituliskan di dossier ini** sesuai aturan kerahasiaan; yang dicatat hanya bahwa dokumen tersebut memuat kredensial uji dalam teks biasa dan file itu tidak masuk riwayat git.
- **Tidak ada bukti pendukung** untuk klaim "82/82 valid, 0 defect": tidak ada log test, tidak ada artefak CI, tidak ada tangkapan layar. Nilai "Hasil Pengujian" pada seluruh tabel adalah teks seragam "Sesuai harapan".
- **Kontradiksi yang terbukti antara dokumen dan kode** (fakta, bukan penilaian):
  | Klaim di BLACKBOX_TESTING.md | Kondisi kode sebenarnya | Sumber kode |
  |---|---|---|
  | No. 66-68: "Akses Faskes saat Izin Lokasi (GPS) Ditolak / GPS Aktif — Sistem mendeteksi koordinat & menampilkan … + jarak (km)" | Tidak ada permintaan izin lokasi, tidak ada koordinat, tidak ada penghitung jarak; data faskes hardcoded dan disaring dengan pencocokan string kecamatan | lib/features/dashboard/presentation/screens/nearby_faskes_screen.dart:14-70, 168-192 |
  | No. 29: "Mengunggah foto anak dari Kamera/Galeri — foto diproses, dikompresi" | `image_picker` 0 import; tidak ada jalur kompres/upload; `photoUrl` anak tidak pernah diisi | hasil grep; lib/features/onboarding/presentation/screens/child_form_screen.dart:218 |
  | No. 59: "Ekspor Ringkasan Laporan Kesehatan (PDF/Excel) dari hasil" | Ekspor hanya ada di modul admin; `result_screen.dart` tidak punya jalur ekspor | lib/features/admin/data/admin_repository_impl.dart:214, 373; hasil grep di lib/features/result |
  | No. 79: "form catatan intervensi nakes" | Modul admin read-only, tidak ada satu pun `TextField`/`TextEditingController` di layar detail anak | hasil grep di lib/features/admin |
  | No. 42: "Sistem menampilkan dialog peringatan nilai ekstrem" | Tidak ada validasi batas nilai di form input pertumbuhan (hanya kosong/numeral/tanggal) | lib/features/growth/presentation/screens/growth_input_screen.dart:120-134 |
  | No. 76: "Auth Guard menolak akses `/admin-dashboard` dan mengarahkan kembali ke Dashboard Orang Tua" | Guard router tidak memeriksa role; penolakan terjadi setelah tab admin dibangun (`Future.microtask`) | lib/core/router/app_router.dart:60-95; lib/features/admin/presentation/screens/admin_dashboard_screen.dart:28-50 |
  | Dokumen tidak menyebut | 1 unit test gagal saat dieksekusi | output `flutter test` di atas |

**d) Skenario pengujian manual yang BISA dilakukan** — **ini USULAN SKENARIO, bukan hasil pengujian yang sudah dilakukan**; "Hasil yang diharapkan" diambil dari perilaku kode, bukan dari klaim dokumen.

| # | Skenario | Langkah | Hasil yang diharapkan menurut kode | Sumber kode |
|---|---|---|---|---|
| 1 | Login akun parent normal | `/login`, masukkan email+password terverifikasi | Go `/dashboard` | login_screen.dart:98-101 |
| 2 | Login akun admin | sama | Go `/admin` | login_screen.dart:98-99 |
| 3 | Login akun belum verifikasi | `/login` | Dialog 'Email Belum Diverifikasi', **tidak** masuk dashboard | login_screen.dart:82-88 |
| 4 | Login saat Firestore error/timeout | putuskan koneksi saat `getCurrentUserRole` | **Go `/dashboard` meski user sebenarnya admin** (fallback `'parent'` pada timeout 8 s, dan `catch` → dashboard) | login_screen.dart:91-94, 112 |
| 5 | Parent membuka `/admin` langsung | navigasi manual/deep link ke `/admin` | Tab admin sempat ter-render, lalu diarahkan ke `/dashboard` | admin_dashboard_screen.dart:28-50 |
| 6 | Update `role` lewat API klien | coba ubah field `role` dokumen sendiri | **Ditolak Firestore** (aturan melarang key `role` berubah) | firestore.rules:32-34 |
| 7 | Registrasi dengan HP non-standar (mis. `628123…`) | submit | Lolos validasi layar (`length ≥ 10`) lalu **ditolak repository** (`^08\d{8,12}$`) | register_screen.dart:114; auth_repository_impl.dart:44, 294 |
| 8 | Registrasi password lemah tapi ≥8 karakter | mis. `password123` | Ditolak bila nilai ada di blocklist ±60 entri; **diterima bila bukan blocklist** (tidak ada syarat huruf besar/angka/simbol) | app_exception.dart:139-225 |
| 9 | Ganti password memakai password lama yang sama | `/change-password` | **Diterima** (tidak ada cek "berbeda dari lama") | change_password_screen.dart:41-83 |
| 10 | Ubah email dengan konfirmasi berbeda | `/change-email`, isi konfirmasi ≠ email baru | **Lolos validasi** (validator membandingkan field dengan dirinya sendiri) | change_email_screen.dart:306-324 |
| 11 | Cek email tersimpan setelah ubah email | ubah email sukses → periksa dokumen `users/{uid}` | Field `email` Firestore **tetap lama** | auth_repository_impl.dart:65 (tidak ada pembaruan) |
| 12 | Login akun Google lalu coba ganti password | akun Google → `/change-password` | **Gagal** (reauth kredensial email tidak tersedia untuk akun Google); UI tidak menyembunyikan menu | auth_repository_impl.dart:141-165; akun_card.dart:24; profile_screen.dart:154-155 |
| 13 | Input BB ekstrem | `/growth-input`, BB = 0 atau 999 | **Tersimpan**; hanya label referensi yang berubah, tidak ada penolakan | growth_input_screen.dart:120-134 (tidak ada batas nilai) |
| 14 | Input BB dengan angka desimal aneh | ketik `.5`, `1.2.3` | `1.2.3` ditolak formatter/`double.tryParse` → 'Format angka tidak valid'; `.5` diterima sebagai 0.5 | growth_input_screen.dart:129-134, 1435-1438 |
| 15 | Z-Score anak usia non-integer | rekaman pada usia di antara 2 baris referensi | Nilai dihitung lewat interpolasi linier | zscore_calculator.dart:271-278 |
| 16 | Status gizi "Gizi Lebih" vs chart | rekaman z=+2.5 | Data disimpan `over`; warna/label chart dari fungsi lokal yang bisa berbeda dengan `interpretWeightForHeight` | growth_repository_impl.dart:592-607; growth_chart_screen.dart:1105-1120 |
| 17 | Edit rekaman lama saat offline | matikan internet, edit BB dari riwayat | **Layar menampilkan sukses** karena `updateRecord` selalu `return true`; perubahan masuk cache + antrean | growth_repository_impl.dart:155-252 |
| 18 | Sync gagal berulang | input offline, aktifkan internet dengan Firestore error | Operasi di-retry sampai 3× lalu **dihapus diam-diam** dari antrean | sync_engine.dart:16, 52-72 |
| 19 | KPSP anak <6 bln | buka `/kpsp` untuk anak 3 bln | Soal kelompok **6 bulan** dipakai (fallback) | kpsp_engine.dart:147-148 |
| 20 | KPSP anak >24 bln | buka `/kpsp` untuk anak 30 bln | Soal kelompok **24 bulan** dipakai (tidak ada kuesioner >24) | kpsp_engine.dart:133-152 |
| 21 | Skor KPSP batas | jawab 9 YA | Interpretasi `appropriate` | kpsp_result_model.dart:68-72 |
| 22 | Skor KPSP 7 | jawab 7 YA | `doubtful` | kpsp_result_model.dart:68-72 |
| 23 | Skor KPSP 6 | jawab 6 YA | `deviation` | kpsp_result_model.dart:68-72 |
| 24 | MPASI untuk anak 25 bln | buka `/age-specific-mpasi` | Layar 'Fitur Sedang Dikembangkan' | app_router.dart:380-390 |
| 25 | Dashboard anak 25 bln | `/dashboard/child/:id` usia 25 bln | Banner 'VERSI BETA' menggantikan bagian tertentu | child_dashboard_screen.dart:210, 219-228 |
| 26 | Ekspor PDF dengan filter aktif | filter status 'Stunted' di tab Data, lalu ekspor di tab Laporan | File PDF berisi **seluruh** data (filter diabaikan) | admin_dashboard_report_tab.dart:24-26 |
| 27 | Ekspor di build web | buka versi web, klik ekspor | **Gagal** (`dart:io` tidak tersedia di web) | admin_dashboard_report_tab.dart:1 |
| 28 | Paginasi server admin | bandingkan jumlah dokumen vs baris tabel | Seluruh collectionGroup ditarik tiap panggilan; `hasMore` selalu false | admin_repository_impl.dart:79-89 |
| 29 | Filter wilayah admin | klik filter wilayah | Bottom sheet tanpa dropdown; 'Terapkan Filter' tidak mengubah data | admin_dashboard_data_tab.dart:1158-1274 |
| 30 | Field kota di tabel admin | periksa kolom lokasi baris anak | **Kosong/null** (query membaca `'city'`, kode anak menulis `'birth_city'`) | admin_repository_impl.dart:739; child_model.dart:93 |
| 31 | Faskes kecamatan lain | login akun dengan `district` = 'Bandung' | Layar 'SEGERA HADIR' | nearby_faskes_screen.dart:168-192 |
| 32 | Notifikasi saat input BB kurang | simpan rekaman status `under` | Notifikasi lokal id 9002 terkirim | growth_provider.dart:194-229 |
| 33 | Izin notifikasi ditolak permanen | tolak 2× lalu buka dashboard | Banner menampilkan tombol yang membuka pengaturan aplikasi | notification_service.dart:224-240; notification_permission_banner.dart:62-77 |
| 34 | Halaman notifikasi kosong | buka `/notifications` tanpa riwayat | Empty state + semua item otomatis ditandai dibaca saat load | notification_screen.dart:75-95 |
| 35 | Klik kartu notifikasi | kartu dengan `onTap: () {}` | **Tidak ada reaksi** | notification_screen.dart:276 |
| 36 | Hapus akun dari UI | cari menu 'Hapus Akun' di Profil | **Tidak bisa ditekan** (baris tanpa `onTap`) | akun_card.dart:36-44 |
| 37 | Force update | set Remote Config `min_version_android` > `package_info` version | Splash memblokir, tampil layar 'Pembaruan Wajib!' | splash_screen.dart:65-75; app_version_service.dart:41-51 |
| 38 | Remote Config error | putuskan internet saat startup | Status dianggap `upToDate`; engine init gagal dalam `catch (_) {}` dan aplikasi lanjut | app_version_service.dart:34-35; splash_screen.dart:77, 159 |
| 39 | Offline di web | buka versi web tanpa internet | `ConnectivityService` melaporkan online (`kIsWeb` → true), sync berjalan dan gagal | connectivity_service.dart (kIsWeb) |
| 40 | Rate limit | kirim >10 simpan pertumbuhan dalam 1 menit | Request ke-11 → 'Terlalu banyak permintaan. Tunggu sebentar.' | rate_limiter.dart:15-25; growth_repository_impl.dart:46-55 |

#### E.4 Kelebihan yang terbukti dari kode

| Kelebihan | Bukti |
|---|---|
| Perhitungan Z-Score dengan interpolasi linier untuk usia di antara dua baris referensi | [Sumber: lib/core/utils/zscore_calculator.dart — baris 271-278] |
| Klasifikasi status gizi 3 indikator (BB/U, PB/U-TB/U, BB/PB-BB/TB) dengan 12 nilai enum | [Sumber: lib/core/utils/zscore_calculator.dart — baris 114-128, 368-463] |
| Data antropometri WHO/Kemenkes lengkap 0–24 bulan per gender (25 baris × 2 indikator × 2 gender) + kurva BB/PB 131 titik per gender | [Sumber: assets/data.json; assets/bb_per_pb_laki_laki.json; assets/bb_per_pb_perempuan.json] |
| Bank soal KPSP 7 kelompok usia × 10 soal + 70 gambar ilustrasi stimulasi 1:1 dengan soal | [Sumber: assets/data.json key `kpsp`; assets/images/kpsp/ (70 PNG)] |
| Data edukasi bersumber dokumen resmi dengan metadata & ISBN | [Sumber: assets/mpasi_gizi_kia2024.json (ISBN 978-623-301-149-5); assets/resep_mpasi.json (ISBN 978-623-301-396-3)] |
| Arsitektur offline-first nyata: 8 tipe operasi, antrean FIFO persisten, serialisasi `Timestamp`, invalidasi cache terarah | [Sumber: lib/core/sync/sync_queue.dart:7-16, 121-159; lib/core/sync/sync_engine.dart:28-109] |
| Verifikasi koneksi tidak hanya mengandalkan status platform, tetapi DNS + HTTP 204 | [Sumber: lib/core/network/connectivity_service.dart:104-118] |
| Rate limiting sliding-window pada aksi tulis | [Sumber: lib/core/network/rate_limiter.dart:15-25; pemakaian di growth_repository_impl.dart:46-55, kpsp_repository_impl.dart:75-80, onboarding_repository_impl.dart:34] |
| Aturan keamanan Firestore berlapis: owner-only tulis, admin read-only lintas pengguna lewat collectionGroup, larangan mengubah `uid`/`role` | [Sumber: firestore.rules:24-76] |
| Perlindungan mutasi kolom sensitif di sisi klien: `ParentModel.copyWith` tidak menerima `role` | [Sumber: lib/shared/models/parent_model.dart:135-173] |
| Validasi registrasi berlapis ganda (UI 8 cek + regex `^08\d{8,12}$` di repository) | [Sumber: lib/features/auth/presentation/screens/register_screen.dart:91-167; lib/features/auth/data/auth_repository_impl.dart:44, 294] |
| Ganti password wajib re-authentication; hapus data anak berurutan sebelum hapus akun | [Sumber: lib/features/auth/data/auth_repository_impl.dart:141-165; lib/features/auth/presentation/providers/auth_provider.dart:234-250] |
| Alur perubahan email lengkap termasuk penyelesaian tertunda dan pembatalan (revert) | [Sumber: lib/core/router/app_router.dart:66-78; lib/features/profile/presentation/screens/{verify_email_change,verify_pending_email,revert_email_change}_screen.dart] |
| Bahasa Indonesia menyeluruh (locale, date formatting `id_ID`, pesan error berbahasa Indonesia) | [Sumber: lib/main.dart:26, 76-85; lib/core/utils/date_utils.dart:28-38; lib/core/errors/app_exception.dart] |
| 3 channel notifikasi + 5 jenis penjadwalan otomatis + dedup riwayat | [Sumber: lib/core/notifications/notification_service.dart:74-96, 318-528, 588-634] |
| Remote Config 11 kunci dengan nilai default aman dan fetch interval 1 jam | [Sumber: lib/core/remote_config/remote_config_service.dart:9-35, 54-64] |
| Cache TTL seragam + skeleton/shimmer di layar berat | [Sumber: lib/core/cache/cache_keys.dart:36-40; lib/shared/widgets/skeleton_loader.dart; pemakaian di growth_chart_screen.dart:145-159] |
| Ekspor PDF (A4 landscape, 8 kolom, footer) dan XLSX dengan ringkasan agregat | [Sumber: lib/features/admin/data/admin_repository_impl.dart:214-354, 373-534] |
| 121 unit test tertulis untuk 4 komponen perhitungan/infra inti, dan **120 lulus** | [Sumber: test/core/**; eksekusi `flutter test`] |
| Dashboard admin dengan 3 grafik distribusi dan agregasi sisi klien | [Sumber: lib/features/admin/presentation/widgets/charts/*; lib/features/admin/data/admin_repository_impl.dart:24-63] |

#### E.5 Kekurangan / keterbatasan yang terbukti

**Kategori 1 — Keamanan & kontrol akses**
1. **Tidak ada guard role di router.** `/admin` dan `/admin/child/:childId` dapat dibuka user `parent`; penolakan terjadi setelah tab dibangun (data sempat di-fetch & ter-render). [Sumber: lib/core/router/app_router.dart:60-95 (hanya cek login/verified), 283-295; lib/features/admin/presentation/screens/admin_dashboard_screen.dart:28-50]
2. **Role admin dibaca dari dokumen Firestore, bukan custom claims**, sehingga keputusan otorisasi bergantung pada satu field yang bisa berubah-ubah latensi. [Sumber: firestore.rules:17-21]
3. **Kegagalan infrastruktur diperlakukan sebagai "parent"**: `getCurrentUserRole().timeout(..., onTimeout: () => 'parent')` (login) dan `catch (_) { context.go(Routes.dashboard); }`. [Sumber: lib/features/auth/presentation/screens/login_screen.dart:91-94, 112; lib/features/splash/presentation/screens/splash_screen.dart:137-141]
4. **Stack trace ditampilkan ke layar user** bila inisialisasi gagal (`'Terjadi Kesalahan saat inisialisasi:\n$e\n\n$stackTrace'`). [Sumber: lib/main.dart:49-53]
5. **`debugPrint` membocorkan nilai `oobCode`** (token aksi Firebase) ke log. [Sumber: lib/features/profile/presentation/screens/email_verification_screen.dart:90-92]
6. **Hive tidak terenkripsi** — 9 box dibuka polos berisi data anak, profil, token dan antrean. [Sumber: lib/core/cache/hive_cache_service.dart:103-115]
7. **File konfigurasi berisi kredensial publik di-commit:** `android/app/google-services.json` dan duplikatnya `android/app/src/google-services.json` (TRACKED), `lib/core/firebase/firebase_options.dart` dengan field `apiKey` (TRACKED — nilai tidak ditampilkan di sini). Yang benar dikecualikan: `android/key.properties` dan `android/app/upload-keystore.jks` (UNTRACKED, tercakup `.gitignore`). [Sumber: `git ls-files --error-unmatch`; .gitignore]
8. **Dokumen pengujian memuat email + password akun uji dalam teks biasa** (tidak dikutip di sini). [Sumber: BLACKBOX_TESTING.md:9-17]
9. **`users/{uid}.email` tidak ikut diperbarui** saat email berubah → data identik basi di Firestore. [Sumber: tidak ada penulisan field `email` selain di `register` — lib/features/auth/data/auth_repository_impl.dart:65]
10. **Tidak ada cek kepemilikan di sisi klien saat membaca via collectionGroup** — bergantung penuh pada aturan admin; kombinasi #1 + aturan read admin membuat data terekspos ke UI sebelum guard jalan. [Sumber: lib/features/admin/data/admin_repository_impl.dart:79-81]

**Kategori 2 — Validasi yang belum ada**
11. **Tidak ada batas bawah/atas nilai BB & TB** pada input pertumbuhan; `0`, `0.1`, `999 kg` diterima. [Sumber: lib/features/growth/presentation/screens/growth_input_screen.dart:120-134]
12. **Tidak ada validasi batas usia** di `ZScoreCalculator` (usia >24 bulan → referensi tak ditemukan → `null` diam-diam). [Sumber: lib/core/utils/zscore_calculator.dart:222-235, 267]
13. **Tidak ada validasi `birthDate` di masa depan / tanggal tidak masuk akal** di util usia; date picker form anak membatasi hanya dari `DateTime(2020)`. [Sumber: lib/core/utils/date_utils.dart:8-16; lib/features/onboarding/presentation/screens/child_form_screen.dart:164-184]
14. **Format email hanya `contains('@') && contains('.')`** (register, reset, ubah email) — tidak ada regex. [Sumber: lib/features/auth/presentation/screens/register_screen.dart:106-107; reset_password_screen.dart:80-81; change_email_screen.dart:318]
15. **Syarat kekuatan password hanya: ≥8 karakter dan bukan blocklist** — tidak ada syarat huruf besar/angka/simbol. [Sumber: lib/core/errors/app_exception.dart:215-225]
16. **Tidak ada cek "password baru ≠ password lama".** [Sumber: lib/features/profile/presentation/screens/change_password_screen.dart:41-83]
17. **Validator konfirmasi email membandingkan field dengan dirinya sendiri** → selalu lolos. [Sumber: lib/features/profile/presentation/screens/change_email_screen.dart:306-324]
18. **Edit profil tidak menegakkan regex nomor HP** (hanya "wajib diisi"), padahal repository menegakkannya → galat muncul telat. [Sumber: lib/features/profile/presentation/screens/edit_profile_screen.dart:570; lib/features/auth/data/auth_repository_impl.dart:44]
19. **Field umur hanya di-`int.tryParse` tanpa batas** (bisa 0 atau negatif disimpan); `edit_profile_screen.dart:437` dan `complete_profile_screen.dart:441`. [Sumber: kedua file tsb.]
20. **Form profil orang tua hanya punya 1 pesan agregat** "Semua field harus diisi" untuk 12 field. [Sumber: lib/features/profile/presentation/screens/complete_profile_screen.dart:414]
21. **Form profil anak hanya punya 1 pesan agregat** "Lengkapi semua data anak terlebih dahulu" tanpa menyebut field. [Sumber: lib/features/onboarding/presentation/screens/child_form_screen.dart:208]
22. **Tidak ada validasi jumlah soal KPSP = 10** dan tidak ada proteksi jawaban ganda. [Sumber: lib/core/utils/kpsp_engine.dart:133-152; lib/features/kpsp/presentation/screens/kpsp_screen.dart:774-782]
23. **`KpspResultModel.fromDoc` me-cast keras `value as bool`** pada `answers` → crash bila data tidak valid. [Sumber: lib/shared/models/kpsp_result_model.dart:112]
24. **`AdminChildEntry.fromJson` me-cast keras 6 field non-null** (`childId`,`childName`,`parentName`,`parentUid`,`ageMonths`,`gender`) → crash bila dokumen kehilangan field. [Sumber: lib/features/admin/domain/admin_models.dart:116-138]

**Kategori 3 — Penanganan error yang belum lengkap / menelan galat**
25. **Galat Firestore saat simpan ditelan dan jatuh ke jalur offline tanpa pemberitahuan** (3 metode): `saveGrowthRecord`, `saveRecord`, `updateRecord` memakai `catch (_) {}`. [Sumber: lib/features/growth/data/growth_repository_impl.dart:69-73, 146-150, 247-251]
26. **`updateRecord` selalu `return true`** meski gagal. [Sumber: lib/features/growth/data/growth_repository_impl.dart:252]
27. **`addChild` dan `updateChild` menelan galat** (`catch (_) {}`) lalu diam-diam offline. [Sumber: lib/features/onboarding/data/onboarding_repository_impl.dart:162-163, 253-254]
28. **`updateFcmToken` menelan galat** (`catch (_) {}`) → token bisa basi tanpa jejak. [Sumber: lib/features/auth/data/auth_repository_impl.dart:283-284]
29. **Operasi sync yang melewati retry 3× dihapus tanpa dead-letter / log / notifikasi** → kehilangan data permanen dan tak terdeteksi. [Sumber: lib/core/sync/sync_engine.dart:16, 52-72]
30. **`_loadWflData` hanya `print` galat, tidak rethrow** → grafik/indikator BB/PB diam-diam tanpa data. [Sumber: lib/core/utils/zscore_calculator.dart:180-183]
31. **Load `assets/data.json` untuk kategori status dibungkus `catch(e){}` kosong.** [Sumber: lib/core/utils/growmon_data_engine.dart:147-151]
32. **`_getWHOValue` memakai `try/catch(e){}` dan mengembalikan `null` diam-diam** (garis referensi grafik). [Sumber: lib/features/growth/presentation/screens/growth_chart_screen.dart:1924-1926]
33. **Inisialisasi splash seluruhnya dalam `catch (_) {}`** → engine gagal tanpa sinyal ke user. [Sumber: lib/features/splash/presentation/screens/splash_screen.dart:77, 159]
34. **Kegagalan parse dokumen mengembalikan nilai default yang menyesatkan:** `interpretation` default `'deviation'`, `ageGroup` default `6`, `gender` default `'L'`, `birthDate` default `DateTime.now()`, `weightKg/heightCm` default `0`. [Sumber: lib/features/kpsp/data/kpsp_repository_impl.dart:224-242; lib/shared/models/child_model.dart:65-69; lib/shared/models/growth_data_model.dart:48-51]
35. **Layar menampilkan "berhasil" padahal terjadi galat:** `_verifyPendingEmail` dan `_revertEmailChange` men-set `_isSuccess = true` di dalam blok `catch`. [Sumber: lib/features/profile/presentation/screens/verify_pending_email_screen.dart:99-109; revert_email_change_screen.dart:114-123]
36. **`edit_child_screen` menampilkan galat mentah ke user** (`'Gagal memperbarui data anak: $e'`); `edit_profile_screen` membuang objek `e` dan menampilkan pesan generik. [Sumber: lib/features/onboarding/presentation/screens/edit_child_screen.dart:379; lib/features/profile/presentation/screens/edit_profile_screen.dart:466-474]
37. **Admin: `catch (_) {}` pada loop N+1 pengambil profil parent** (baris 105) dan `debugPrint` tanpa rethrow di `getChildrenPage` (baris 186-191); cache admin `catch (e) {}` di 2 tempat. [Sumber: lib/features/admin/data/admin_repository_impl.dart:105, 186-191; lib/features/admin/presentation/providers/admin_provider.dart:205-206, 216-217]
38. **`admin_child_detail_screen`: `try { context.pop(); } catch (_) {}`** saat data anak tidak ditemukan → user bisa terkunci di layar kosong. [Sumber: lib/features/admin/presentation/screens/admin_child_detail_screen.dart:88]
39. **Ekspor: `catch` hanya menampilkan snackbar generik** tanpa membedakan penyebab (termasuk `dart:io` tidak tersedia di web). [Sumber: lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart:46, 73]
40. **`RecommendationRepositoryImpl.getRecommendation` tidak punya try/catch** → galat engine/JSON langsung naik ke UI. [Sumber: lib/features/recommendation/data/recommendation_repository_impl.dart:17-50]

**Kategori 4 — Inkonsistensi data / skema**
41. **Nama field `child_id` didefinisikan dua versi:** `AppConstants.fieldChildId = 'child_id'` vs `FirestoreSchema.fChildId = 'id'`; `GrowthDataModel.toMap` menulis `'id'` tetapi `toCacheMap` menulis `'child_id'`. [Sumber: lib/core/constants/app_constants.dart:42; lib/core/firebase/firestore_schema.dart:28; lib/shared/models/growth_data_model.dart:61, 77]
42. **Field token FCM dua nama:** skema `fcm_token` vs yang benar-benar ditulis `fcmToken` + `fcmTokenUpdatedAt`. [Sumber: lib/core/constants/app_constants.dart:28; lib/core/notifications/notification_service.dart:266-271]
43. **Admin membaca field kota `'city'` pada dokumen anak, padahal kode anak hanya menulis `'birth_city'`** → kolom lokasi admin selalu null. [Sumber: lib/features/admin/data/admin_repository_impl.dart:739; lib/shared/models/child_model.dart:93]
44. **`ChildModel.toMap` tidak menulis `id` dan `created_at`** (hanya jalur cache), sedangkan `GrowthDataModel.toMap` menulis `created_at` sebagai `serverTimestamp()`; `ParentModel.toMap` tidak menulis `created_at`/`updated_at` (hanya register yang menulisnya). [Sumber: lib/shared/models/child_model.dart:87-120; lib/shared/models/growth_data_model.dart:71; lib/shared/models/parent_model.dart:107-125; lib/features/auth/data/auth_repository_impl.dart:62-68]
45. **`ParentModel.fromDoc` dan `fromMap` duplikasi logika; `fromMap` tidak mengisi `createdAt`/`updatedAt`.** [Sumber: lib/shared/models/parent_model.dart:57-102]
46. **Field `'deleted'` dibaca dan difilter tetapi tidak pernah ditulis** → soft delete tidak berfungsi. [Sumber: lib/features/auth/presentation/providers/auth_provider.dart:52; lib/features/onboarding/data/onboarding_repository_impl.dart:398-407]
47. **`deleteChild` adalah hard delete** sementara komentar menyatakan soft delete → riwayat anak hilang permanen tanpa cascade batch. [Sumber: lib/features/onboarding/presentation/providers/onboarding_provider.dart:114; lib/features/onboarding/data/onboarding_repository_impl.dart:343-365]
48. **Penghapusan akun memakai `.delete()` sekuensial, bukan `WriteBatch`/`transaction`** → bisa meninggalkan data yatim bila gagal di tengah. [Sumber: lib/features/auth/presentation/providers/auth_provider.dart:234-250]
49. **Duplikasi ambang klasifikasi Z-Score di 4 tempat** (calculator, chart, result screen, growmon engine) dan ambang KPSP di 2 tempat literal sementara konstanta resminya tak dibaca. [Sumber: lib/core/utils/zscore_calculator.dart:368-463; lib/features/growth/presentation/screens/growth_chart_screen.dart:1081-1120; lib/features/result/presentation/screens/result_screen.dart:949-1069; lib/core/utils/growmon_data_engine.dart:104-137; lib/features/kpsp/presentation/screens/kpsp_screen.dart:89-95; lib/core/constants/app_constants.dart:102-103]
50. **Daftar imunisasi tidak sinkron:** `admin_child_detail_screen` memuat `VaccineInfo('DPT 4', [18], …)` yang **tidak ada** di `AppConstants.immunizationList` (BCG, DPT 1-3, Polio 1-4, Campak) → status DPT 4 tak akan pernah terbaca; `child_form_screen` juga menduplikasi daftar lokal. [Sumber: lib/features/admin/presentation/screens/admin_child_detail_screen.dart:48-58; lib/core/constants/app_constants.dart:70-80; lib/features/onboarding/presentation/screens/child_form_screen.dart:48-58]
51. **Rumus Z-Score memakai jarak 1SD asimetris sebagai penyebut**, bukan SD tabel referensi. [Sumber: lib/core/utils/zscore_calculator.dart:280-300]
52. **`ageMonths` repository dihitung `hari/30`** (bukan kalender) sementara util `AppDateUtils.calculateAgeMonths` memakai selisih bulan kalender → dua definisi usia. [Sumber: lib/features/growth/data/growth_repository_impl.dart:195; lib/core/utils/date_utils.dart:8-16]
53. **`normalRangeProvider` (auth) adalah stub** yang mengembalikan argumennya sendiri, duplikat nama dengan provider growth yang asli. [Sumber: lib/features/auth/presentation/providers/auth_provider.dart:392-400; lib/features/growth/presentation/providers/growth_provider.dart:36]
54. **`profile_provider.dart` mendeklarasikan `currentUserProvider` bertipe `Provider<User?>`** yang menabrak nama `currentUserProvider` di auth (`FutureProvider<ParentModel?>`) — slice itu tidak dipakai, tapi bentrokannya nyata. [Sumber: lib/features/profile/presentation/providers/profile_provider.dart:10; lib/features/auth/presentation/providers/auth_provider.dart:26]

**Kategori 5 — Kinerja & skalabilitas**
55. **`getChildrenPage` menarik SELURUH collectionGroup `children`** tanpa `limit`/cursor, ditambah loop N+1 pengambil dokumen parent, lalu memfilter & mempaginasi di memori. [Sumber: lib/features/admin/data/admin_repository_impl.dart:79-105, 143-182]
56. **`getAllCities` memindai seluruh koleksi `users`.** [Sumber: lib/features/admin/data/admin_repository_impl.dart:198-210]
57. **`lazyLoadHealthData` melakukan 1 query per entri anak.** [Sumber: lib/features/admin/presentation/providers/admin_provider.dart:110-143]
58. **Update gender anak memicu hitung ulang Z-Score SEMUA growth record anak.** [Sumber: lib/features/onboarding/data/onboarding_repository_impl.dart:204-246]
59. **Rate limiter in-memory** (tidak persisten) → reset tiap aplikasi restart. [Sumber: lib/core/network/rate_limiter.dart:8]
60. **Deteksi koneksi di web selalu `true`** → antrian sync dipicu tanpa internet nyata. [Sumber: lib/core/network/connectivity_service.dart (cabang `kIsWeb`)]
61. **`import 'dart:io'` di jalur ekspor** membuat fitur tidak berjalan di build web yang di-deploy. [Sumber: lib/features/admin/presentation/screens/admin_dashboard_report_tab.dart:1]
62. **Artefak build web (`hosting/public`, 159 file) di-commit ke repo** sehingga riwayat git membengkak (±1.191.607 baris ditambahkan / 838.833 dihapus seluruh sejarah). [Sumber: `git log --all --numstat` dijumlahkan]

**Kategori 6 — Artefak/kebersihan repo & konfigurasi**
63. **19 file log JVM crash / replay / flutter crash di root dan `android/`** (`hs_err_pid*.log`, `replay_pid*.log`, `flutter_01.log`) — untracked, ter-ignore oleh `*.log`. [Sumber: hasil `ls`; .gitignore]
64. **`test_cache_box.hive` (0 byte) ter-commit ke repo** — artefak dari `Hive.init('.')` di `cache_service_test.dart:16`. [Sumber: `git ls-files --error-unmatch test_cache_box.hive` = YES]
65. **Dokumen penting tidak masuk riwayat git:** `DESAIN.md`, `BLACKBOX_TESTING.md`, `BLACKBOX_TESTING.html`, `PROFILE-README.md` (UNTRACKED) → tidak dapat dilacak revisinya. [Sumber: `git ls-files --error-unmatch` gagal]
66. **Dua google-services.json ter-commit** (`android/app/` dan `android/app/src/`) → duplikasi konfigurasi. [Sumber: `git ls-files`]
67. **Title web masih `growmon_app` dan `manifest.json` masih "A new Flutter project."** (belum di-rebrand). [Sumber: web/index.html:33; web/manifest.json]
68. **Crashlytics dideklarasikan tetapi di-comment** (baris 11-12) → tidak ada pelaporan crash terpasang. [Sumber: android/app/build.gradle.kts:11-12]
69. **`analysis_options.yaml` hanya memakai `flutter_lints` default**, tanpa aturan custom / tanpa melarang `print`, `catch (_) {}`, dsb. [Sumber: analysis_options.yaml]
70. **Typo pada UI:** `'Mulai pantan tumbuh kembang si kecil'`. [Sumber: lib/features/auth/presentation/screens/register_screen.dart:443]
71. **Asumsi gender pengasuh pada UI:** header profil menampilkan `'Bunda ${fullName}'` hardcoded, dan badge `'Bunda Siaga'` dipasang `const` **tanpa cek `isEmailVerified()`**. [Sumber: lib/features/profile/presentation/widgets/header/sliver_profile_header.dart:74, 82; verified_badge.dart:20-23]
72. **Aset ter-deklarasikan tetapi kosong/tak terpakai:** `assets/illustrations/` (0 file) tetap didaftarkan di pubspec; `assets/icons/youtube.png` dipakai CTA yang disembunyikan; `mocktail` & `flutter_svg` & `in_app_update` & `image_picker` & `firebase_storage` dideklarasikan tanpa import. [Sumber: pubspec.yaml:95-110; grep per paket]
73. **Bekas lingkungan development lain:** `.claude/settings.local.json` memuat path lama `d:\Sistem Informasi\Joki\Project App Kesehatan\growmon_app\…`. [Sumber: .claude/settings.local.json]
74. **`PROFILE-snake.yml` dan `PROFILE-README.md`** adalah berkas profil GitHub pribadi pengembang, bukan dokumen proyek — bila dimasukkan ke laporan harus diberi label yang jelas. [Sumber: PROFILE-README.md:1-40; PROFILE-snake.yml]

**Kategori 7 — Dependensi & versi (fakta dari `pubspec.lock`)**
75. Constraint `sdk: ^3.7.2` di `pubspec.yaml:9` **berbeda** dari requirement hasil resolusi di `pubspec.lock` (`dart >=3.10.3`, `flutter >=3.38.4`) dan README menyebut "Flutter SDK 3.7+ dan Dart SDK 3.7.2+" → angka di README tidak mencerminkan versi minimum riil hasil lock. [Sumber: pubspec.yaml:9; pubspec.lock blok `sdks`; README.md:49]
76. `hive_generator` dipakai sebagai dev dependency tetapi tidak ada satu pun file `.g.dart` → generator tidak menghasilkan adapter yang digunakan. [Sumber: pubspec.yaml:79; `find lib -name '*.g.dart'` = 0]
77. `firebase_storage` dideklarasikan tetapi tidak ada aturan Storage di `firestore.rules` dan tidak ada blok `storage` di `firebase.json`. [Sumber: pubspec.yaml:41; firebase.json; firestore.rules]
78. Versi yang dipakai adalah versi minor/patch hasil resolusi lock (mis. `pdf 3.12.0`, `go_router 15.1.3`, `cloud_firestore 5.6.12`), bukan angka constraint di pubspec (`^3.11.1`, `^15.1.2`, `^5.6.6`) — **TURUNAN DARI KODE:** tidak ada `pubspec_overrides`/pin, jadi build memakai lock. [Sumber: pubspec.yaml vs pubspec.lock]
79. Tooling CI tidak ada di HEAD: workflow `integration_tests.yml` dihapus pada commit `9eb1de0` (2026-06-30); folder `.github/` tidak ada → **tidak ada pipeline pengujian otomatis terpasang saat ini.** [Sumber: `git log --numstat` commit 9eb1de0; `ls .github`]

#### E.6 Revisi dari klien
**TIDAK DITEMUKAN DI PROYEK — HARUS DIISI OLEH PEMILIK PROYEK.**
Bukti penelusuran: `git log --all --pretty='%s%n%b' | grep -iE "revisi|client|klien|catatan|feedback|review"` → **0 hasil**. Tidak ada issue tracker, tidak ada dokumen BAP/ berita acara, tidak ada lampiran revisi. Yang ada hanya judul commit iteratif berbahasa Indonesia tanpa penyebut pihak pemberi perintah, misalnya "Penyesuaian akhir" (2 commit, 2026-06-30), "penyesuaian UI/UX dan tambah tips" (2026-05-30), "konsolidasi warna" (2026-06-04), "penyesuaian ui dan tambah about screen" (2026-06-01), "fix bug zscore saat edit data" (2026-05-31), "fixbug zscore female" (2026-05-29). [Sumber: `git log` lengkap di Bagian A]

---

### F. BAHAN KESIMPULAN DAN SARAN

#### F.1 Ringkasan faktual fitur yang selesai (bukti ringkas)
1. Autentikasi email + Google + verifikasi + reset + ganti password/email + revert — selesai di kode: 24 metode repository & 8 layar. [Sumber: lib/features/auth/data/auth_repository_impl.dart:30-497; app_router.dart:97-224]
2. Manajemen anak (tambah/edit/hapus) + profil sosiodemografi orang tua bertahap — 5 file / 3.300 baris. [Sumber: lib/features/onboarding/**]
3. Input & riwayat & grafik pertumbuhan dengan Z-Score 3 indikator — 6 file / 4.824 baris. [Sumber: lib/features/growth/**]
4. Skrining KPSP 7 kelompok usia × 10 soal + hasil + intervensi — 6 file / 1.730 baris. [Sumber: lib/features/kpsp/**]
5. Rekomendasi gizi & stimulasi tercache — 3 file / 111 baris + engine 169 baris. [Sumber: lib/features/recommendation/**, lib/core/utils/recommendation_engine.dart]
6. Ringkasan hasil konsolidatif — 1 file / 1.621 baris. [Sumber: lib/features/result/presentation/screens/result_screen.dart]
7. Konten edukasi MPASI/Gizi (4 kelompok usia, 24 resep, suplemen) — 4 layar + 2 engine. [Sumber: lib/features/dashboard/presentation/screens/{mpasi_guide,age_specific_mpasi,age_specific_nutrition,balanced_nutrition_menu}_screen.dart]
8. Notifikasi 3 channel + 5 jenis penjadwalan + inbox — notification_service.dart 655+ baris. [Sumber: lib/core/notifications/notification_service.dart]
9. Offline-first dengan antrean 8 tipe operasi & retry — 2 file. [Sumber: lib/core/sync/**]
10. Dashboard admin 3 tab + 3 grafik + ekspor PDF/XLSX — 23 file / 6.617 baris. [Sumber: lib/features/admin/**]
11. Deploy aktif di 2 target: Android (applicationId `com.growmon.app`, minSdk 24) dan Web (Firebase Hosting `growmon-app`, 159 file artefak). [Sumber: android/app/build.gradle.kts:16-36; firebase.json:7; hosting/public]
12. Unit test 5 file / 1.306 baris, 121 test, 120 lulus pada eksekusi nyata. [Sumber: test/core/**; output `flutter test`]

#### F.2 Kekurangan paling berdampak (diurutkan dari data E.5)
1. **Tidak ada guard role di router** → halaman admin terbuka bagi user biasa dan data sempat dirender (E.5 #1, #2, #10).
2. **Kesalahan jaringan disamarkan sebagai "parent"** → admin bisa terdorong ke dashboard parent (E.5 #3) dan **galat simpan ditelan** lalu dianggap offline (E.5 #25, #26) → pengguna tidak tahu datanya belum terkirim.
3. **Data hilang diam-diam setelah 3× retry tanpa log/dead-letter** (E.5 #29).
4. **Ekspor admin mengabaikan filter + `dart:io` → tidak berfungsi di web** (E.5 #61; admin_dashboard_report_tab.dart:24-26).
5. **Skalabilitas dashboard admin: full-scan collectionGroup + N+1 query** (E.5 #55-57).
6. **Field kunci tidak konsisten (`'city'` vs `'birth_city'`, `fcm_token` vs `fcmToken`, `'id'` vs `'child_id'`)** → kolom lokasi admin selalu kosong dan token FCM ganda (E.5 #41-43).
7. **Form profil anak pertama tidak menyimpan imunisasi/jenis persalinan/foto** (E.5 / Alur 3 #7) padahal form mengumpulkannya.
8. **Fitur yang dijanjikan nama/klaimnya belum ada di kode:** unggah foto anak, faskes "terdekat" berbasis GPS/jarak, catatan intervensi nakes, ekspor laporan untuk orang tua (E.5 + B.3).
9. **Ambang medis diduplikasi 4× dan penyebut Z-Score bukan SD tabel** → risiko salah label status gizi saat salah satu salinan berubah (E.5 #49, #51).
10. **Hive tanpa enkripsi + stack trace & `oobCode` di log + kredensial uji di dokumen** → kerahasiaan data anak (E.5 #5, #6, #8).
11. **1 test gagal dan tidak ada CI/test UI** → tidak ada jaring pengaman regresi (E.5 #79, E.3).
12. **iOS tidak dikonfigurasi Firebase** → klaim dukungan iOS tidak dapat dipenuhi (B.3).

#### F.3 Saran perbaikan (satu saran per kekurangan) — **SARAN TURUNAN DARI KEKURANGAN YANG TERBUKTI**, bukan rencana proyek
| # | Untuk kekurangan | Saran (turunan) | Titik masuk kode |
|---|---|---|---|
| 1 | Guard role absen di router | Tambahkan pengecekan `role` (atau `refreshListenable` + redirect) pada rute `/admin*`, dan pindahkan `_checkUserData` menjadi `redirect` sebelum widget dibangun | app_router.dart:60-95; admin_dashboard_screen.dart:28-50 |
| 2 | Galat ditelan / dianggap parent | Jangan pakai `catch (_) {}`; bedakan `FirebaseException` jaringan vs otorisasi, laporkan ke user, dan jangan fallback role pada `catch` | growth_repository_impl.dart:69-73,146-150,247-251; login_screen.dart:112; splash_screen.dart:137-141 |
| 3 | Data hilang setelah 3 retry | Pertahankan operasi pada status `failed` di box terpisah + tampilkan badge "gagal sinkron" + retry manual | sync_engine.dart:16,52-72 |
| 4 | Ekspor mengabaikan filter & mati di web | Implementasikan `_applyClientFilters` memakai state filter, dan ganti `dart:io` dengan `share_plus`/`universal_html` atau path web | admin_dashboard_report_tab.dart:1,24-26 |
| 5 | Full-scan collectionGroup | Gunakan `limit` + `startAfterDocument` (cursor asli) dan agregasi statistik lewat indeks/counters, hapus N+1 dengan `getAllByIds`/batch | admin_repository_impl.dart:79-105; admin_provider.dart:110-143 |
| 6 | Field tidak konsisten | Tetapkan satu sumber konstanta (hapus duplikasi `AppConstants.field*`), betulkan `city`→`birth_city`, samakan `fcm_token` | firestore_schema.dart:28; app_constants.dart:42; growth_data_model.dart:61,77; notification_service.dart:266-271 |
| 7 | Field form anak tidak tersimpan | Sertakan `immunizations`, `deliveryType`, `deliveryTypeOther`, `photoUrl` saat membangun `ChildModel` | child_form_screen.dart:218-231 |
| 8 | Fitur yang dijanjikan belum ada | (a) pasang `image_picker`+`firebase_storage` atau ubah klaim; (b) pasang `geolocator` + hitung jarak atau ganti nama menu; (c) tambah koleksi/field `intervention_notes` + UI tulis untuk nakes; (d) tambah jalur ekspor untuk orang tua | nearby_faskes_screen.dart:14-70; child_form_screen.dart; admin_child_detail_screen.dart |
| 9 | Ambang dobel & penyebut SD | Pusatkan klasifikasi pada satu fungsi (hapus implementasi lokal chart/result/engine) dan tinjau penggunaan `median`/`minus1SD`/`plus1SD` vs SD tabel referensi | zscore_calculator.dart:280-300,368-463; growth_chart_screen.dart:1081-1120; result_screen.dart:949-1069; growmon_data_engine.dart:104-137 |
| 10 | Kerahasiaan | Enkripsi box (`HiveAesCipher`) atau pindahkan data sensitif ke `flutter_secure_storage`; hapus `debugPrint` oobCode; ganti layar error produksi; pindahkan akun uji dari dokumen ke lingkungan test | hive_cache_service.dart:103-115; email_verification_screen.dart:90-92; main.dart:49-53 |
| 11 | Test gagal & tanpa CI | Perbaiki `interpretHeightForAge`/enum `tallStature` agar sesuai ekspektasi (atau perbarui test secara sadar), pulihkan pipeline test otomatis, tambah widget test untuk layar inti | zscore_calculator.dart:397-422; test/core/utils/zscore_calculator_test.dart:451; riwayat workflow `integration_tests.yml` |
| 12 | iOS belum dikonfigurasi | Jalankan `flutterfire configure` untuk iOS dan samakan bundle id (`com.example.growmonApp` → `com.growmon.app`) | firebase_options.dart:13-16; ios/Runner.xcodeproj/project.pbxproj:375 |
| 13 | Rekap nilai/versi & branding | Samakan `version` pubspec, `AppConstants.appVersion`, teks About (gunakan `currentAppVersionProvider` yang sudah ada), dan rebrand `web/index.html` + `manifest.json` | pubspec.yaml:6; app_constants.dart:6; about_app_screen.dart:103; web/index.html:33; web/manifest.json |
| 14 | Kebersihan repo | Keluarkan `test_cache_box.hive` & `hosting/public` dari tracking (pakai artifact/CI), tambahkan aturan lint yang melarang `print`/`catch (_) {}` | test/core/cache/cache_service_test.dart:16; analysis_options.yaml |

### G. INVENTARIS FILE PENTING

#### G.0 Metode penghitungan yang dipakai untuk bagian ini

| Yang dihitung | Perintah yang dijalankan | Hasil |
|---|---|---|
| Jumlah file Dart di `lib/` | `find lib -name '*.dart' \| wc -l` | 184 |
| Jumlah file Dart di `test/` | `find test -name '*.dart' \| wc -l` | 5 |
| Baris kode `lib/` | `find lib -name '*.dart' -exec cat {} + \| wc -l` | 53.490 |
| Baris kode `test/` | `find test -name '*.dart' -exec cat {} + \| wc -l` | 1.306 |
| Jumlah file `*_screen.dart` | `find lib -name '*_screen.dart' \| wc -l` | 34 |
| Jumlah file `*provider*.dart` | `find lib -name '*provider*.dart' \| wc -l` | 9 |
| Jumlah `GoRoute(` di app_router | `grep -c "GoRoute(" lib/core/router/app_router.dart` | 35 |
| File ter-track git di root (non-`lib`) | `git ls-files` + filter direktori | lihat G.2 |
| File ter-track di `hosting/public` | `git ls-files hosting/public \| wc -l` | 159 |

Angka "baris" di kolom terakhir semua tabel di bawah berasal dari `wc -l <file>`.

[Sumber: perintah di atas dijalankan pada working tree `D:\project\Growmon-app` branch `main`]

---

#### G.1 Entry point & bootstrap

| File | Baris | Peran (terbaca dari kode) |
|---|---|---|
| `lib/main.dart` | 89 | `main()` → `WidgetsFlutterBinding.ensureInitialized()`, `configureUrl()`, `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`, `FirebaseAuth.instance.setLanguageCode('id')`, `Hive.initFlutter()`, `HiveCacheService.initBoxes()`, `tz_data.initializeTimeZones()`, pemasangan `NotificationService.onNotificationTapped`, `runApp(ProviderScope(child: GrowmonApp()))`; kelas `GrowmonApp` = `MaterialApp.router` (theme `AppTheme.lightTheme`, `routerConfig: appRouter`, locale `id_ID`, 3 delegate Global*). Seluruh `main()` dibungkus `try/catch` yang pada branch error menampilkan `$e` + `$stackTrace` ke layar. [Sumber: lib/main.dart — `main()`, `GrowmonApp.build`] |
| `lib/core/router/url_strategy_noop.dart` | 2 | `configureUrl()` versi non-web (stub) [Sumber: lib/main.dart — import kondisional `if (dart.library.js_util)`] |
| `lib/core/router/url_strategy_web.dart` | 5 | `configureUrl()` versi web [Sumber: lib/main.dart — import kondisional] |

---

#### G.2 Berkas konfigurasi, infrastruktur, dan dokumen

Status "TRACKED" = tercatat di git (`git ls-files`); "UNTRACKED" = hanya ada di working tree (`git status --porcelain` menampilkan `??`).

| File | Status | Isi singkat yang terverifikasi |
|---|---|---|
| `pubspec.yaml` | TRACKED | `name: growmon_app`, `version: 1.0.0+4`, `environment.sdk: ^3.7.2`, daftar dependencies, blok `flutter: assets:` (15 entri) dan `fonts:` keluarga `PlusJakartaSans` (14 file .ttf) [Sumber: pubspec.yaml — `version`, `environment`, `flutter.assets`, `flutter.fonts`] |
| `pubspec.lock` | TRACKED | Versi paket hasil resolve yang sebenarnya dipakai build (dipakai di §C untuk angka presisi) [Sumber: pubspec.lock — seluruh entri `dependency`] |
| `analysis_options.yaml` | TRACKED | Config lint (turunan `flutter_lints`) [Sumber: analysis_options.yaml] |
| `firebase.json` | TRACKED | Konfigurasi Hosting: `public: hosting/public`, 5 buah `rewrites`, `ignore` [Sumber: firebase.json — blok `hosting`] |
| `.firebaserc` | TRACKED | `projects.default = "growmon-app"` [Sumber: .firebaserc — baris 3] |
| `firestore.rules` | TRACKED | `rules_version = '2'`; 5 blok `match`; fungsi `isAuthenticated()`, `isOwner(uid)`, `isAdmin()` [Sumber: firestore.rules — fungsi dan blok match] |
| `firestore.indexes.json` | TRACKED | Deklarasi indeks Firestore [Sumber: firestore.indexes.json] |
| `android/key.properties` | **ADA tapi TIDAK ter-track** (keluar dari `git ls-files`) | Berkas konfigurasi tanda tangan Android. **Nilai di dalamnya tidak ditampilkan** sesuai aturan; hanya nama/jenis yang dicatat: berisi variabel properti keystore (password/alias/store) — nilainya tidak dibaca dan tidak ditulis di dossier ini. [Sumber: `ls android/key.properties`, `git ls-files android/key.properties` kosong] |
| `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/` | TRACKED | Runner platform. `web/` berisi `index.html`, `manifest.json`, `auth-action.html`, `favicon.png`, `icons/` [Sumber: `ls web`] |
| `email-templates/reset-password.html`, `email-templates/verify-email.html` | TRACKED | Template email Firebase Auth [Sumber: `ls email-templates`] |
| `README.md` | TRACKED | Dokumen pengantar proyek berbahasa Indonesia [Sumber: README.md] |
| `DESAIN.md` | **UNTRACKED** | 4 diagram mermaid + design system; **bukan bagian dari history git** [Sumber: `git status --porcelain` → `?? DESAIN.md`] |
| `BLACKBOX_TESTING.md` + `BLACKBOX_TESTING.html` | **UNTRACKED** | 82 skenario pengujian black-box yang melaporkan dirinya sendiri; memuat tabel email & password akun uji → **nilanya tidak dikutip di dossier ini** [Sumber: `?? BLACKBOX_TESTING.md`] |
| `PROFILE-README.md`, `PROFILE-snake.yml` | **UNTRACKED** | README profil GitHub pribadi, **bukan dokumen Growmon** [Sumber: `?? PROFILE-README.md`] |
| `test_cache_box.hive` | TRACKED | Artefak biner sisa `test/core/cache/cache_service_test.dart` yang ikut ter-commit [Sumber: `git ls-files` berisi `test_cache_box.hive`; test/…:16] |
| `.firebase/hosting.*.cache` | TRACKED | Berkas cache CLI Firebase [Sumber: `git ls-files .firebase`] |
| `.claude/settings.local.json`, `.vscode/settings.json`, `.metadata`, `devtools_options.yaml`, `skills-lock.json`, `.gitignore` | TRACKED | Konfigurasi alat bantu/editor; bukan bagian fungsional aplikasi [Sumber: `git ls-files`] |
| `.agents/skills/**` | TRACKED | Pustaka skill (Genkit, Firebase) yang ter-install di repo; bukan kode aplikasi [Sumber: `git ls-files .agents`] |

---

#### G.3 Routing

| File | Baris | Isi |
|---|---|---|
| `lib/core/router/app_router.dart` | 546 | `final appRouter = GoRouter(...)` — `initialLocation: Routes.splash`, fungsi `redirect`, konstanta `_publicRoutes` (12 entri), **35 buah `GoRoute(`**, helper `_fadeTransition(...)` (fade 300 ms / reverse 250 ms, `Curves.easeIn`), kelas privat `_FeatureUnavailableScreen` [Sumber: lib/core/router/app_router.dart — `appRouter`, `_publicRoutes`, `_fadeTransition`, `_FeatureUnavailableScreen`] |
| `lib/core/constants/route_names.dart` | 41 | `class Routes` — 32 konstanta nama rute + 4 builder dinamis (`editChildWithId`, `childDashboard`, `growthHistoryWithId`, `kpspResultWithId`) [Sumber: lib/core/constants/route_names.dart] |

Dua rute dinamis ada di `app_router.dart` tanpa konstanta `Routes`: `'/admin/child/:childId'` dan `'/edit-child/:childId'`, plus dua rute handler tautan Auth: `'/__/auth/action'` dan `'/auth-action'`. [Sumber: lib/core/router/app_router.dart — `GoRoute(path: ...)`]

---

#### G.4 Model dan skema data

| File | Baris | Kelas/enum publik |
|---|---|---|
| `lib/shared/models/child_model.dart` | 154 | `ChildModel` [Sumber: lib/shared/models/child_model.dart] |
| `lib/shared/models/growth_data_model.dart` | 117 | `GrowthDataModel` [Sumber: lib/shared/models/growth_data_model.dart] |
| `lib/shared/models/kpsp_result_model.dart` | 164 | `KpspResultModel` + enum interpretasi (baris 68-72 memuat ambang) [Sumber: lib/shared/models/kpsp_result_model.dart] |
| `lib/shared/models/parent_model.dart` | 174 | `ParentModel` [Sumber: lib/shared/models/parent_model.dart] |
| `lib/features/admin/domain/admin_models.dart` | 322 | Model agregat dashboard admin [Sumber: lib/features/admin/domain/admin_models.dart] |
| `lib/features/growth/data/models/zscore_info.dart` | 35 | Pembungkus hasil Z-Score untuk layer growth [Sumber: lib/features/growth/data/models/zscore_info.dart] |
| `lib/features/dashboard/data/models/faskes_item.dart` | 20 | Item fasilitas kesehatan [Sumber: lib/features/dashboard/data/models/faskes_item.dart] |
| `lib/features/dashboard/data/models/tip.dart` | 204 | Item tip harian [Sumber: lib/features/dashboard/data/models/tip.dart] |
| `lib/features/dashboard/presentation/widgets/models/nutrition_menu.dart` | 57 | Model menu gizi untuk widget [Sumber: …/widgets/models/nutrition_menu.dart] |
| `lib/features/admin/presentation/widgets/models/stat_card_data.dart`, `vaccine_info.dart` | — | Model display admin [Sumber: …/widgets/models/] |
| `lib/core/firebase/firestore_schema.dart` | 65 | `class FirestoreSchema` [Sumber: lib/core/firebase/firestore_schema.dart] |
| `lib/core/constants/app_constants.dart` | 119 | `AppConstants` — nama koleksi/field/enum domain, `kpspAgeGroups`, ambang skor, `pageSize`, `rateLimitMaxRequests` [Sumber: lib/core/constants/app_constants.dart] |
| `lib/core/constants/location_constants.dart` | 82 | Konstanta wilayah [Sumber: lib/core/constants/location_constants.dart] |
| `lib/core/constants/status_reference.dart` | 122 | Tabel acuan status gizi [Sumber: lib/core/constants/status_reference.dart] |
| `lib/core/data/indonesia_locations.dart` | 490 | `class IndonesiaLocations` — data statis wilayah [Sumber: lib/core/data/indonesia_locations.dart] |
| `lib/shared/mocks/mock_data.dart` | 18 | `class MockData` [Sumber: lib/shared/mocks/mock_data.dart] |

---

#### G.5 Layanan inti (`lib/core`, 40 file / 6.123 baris)

| File | Baris | Kelas publik |
|---|---|---|
| `core/auth/social_auth_service.dart` | 75 | `SocialAuthService` |
| `core/cache/cache_keys.dart` | 41 | Kunci cache |
| `core/cache/hive_cache_service.dart` | 122 | `HiveCacheService.initBoxes()` + CRUD box |
| `core/errors/app_exception.dart` | 225 | Kelas-kelas exception |
| `core/errors/failure.dart` | 27 | Abstraksi failure |
| `core/firebase/firebase_options.dart` | 42 | `DefaultFirebaseOptions` (android/ios/web) |
| `core/firebase/firebase_service.dart` | 25 | `FirebaseService` |
| `core/firebase/firestore_schema.dart` | 65 | `FirestoreSchema` |
| `core/location/location_service.dart` | 326 | Layanan lokasi/koordinat |
| `core/network/connectivity_service.dart` | 141 | Deteksi koneksi (DNS + `clients3.google.com/generate_204`) |
| `core/network/rate_limiter.dart` | 60 | Rate limiter window 1 menit / 10 request |
| `core/notifications/notification_service.dart` | 654 | `NotificationService` — 3 kanal Android, `zonedSchedule`, timezone `Asia/Jakarta` |
| `core/remote_config/app_version_service.dart` | 66 | Cek versi minimum / force update |
| `core/remote_config/remote_config_service.dart` | 122 | Fetch Remote Config (interval 1 jam) |
| `core/router/app_router.dart` | 546 | lihat G.3 |
| `core/router/url_strategy_noop.dart` (2) + `url_strategy_web.dart` (5) | 7 | `configureUrl()`: versi non-web berisi fungsi kosong, versi web memanggil `usePathUrlStrategy()` |
| `core/sync/sync_engine.dart` | 133 | `SyncEngine` antrean FIFO, retry 3 |
| `core/sync/sync_queue.dart` | 159 | `SyncOperationType` (8 nilai) + penyimpanan antrean |
| `core/theme/app_colors.dart` | 155 | `AppColors` |
| `core/theme/app_spacing.dart` | 52 | `AppSpacing`, `AppRadius`, `AppShadows` |
| `core/theme/app_theme.dart` | 142 | `AppTheme.lightTheme` |
| `core/theme/app_typography.dart` | 112 | `AppTypography` |
| `core/utils/avatar_utils.dart` | 76 | `AvatarUtils.getChildAvatarPath/getMomAvatarPath` |
| `core/utils/date_utils.dart` | 63 | `AppDateUtils.calculateAgeMonths`, `formatDateLong` |
| `core/utils/growmon_data_engine.dart` | 359 | `GrowmonNutritionEntry`, `GrowmonStimulasiEntry`, `GrowmonStatusGiziGuide` |
| `core/utils/kpsp_engine.dart` | 193 | `KpspQuestion`, `KpspIntervensi`, `KpspEngine` |
| `core/utils/mpasi_data_engine.dart` | 52 | `MpasiDataEngine` |
| `core/utils/platform_storage.dart` | 10 | `abstract class PlatformStorage` |
| `core/utils/platform_storage_stub.dart` | 16 | `PlatformStorageImpl` (non-web) |
| `core/utils/platform_storage_web.dart` | 31 | `PlatformStorageImpl` (web) |
| `core/utils/recommendation_data.dart` | 446 | `RecommendationResult`, `NutritionRecommendationData.getByAge` |
| `core/utils/recommendation_engine.dart` | 169 | `RecommendationEngine.generate`, `_normalizeStatus` |
| `core/utils/string_utils.dart` | 16 | `StringUtils.toTitleCase` |
| `core/utils/zscore_calculator.dart` | 541 | `WhoReferenceRow`, `WflReferenceRow`, `ZScoreResult`, `ZScoreCalculator` |

[Sumber: `wc -l lib/core/**/*.dart`; nama simbol diambil dengan `grep -E "^(class|abstract class|enum) "` pada tiap file]

Widget bersama (`lib/shared/widgets`, 13 file): `AppBottomNav` (+`enum BottomNavTab`), `AppButton` (+`AppButtonVariant`), `AppCard` (+`AppCardVariant`), `AppCheckboxList`, `AppDropdown`, `AppFooter`, `AppPillSelector` (+`PillOption`), `EmptyState`/`ErrorState` (`app_states.dart`), `AppStepper`, `AppTextField`, `showOfflineBlockDialog()` (fungsi bebas di `offline_block_dialog.dart`, `barrierDismissible: false`), `SkeletonBox`/`SkeletonText`/`SkeletonCard`, `StatusChip` (+`ChipStatus`). [Sumber: lib/shared/widgets/*.dart — deklarasi kelas/fungsi]

---

#### G.6 Inventaris per modul fitur

Jumlah file & baris per direktori (`find lib/features/<modul> -name '*.dart'`, `wc -l`):

| Modul | File | Baris | Isi utama |
|---|---|---|---|
| `admin` | 23 | 6.617 | 6 berkas di `presentation/screens/` (2 berakhiran `_screen.dart` + 4 tab), `presentation/widgets/` 12 berkas (6 di antaranya subfolder `charts/`, 2 di `widgets/models/`), `admin_repository.dart` 55 + `admin_repository_impl.dart` 774, `admin_provider.dart` 267, `version_provider.dart` 15, `admin_models.dart` 322 |
| `auth` | 9 | 5.138 | 5 layar, 0 widget, `auth_repository.dart` 84 + `auth_repository_impl.dart` 501, `auth_provider.dart` 400, `notification_provider.dart` 183 |
| `dashboard` | 41 | 14.213 | 9 layar (bukan 10), `presentation/widgets/` 30 berkas (1 di antaranya `widgets/models/nutrition_menu.dart`), `data/models/` 2 berkas (`faskes_item`, `tip`) |
| `growth` | 6 | 4.824 | 2 layar, 0 widget, `growth_repository.dart` 23 + `growth_repository_impl.dart` 662, `growth_provider.dart` 360, `zscore_info.dart` |
| `kpsp` | 6 | 1.730 | 2 layar + 1 widget (`answer_pill.dart`), `kpsp_repository.dart` 26 + `kpsp_repository_impl.dart` 261, `kpsp_provider.dart` 125 |
| `onboarding` | 5 | 3.300 | 2 layar, 0 widget, `onboarding_repository.dart` 33 + `onboarding_repository_impl.dart` 425, `onboarding_provider.dart` 150 |
| `profile` | 30 | 7.205 | 10 layar (bukan 11), 17 widget, `profile_repository.dart` 10 + `profile_repository_impl.dart` 48, `profile_provider.dart` 15 |
| `recommendation` | 3 | 111 | `recommendation_repository.dart` 15 + `recommendation_repository_impl.dart` 52, `recommendation_provider.dart` 44 — **tidak punya `presentation/screens/` maupun `presentation/widgets/` sama sekali** |
| `result` | 1 | 1.621 | hanya `result_screen.dart`, tanpa widget/repository/domain |
| `splash` | 1 | 435 | hanya `splash_screen.dart`, tanpa widget/repository/domain |

[Sumber: `find lib/features/<modul> -name '*.dart' | wc -l`, `wc -l` per file, dan `find lib/features/<modul> -path '*screens*' -name '*_screen.dart' | wc -l` / `find lib/features/<modul> -path '*widgets*' -name '*.dart' | wc -l` untuk kolom layar & widget]

**Fakta:** di `lib/features/dashboard` hanya ada subdirektori `data/models/` dan `presentation/` — tidak ada `domain/` maupun `data/*repository*`, sehingga modul ini mengambil data lewat repository modul lain. [Sumber: `find lib/features/dashboard -type d`; `ls lib/features/dashboard/data` = hanya folder `models/` berisi 2 berkas]

---

#### G.7 Daftar 34 layar + rute + ukuran file

Urutan baris = hasil `wc -l`. Rute = registration di `app_router.dart`.

| # | File layar | Baris | Rute GoRoute |
|---|---|---|---|
| 1 | `splash/presentation/screens/splash_screen.dart` | 435 | `/splash` |
| 2 | `auth/.../welcome_screen.dart` | 630 | `/` |
| 3 | `auth/.../login_screen.dart` | 887 | `/login` |
| 4 | `auth/.../register_screen.dart` | 833 | `/register` |
| 5 | `auth/.../reset_password_screen.dart` | 721 | `/reset-password` |
| 6 | `auth/.../reset_password_confirm_screen.dart` | 899 | `/reset-password/confirm` (membaca `oobCode`) |
| 7 | `onboarding/.../child_form_screen.dart` | 1.416 | `/child-form` |
| 8 | `onboarding/.../edit_child_screen.dart` | 1.276 | `/edit-child/:childId` |
| 9 | `dashboard/.../dashboard_screen.dart` | 712 | `/dashboard` (+ sub-rute `child/:childId`) |
| 10 | `dashboard/.../child_dashboard_screen.dart` | 2.339 | `/dashboard/child/:childId` |
| 11 | `dashboard/.../growth_history_screen.dart` | 516 | `/growth-history/:childId` |
| 12 | `dashboard/.../balanced_nutrition_menu_screen.dart` | 1.197 | `/nutrition-menu` |
| 13 | `dashboard/.../age_specific_nutrition_screen.dart` | 1.084 | `/age-specific-nutrition` |
| 14 | `dashboard/.../mpasi_guide_screen.dart` | 1.715 | `/mpasi-guide` |
| 15 | `dashboard/.../age_specific_mpasi_screen.dart` | 1.858 | `/age-specific-mpasi` |
| 16 | `dashboard/.../nearby_faskes_screen.dart` | 812 | `/nearby-faskes` (butuh `state.extra as ChildModel`) |
| 17 | `dashboard/.../notification_screen.dart` | 395 | `/notifications` |
| 18 | `growth/.../growth_input_screen.dart` | 1.473 | `/growth-input` (`extra` = `recordId`, `existingData`) |
| 19 | `growth/.../growth_chart_screen.dart` | 2.271 | `/growth-chart` |
| 20 | `kpsp/.../kpsp_screen.dart` | 837 | `/kpsp` |
| 21 | `kpsp/.../kpsp_result_screen.dart` | 402 | `/kpsp-result` (`extra` = `childId`, `result`) |
| 22 | `result/.../result_screen.dart` | 1.621 | `/result` |
| 23 | `admin/.../admin_dashboard_screen.dart` | 56 | `/admin` (shell; tab di file terpisah) |
| 24 | `admin/.../admin_dashboard_data_tab.dart` | 1.275 | — (bukan rute, tab) |
| 25 | `admin/.../admin_dashboard_stats_tab.dart` | 44 | — (bukan rute, tab) |
| 26 | `admin/.../admin_dashboard_report_tab.dart` | 181 | — (bukan rute, tab) |
| 27 | `admin/.../admin_dashboard_tab.dart` | 234 | — (bukan rute, tab) |
| 28 | `admin/.../admin_child_detail_screen.dart` | 2.155 | `/admin/child/:childId` (+`parentUid` query) |
| 29 | `profile/.../profile_screen.dart` | 235 | `/profile` |
| 30 | `profile/.../about_app_screen.dart` | 430 | `/about-app` |
| 31 | `profile/.../edit_profile_screen.dart` | 970 | `/edit-profile` |
| 32 | `profile/.../change_password_screen.dart` | 405 | `/change-password` |
| 33 | `profile/.../change_email_screen.dart` | 428 | `/change-email` |
| 34 | `profile/.../email_verification_screen.dart` | 741 | `/verify-email` |
| 35 | `profile/.../verify_email_change_screen.dart` | 658 | **tidak ada GoRoute** untuk `/verify-email-change` |
| 36 | `profile/.../verify_pending_email_screen.dart` | 540 | `/verify-pending-email` + `/__/auth/action` + `/auth-action` |
| 37 | `profile/.../revert_email_change_screen.dart` | 580 | `/revert-email-change` + `/auth-action` mode `recoverEmail` |
| 38 | `profile/.../complete_profile_screen.dart` | 1.198 | `/complete-profile` |
| 39 | (internal) `_FeatureUnavailableScreen` | di `app_router.dart` | pengganti halaman untuk usia ≥24 bulan pada 2 rute |

Catatan: tabel ini punya 39 baris, tetapi hanya **34** yang merupakan file bernama `*_screen.dart` — baris 24–27 adalah berkas tab admin (`*_tab.dart`, bukan `*_screen.dart`) dan baris 39 adalah widget privat di dalam `app_router.dart`. Rinciannya: splash 1 + auth 5 + onboarding 2 + dashboard 9 + growth 2 + kpsp 2 + result 1 + admin 2 + profile 10 = 34. Catatan juga: 4 berkas tab admin (`admin_dashboard_data_tab.dart`, `admin_dashboard_stats_tab.dart`, `admin_dashboard_report_tab.dart`, `admin_dashboard_tab.dart`) berada di folder `presentation/screens/` walaupun bukan layar ber-rute. [Sumber: `find lib -name '*_screen.dart' -exec wc -l {} +`; `find lib -name '*_screen.dart' | wc -l` = 34; `grep -c "GoRoute(" app_router.dart` = 35]

**Fakta rute yatim:** `Routes.verifyEmailChange = '/verify-email-change'` dipakai di `_publicRoutes` dan sebagai target `redirect` mode `verifyEmail`, tetapi tidak ada `GoRoute(path: Routes.verifyEmailChange)`. [Sumber: lib/core/constants/route_names.dart — `verifyEmailChange`; lib/core/router/app_router.dart — `_publicRoutes`, `redirect`, daftar `routes`]

---

#### G.8 Aset

| Aset | Ukuran byte | Dipakai oleh |
|---|---|---|
| `assets/data.json` | 34.008 | Konstanta `AppConstants.assetDataJson = 'assets/data.json'` [Sumber: lib/core/constants/app_constants.dart — `assetDataJson`] |
| `assets/growmondata.json` | 21.221 | Dimuat engine gizi/stimulasi (`GrowmonDataEngine`) [Sumber: pubspec.yaml — `flutter.assets`; lib/core/utils/growmon_data_engine.dart] |
| `assets/bb_per_pb_laki_laki.json` | 20.582 | Tabel referensi Z-Score laki-laki [Sumber: lib/core/utils/zscore_calculator.dart — pemuatan tabel WHO/WFA; pubspec.yaml] |
| `assets/bb_per_pb_perempuan.json` | 20.563 | Tabel referensi perempuan [Sumber: sama] |
| `assets/mpasi_gizi_kia2024.json` | 22.992 | `MpasiDataEngine` (kunci `panduan_mpasi`, `rekomendasi_gizi`, dll.) [Sumber: lib/core/utils/mpasi_data_engine.dart; pubspec.yaml] |
| `assets/resep_mpasi.json` | 75.889 | 24 resep MPASI [Sumber: pubspec.yaml; lib/features/dashboard/.../mpasi_guide_screen.dart] |
| `assets/fonts/` | 14 file `.ttf` | Keluarga `PlusJakartaSans` bobot 200–800 + italic [Sumber: pubspec.yaml — `flutter.fonts`] |
| `assets/images/` | 97 file | Termasuk subfolder `avatar/`, `kpsp/`, `mpasi/{6-8,9-11,12-23}/` [Sumber: pubspec.yaml — `flutter.assets`; `find assets/images -type f \| wc -l` = 97] |
| `assets/icons/` | 2 file | [Sumber: `find assets/icons -type f \| wc -l`] |
| `assets/illustrations/` | 1 file | [Sumber: `find assets/illustrations -type f \| wc -l`] |

---

#### G.9 Berkas test

| File | Baris | Isi terverifikasi |
|---|---|---|
| `test/core/cache/cache_service_test.dart` | 153 | Uji Hive cache; membuat `test_cache_box.hive` di baris 16 [Sumber: test/core/cache/cache_service_test.dart:16] |
| `test/core/network/rate_limiter_test.dart` | 148 | Uji window + kapasitas rate limiter [Sumber: test/core/network/rate_limiter_test.dart] |
| `test/core/utils/kpsp_engine_test.dart` | 206 | Uji skor & ambang KPSP [Sumber: test/core/utils/kpsp_engine_test.dart] |
| `test/core/utils/recommendation_engine_test.dart` | 231 | Uji `RecommendationEngine.generate` [Sumber: test/core/utils/recommendation_engine_test.dart] |
| `test/core/utils/zscore_calculator_test.dart` | 568 | Uji Z-Score; **satu test gagal** di baris 451 (`interpretHeightForAge z = 0 → normal`) [Sumber: test/core/utils/zscore_calculator_test.dart:451; keluaran `flutter test`] |

Total 5 berkas test, 1.306 baris. Tidak ada widget test, integration test, atau golden test di repo. [Sumber: `find test -type f -name '*.dart'`; `ls test`]

---

#### G.10 Artefak web yang ter-commit

`hosting/public/` = **159 file ter-track git**, berisi hasil build Flutter web yang ikut di-commit: `index.html`, `manifest.json`, `auth-action.html`, `main.dart.js`, `flutter.js`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `version.json`, `favicon.png`, `icons/`, `assets/`, `canvaskit/`. [Sumber: `git ls-files hosting/public | wc -l`; `ls hosting/public`]

---

#### G.11 Berkas/deklarasi yang ada tapi tidak terpakai

| Item | Bukti |
|---|---|
| `image_picker` (dep di pubspec) | 0 buah `import 'package:image_picker/'` di `lib/` [Sumber: `grep -r "package:image_picker" lib \| wc -l` = 0; pubspec.yaml — `dependencies`] |
| `firebase_storage` (dep) | 0 import [Sumber: `grep -r "package:firebase_storage" lib \| wc -l` = 0] |
| `flutter_svg` (dep) | 0 import [Sumber: `grep -r "package:flutter_svg" lib \| wc -l` = 0] |
| `in_app_update` (dep) | 0 import [Sumber: `grep -r "package:in_app_update" lib \| wc -l` = 0] |
| `mocktail` (dev dep) | 0 import di `test/` [Sumber: `grep -r "package:mocktail" test \| wc -l` = 0] |
| `lib/features/profile/{domain,data,presentation/providers}` | Tidak ada file lain yang mengimpor `ProfileRepository`/`profile_provider` di luar slice itu sendiri [Sumber: `grep -rn "ProfileRepository" lib`] |
| Codegen | 0 berkas `.g.dart` di `lib/` meski `build_runner`/generator terdaftar [Sumber: `find lib -name '*.g.dart' | wc -l` = 0] |
| `test_cache_box.hive` | Artefak test ter-commit [Sumber: `git ls-files` berisi berkas tersebut] |

### H. DAFTAR HAL YANG TIDAK DITEMUKAN DI PROYEK

Daftar ini adalah rekapitulasi **semua** hal yang diberi label `TIDAK DITEMUKAN DI PROYEK` di bagian A–G, ditambah hasil pemeriksaan negatif yang dijalankan khusus untuk bagian ini. Untuk setiap baris, tidak ada bukti di repo — bukan "mungkin ada di tempat lain".

#### H.1 Konteks bisnis & kelembaban

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 1 | Nama instansi/mitra pengguna aplikasi (puskesmas, dinas, posyandu, kampus) | `grep` di README.md dan `lib/` tidak menemukan nama lembaga sebagai pengguna |
| 2 | Alamat instansi & kota lokasi pengabdian | sama |
| 3 | Nama penanggung jawab akademik / dosen pembimbing / ketua tim resmi | README.md hanya menyebut 3 nama tim peneliti tanpa peran & tanpa dokumen pendukung [Sumber: README.md] |
| 4 | Kontrak / SPK / SKB / skema kerja sama | tidak ada berkas; `ls` root tidak menemukan dokumen kontrak |
| 5 | Nilai kontrak / anggaran / RAB | `TIDAK DITEMUKAN DI PROYEK` |
| 6 | Dokumen hibah (proposal, laporan kemajuan, Luaran) | satu-satunya jejak pembiayaan adalah teks `'Hibah Kemenkes RI © 2026'` di footer [Sumber: lib/shared/widgets/app_footer.dart]; berkas hibah tidak ada |
| 7 | Periode/nomor batch hibah, tanggal MoU | `TIDAK DITEMUKAN DI PROYEK` |
| 8 | Latar belakang masalah lapangan (data stunting, hasil observasi, wawancara) | README.md hanya berisi pernyataan tujuan/fitur, bukan uraian masalah [Sumber: README.md] |
| 9 | Rencana kerja/roadmap ke depan | `plan.md` (518 baris) pernah ada dan **dihapus** pada commit `9eb1de0`; tidak ada versi aktif di working tree [Sumber: `git log --diff-filter=D --name-only`] |
| 10 |Timeline resmi & pembagian kerja formal antar kontributor | hanya dapat disimpulkan dari branch/commit (lihat §B) — bukan dokumen |

#### H.2 Spesifikasi & requirement

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 11 | Dokumen SRS / daftar kebutuhan fungsional & non-fungsional bernomor | `ls` root & `git ls-files` |
| 12 | Use Case diagram | tidak ada berkas/gambar; hanya 4 diagram mermaid di **DESAIN.md yang UNTRACKED** [Sumber: DESAIN.md baris 22-45, 62-118, 173-182, 200-218] |
| 13 | Activity diagram | sama |
| 14 | UI mockup / wireframe / tautan Figma | `grep -i figma` pada README.md, DESAIN.md, .gitignore → kosong |
| 15 | Data dictionary / kamus dokumen bernilai | field ditulis di kode (`app_constants.dart`) tanpa keterangan tipe/satuan |
| 16 | Kriteria penerimaan (acceptance criteria) per fitur | `TIDAK DITEMUKAN DI PROYEK` |
| 17 | Daftar istilah/definisi operasional (mis. ambang Z-Score yang dipakai sebagai kriteria "stunting") | `status_reference.dart` berisi label & rentang tapi tidak ada dokumen definisi operasional |

#### H.3 Alat, versi, dan lingkungan

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 18 | Versi Flutter SDK yang dipakai membangun | `pubspec.yaml` hanya declares `sdk: ^3.7.2`; tidak ada berkas hasil `flutter --version` yang di-commit; `hosting/public/version.json` berisi `{"app_name":"growmon_app","version":"1.0.0","build_number":"2",...}` sehingga artefak web yang ter-commit dibangun dengan **build_number 2**, sementara `pubspec.yaml` kini mendeklarasikan `version: 1.0.0+4` (selisih 2 build) [Sumber: hosting/public/version.json; pubspec.yaml — `version`] |
| 19 | Versi firebase-tools (CLI) | `TIDAK DITEMUKAN DI PROYEK` — hanya ada jejak keberadaan CLI (`firebase.json`, `.firebaserc`, `.firebase/*.cache`) |
| 20 | Versi Android Studio / Xcode / Gradle / JDK | `TIDAK DITEMUKAN DI PROYEK` |
| 21 | Spesifikasi perangkat uji (model, OS, RAM, resolusi layar) | `BLACKBOX_TESTING.md` tidak mencantumkan perangkat uji |
| 22 | Konfigurasi CI/CD | `ls -a .github` → tidak ada; tidak ada `.gitlab-ci.yml`, `bitbucket-pipelines.yml`, `azure-pipelines.yml` |
| 23 | Docker / containerisasi | `find . -maxdepth 2 -iname 'Dockerfile*'` → kosong |
| 24 | Berkas `remoteconfig.template.json` | `ls` → tidak ada, meskipun Remote Config dipakai di kode |
| 25 | Konfigurasi Firebase Emulator (`emulators` di firebase.json) | `grep -n emulators firebase.json` → kosong |
| 26 | `storage.rules` | `ls` → tidak ada (meskipun `firebase_storage` dideklarasikan di pubspec) |
| 27 | Cloud Functions / backend kustom | `ls functions` → tidak ada; `firebase.json` tidak punya blok `functions` |
| 28 | Crashlytics aktif | baris `id("com.google.firebase.crashlytics")` **dikomentari** [Sumber: android/app/build.gradle.kts:12] |
| 29 | Firebase Analytics | `grep -rn firebase_analytics pubspec.yaml lib` → kosong |
| 30 | App Check / reCAPTCHA Enterprise | tidak ada di kode/dependencies |
| 31 | Performa monitoring / metrics | `TIDAK DITEMUKAN DI PROYEK` |

#### H.4 Pengujian & hasil

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 32 | Screenshot / tangkapan layar aplikasi | tidak ada berkas gambar hasil tangkapan di repo; `assets/illustrations/` hanya berisi `.gitkeep` |
| 33 | Video demotron | `TIDAK DITEMUKAN DI PROYEK` |
| 34 | Jumlah pengguna aktif / unduhan / retensi | `TIDAK DITEMUKAN DI PROYEK` |
| 35 | Hasil uji penerimaan pengguna (UAT) dengan responden asli | `TIDAK DITEMUKAN DI PROYEK` |
| 36 | Data uji coba lapangan / dataset pertumbuhan anak riil | `TIDAK DITEMUKAN DI PROYEK` (data yang ada hanya JSON standar WHO & buku KIA di `assets/`) |
| 37 | Dokumen pengujian terstruktur ber-status resmi | `BLACKBOX_TESTING.md` ada **tetapi UNTRACKED** dan tidak menyebut perangkat, penguji, tanggal, maupun artefak bukti |
| 38 | Test report mesin (`test-results.xml`, laporan coverage) | `find` → tidak ada; tidak ada dependensi `coverage`/`lcov` yang dipakai |
| 39 | Angka coverage kode | `TIDAK DITEMUKAN DI PROYEK` |
| 40 | Widget test / integration test / golden test | `find test -type f` → hanya 5 berkas unit test [Sumber: daftar §G.9] |
| 41 | Test untuk `SyncEngine`, `SyncQueue`, `NotificationService`, `LocationService`, `RemoteConfigService`, `ConnectivityService`, semua repository, semua provider, semua screen | tidak ada berkas test yang mengimpornya |
| 42 | Hasil uji beban / skalabilitas (k6, JMeter, Artillery) | tidak ada alat uji tersebut di repo |
| 43 | Daftar defek/bug tracker | tidak ada berkas issue export; tidak ada `.github/ISSUE_TEMPLATE` |
| 44 | Angka "berapa % fitur selesai" yang terverifikasi | hanya klaim diri di dokumen untracked |
| 45 | Catatan revisi dari klien/pembimbing | `git log --all --pretty='%s%n%b' \| grep -iE "revisi\|client\|klien\|revisi\|feedback"` → kosong |
| 46 | Riwayat rilis aplikasi (changelog, git tag) | `git tag \| wc -l` = 0; tidak ada berkas CHANGELOG |
| 47 | Hasil pengujian di perangkat nyata (log caton/crash) | `TIDAK DITEMUKAN DI PROYEK` |

#### H.5 Keamanan, privasi, dan legal

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 48 | Kebijakan privasi / persetujuan (informed consent) orang tua | `grep -niE "informed consent\|persetujuan responden"` pada README.md dan `lib/` → hanya mencocokkan kata "ketika/ketika" yang tidak relevan; tidak ada teks persetujuan |
| 49 | Dokumen analisis keamanan / threat model | `TIDAK DITEMUKAN DI PROYEK` |
| 50 | Berkas `LICENSE` | `ls LICENSE*` → kosong (pubspec tidak mengisi `license:` juga) |
| 51 | Nomor izin edar / sertifikasi alat kesehatan | `TIDAK DITEMUKAN DI PROYEK` |
| 52 | Berkas kunci privat / service account JSON | tidak ditemukan di repo (`find -iname '*service*account*'` kosong) — baik, tetapi juga berarti tidak ada jejak backend server |
| 53 | Dokumentasi rotasi/penyimpanan kredensial tanda tangan | `android/key.properties` ada di mesin lokal **tetapi tidak ter-track** dan isalnya tidak didokumentasikan |

#### H.6 Deploy & operasional

| # | Yang tidak ditemukan | Cara memastikan |
|---|---|---|
| 54 | Log deploy / riwayat rilis Hosting | `TIDAK DITEMUKAN DI PROYEK` (tidak ada `.firebase/*.json` riwayat versi) |
| 55 | Prosedur backup / restore Firestore | `TIDAK DITEMUKAN DI PROYEK` |
| 56 | Runbook / dokumen operasional / handbook admin | README.md berisi panduan fitur untuk pengguna awam, bukan prosedur operasional |
| 57 | Environment staging/dev terpisah | `.firebaserc` hanya punya **1** project (`default: growmon-app`) [Sumber: .firebaserc baris 3] |
| 58 | Konfigurasi domain kustom | `firebase.json` tidak berisi `hosting[].site`/domain kustom; domain yang terbukti hanya `growmon-app.web.app` |
| 59 | Rilis Google Play Store | `TIDAK DITEMUKAN DI PROYEK`; jejak "release" hanya aspirasi di `PROFILE-README.md` yang bukan dokumen proyek [Sumber: PROFILE-README.md baris 49] |
| 60 | Artefak APK/AAB ter-version | tidak ada berkas rilis ter-commit |

#### H.7 Yang secara eksplisit **bukan** bagian proyek ini

| # | Item | Alasan |
|---|---|---|
| 61 | Isi `android/key.properties`, token, cookie, API key, password akun uji | Aturan 9 — tidak ditulis; dossier ini hanya mencatat **nama variabel/jenis berkas** |
| 62 | Referensi/jurnal/teori pendukung (WHO, AAP, buku KIA sebagai sitasi) | Aturan 7 — dilarang mencari; hanya mencatat bahwa **kode** memakai tabel WHO & buku KIA 2024 yang tertanam di `assets/*.json` |
| 63 | Penilaian "apakah laporan ini sudah baik" | Aturan 8 — dossier hanya bahan, bukan laporan |

---

### I. VERIFIKASI AKHIR

#### I.1 Cara verifikasi yang saya jalankan

| Jenis | Perintah / alat | Jumlah pemakaian |
|---|---|---|
| Baca berkas | `Read` pada `pubspec.yaml`, `firebase.json`, `.firebaserc`, `firestore.rules`, `firestore.indexes.json`, `README.md`, `DESAIN.md`, `BLACKBOX_TESTING.md`, `PROFILE-README.md`, `lib/main.dart`, `lib/core/router/app_router.dart`, `lib/core/constants/*.dart`, `lib/core/firebase/firebase_options.dart`, model & repository utama, dsb. | puluhan berkas, seluruhnya dibuka langsung |
| Pencarian simbol | `Grep` / `grep -rn` | dipakai untuk membuktikan klaim negatif (mis. 0 import `image_picker`, 0 pemakaian `ProfileRepository`) |
| Eksekusi test | `flutter test` | 1× — keluaran aktual: `00:02 +120 -1: Some tests failed.` (gagal di `test/core/utils/zscore_calculator_test.dart:451`) |
| Statistik repo | `git log`, `git shortlog -sne --all`, `git ls-files`, `git status --porcelain`, `git tag`, `git branch -a`, `git log --diff-filter=D --name-only` | untuk §A kontributor, §G tracked/untracked, §H.4 changelog |
| Hitung ukuran | `find … -exec wc -l` , `wc -l`, `ls -la`, `grep -c` | metode dihitung dicatat di tabel §G.0 |

#### I.2 Hasil pemeriksaan silang klaim dokumen vs kode

| Klaim di dokumen | Status di kode | Tindakan di dossier |
|---|---|---|
| README: fitur "deteksi faskes terdekat berdasarkan lokasi" | `NearbyFaskesScreen` memakai 5 entri statis + pencocokan kecamatan; tidak ada `geolocator`/`google_maps_flutter` | Ditulis di §D.3 alur 8 & §E.5 sebagai kekurangan, bukan sebagai fitur |
| README: Flutter 3.7+ / Dart 3.7.2+ | `pubspec.yaml` `environment.sdk: ^3.7.2`; versi Flutter aktual tidak tercatat | Ditulis persis; versi SDK dinyatakan `TIDAK DITEMUKAN` (§H.3 #18) |
| BLACKBOX_TESTING: 82 skenario "Sesuai harapan", "100%", "0 defect" | `flutter test` menghasilkan 1 kegagalan nyata pada logika ambang Z-Score | Kedua angka dilaporkan berdampingan dengan sumber perintah (§E.3) |
| DESAIN.md: arsitektur & ERD | Berkas **UNTRACKED**; diagram tidak sepenuhnya cocok dengan field nyata (mis. tidak ada kolom audit/versioning di kode) | Diberi penanda status git setiap kali dikutip |
| DESAIN.md: daftar 9 modul & layar | 34 `*_screen.dart` terbukti ada di `lib/features` | Angka dihitung dari `find`, bukan dari dokumen |
| "Dukungan multi-bahasa" | `main.dart` memakai `locale: Locale('id','ID')` saja; `supportedLocales` ada `en_US` tetapi tidak ada berkas `l10n` | Ditulis apa adanya; `TIDAK DITEMUKAN` untuk ARB/l10n (§H.3) |
| "Ada upload foto" (implikasi dari `image_picker` di pubspec) | 0 import `image_picker`, 0 import `firebase_storage` di `lib/` | Ditulis di §G.11 sebagai deklarasi tak terpakai |

#### I.3 Daftar periksa kepatuhan terhadap 11 aturan

| Aturan | Kepatuhan |
|---|---|
| 1. Larang asumsi/tebak/karang | ✓ — setiap kalimat yang bukan pembacaan langsung diberi label **TURUNAN DARI KODE** atau **TIDAK DITEMUKAN DI PROYEK**; tidak ada angka/tanggal/nama yang muncul tanpa sumber di repo |
| 2. Setiap fakta punya sumber | ✓ — format `[Sumber: path — fungsi/kelas/baris]` dipakai di seluruh bagian; angka hasil perintah menyebut perintahnya (§G.0) |
| 3. Bedakan fakta / turunan / asumsi | ✓ — label **TURUNAN DARI KODE** dipakai; tidak ada bagian yang menandai "asumsi" sebagai fakta |
| 4. Tulis apa adanya termasuk kekurangan | ✓ — §E.5 memuat 79 kekurangan bernomor dengan `file:line`; §H memuat 63 hal yang tidak ditemukan |
| 5. Nama/angka/versi persis + metode hitung | ✓ — versi diambil dari `pubspec.lock` (bukan `pubspec.yaml`); hitungan file/baris memakai perintah yang ditulis di §G.0 |
| 6. Jangan menyimpulkan dari struktur folder saja | ✓ — klaim peran tiap file diverifikasi lewat isi/deklarasi (`grep` kelas/fungsi) dan registrasi rute; §G.6 bahkan mencatat bahwa `recommendation/` & `dashboard/` **tidak** punya lapisan yang seolah-olah disediakan strukturnya |
| 7. Larang cari/tulis referensi-jurnal | ✓ — tidak ada satu pun kutipan literatur/URL eksternal; tabel WHO disebut hanya sebagai isi `assets/*.json` |
| 8. Larang tulis laporan jadi | ✓ — tidak ada BAB I–V, tidak ada kalimat promosi, tidak ada suara penulis; §F hanya poin bahan |
| 9. Larang bocor rahasia | ✓ — tidak ada nilai password/API key/token/isi `.env`/kredensial DB/kunci privat yang ditulis. Untuk `firebase_options.dart` hanya **nama field** dan identitas proyek publik (projectId/senderId/appId) yang dikutip; `android/key.properties` dan tabel akun uji di `BLACKBOX_TESTING.md` hanya dicatat **keberadaan + jenisnya** |
| 10. Output hanya `DATA_PROYEK.md` di root; chat ringkas | ✓ — berkas berada di `D:\project\Growmon-app\DATA_PROYEK.md`; tidak ada berkas lain yang dibuat; balasan chat hanya nama+lokasi+daftar `TIDAK DITEMUKAN` |
| 11. Jangan ubah makna kode | ✓ — tidak ada satu pun berkas `lib/`, `test/`, atau konfigurasi yang saya modifikasi; hanya `DATA_PROYEK.md` yang ditulis |

#### I.4 Batas kemampuan verifikasi saya (dinyatakan jujur)

1. **Tidak ada satu pun pengujian yang saya jalankan di perangkat nyata.** Verifikasi runtime saya terbatas pada `flutter test` di lingkungan develop ini.
2. **Kondisi server tidak dapat diperiksa.** Saya tidak terhubung ke konsol Firebase, jadi: isi koleksi Firestore, jumlah pengguna terdaftar, versi Remote Config yang aktif, status kanal FCM, dan konfigurasi Auth (provider mana yang diaktifkan, domain authorized) berstatus **TIDAK DITEMUKAN DI PROYEK**.
3. **Dokumen untracked punya nilai bukti lebih rendah.** `DESAIN.md`, `BLACKBOX_TESTING.md`, `PROFILE-README.md` tidak ada di history git; setiap kutipan darinya selalu disertai penanda status git.
4. **Klaim "berhasil/tidak berhasil" pada fitur UI tidak bisa saya pastikan tanpa screenshot.** §E.2 karena itu berisi daftar screenshot yang **perlu diambil**, bukan yang sudah ada.
5. **Angka jumlah baris adalah hitungan `wc -l`** — termasuk baris kosong dan komentar; bukan indikator kompleksitas.
6. **Nama kontributor** diambil dari `git shortlog`; saya tidak memetakan akun ke identitas hukum.

#### I.5 Pernyataan verifikasi

VERIFIKASI: Saya sudah memeriksa ulang output ini. Setiap fakta memiliki sumber dari proyek ini, atau sudah ditandai TIDAK DITEMUKAN DI PROYEK. Tidak ada data yang saya karang.

#### I.6 Yang harus diisi oleh pemilik proyek sebelum laporan dipakai

| # | Bagian | Yang kurang |
|---|---|---|
| 1 | §B.1 Identitas mitra & latar belakang | Nama instansi, alamat, penanggung jawab, periode (lihat H.1 #1–#10) |
| 2 | §B Masalah | Data observasi/literatur latar belakang (sengaja tidak saya cari) |
| 3 | §E.2 | Screenshot asli tiap layar (0 tersedia) |
| 4 | §E.3 | Skenario black-box yang **benar-benar dijalankan manusia/penguji**, bukan yang diusulkan di §E.3 |
| 5 | §E.6 | Revisi dari klien/pembimbing (tidak ada jejak sama sekali) |
| 6 | §C | Versi Flutter/Dart/CLI aktual saat build (tidak tercatat di repo) |
| 7 | §F.3 | Keputusan perbaikan mana yang masuk scope laporan vs pekerjaan lanjutan |
| 8 | Seluruh dossier | Konfirmasi bahwa kredensial uji di `BLACKBOX_TESTING.md` (tidak saya kutip) sudah diganti/ganti password sebelum laporan diedarkan |

