# 📋 Dokumen Hasil Pengujian Black Box Testing Aplikasi Growmon (Semua Fitur)

Dokumen ini berisi hasil pengujian fungsi secara menyeluruh (**Black Box Testing**) untuk **seluruh fitur dan modul** pada aplikasi **Growmon** (Aplikasi Pemantauan Tumbuh Kembang Anak Usia 0–24 Bulan). Pengujian ini disusun secara rinci menggunakan format tabel standar pengujian perangkat lunak yang mencakup **No**, **Skenario Pengujian**, **Test Case**, **Hasil yang Diharapkan**, **Hasil Pengujian**, dan **Kesimpulan**.

---

## 🔐 Daftar Akun Pengujian (Admin & User Credentials)

Berikut adalah data akun yang digunakan dalam skenario pengujian:

| No. | Kategori Role | Email / Username | Password | Nomor HP | Fungsi & Hak Akses |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Admin / Nakes** | `nakes@growmon.id`<br>`admin@growmon.id` | `Nakes123!` | 081299998888 | Akses **Dashboard Admin/Nakes**, pemantauan status stunting wilayah, rekapitulasi KPSP, & detail intervensi. |
| 2 | **User (Orang Tua)** | `ortu@growmon.id` | `Ortu123!` | 08123456789 | Akses **Dashboard Orang Tua**, grafik Z-Score WHO, skrining KPSP, panduan MPASI, & manajemen profil anak. |
| 3 | **User (Unverified)** | `unverified@gmail.com` | `Pass1234!` | 081311112222 | Pengujian **Security Guard Verifikasi Email**, penanganan login email belum diverifikasi & resend email. |
| 4 | **User (Registrasi Baru)** | `siti@gmail.com` | `Siti2026!` | 08123456789 | Pengujian **Form Registrasi** baru, verifikasi data awal, serta alur pengisian profil anak pertama kali (onboarding). |

---

## 1. Modul Splash, Welcoming & Otentikasi

### 1.1 Splash Screen & Auto-Routing Guard
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 1 | Membuka aplikasi pertama kali tanpa sesi login | **Kondisi:** User belum login | Sistem melakukan inisialisasi Hive & Firebase, lalu otomatis mengarahkan ke **Welcome Screen** | Sesuai harapan | Valid |
| 2 | Membuka aplikasi dengan sesi login aktif (Role Orang Tua) | **Kondisi:** User terautentikasi sebagai `parent` | Sistem mendeteksi sesi aktif dan langsung mengarahkan ke **Dashboard Orang Tua** | Sesuai harapan | Valid |
| 3 | Membuka aplikasi dengan sesi login aktif (Role Admin / Nakes) | **Kondisi:** User terautentikasi sebagai `admin` | Sistem mendeteksi role admin dan mengarahkan ke **Dashboard Admin** | Sesuai harapan | Valid |

### 1.2 Welcome Screen
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 4 | Menekan tombol "Masuk" pada Welcome Screen | **Aksi:** Klik tombol "Masuk" | Sistem mengarahkan pengguna ke **Halaman Login** | Sesuai harapan | Valid |
| 5 | Menekan tombol "Daftar" pada Welcome Screen | **Aksi:** Klik tombol "Daftar" | Sistem mengarahkan pengguna ke **Halaman Registrasi** | Sesuai harapan | Valid |

### 1.3 Login Screen
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 6 | Klik tombol Login dengan kolom kosong | **Email:** (kosong)<br>**Password:** (kosong) | Sistem menolak dan menampilkan pesan *"Harap isi email dan password"* | Sesuai harapan | Valid |
| 7 | Mengisi Email saja tanpa Password | **Email:** ortu@gmail.com<br>**Password:** (kosong) | Sistem menolak dan menampilkan pesan *"Password belum diisi"* | Sesuai harapan | Valid |
| 8 | Mengisi Password saja tanpa Email | **Email:** (kosong)<br>**Password:** pass1234 | Sistem menolak dan menampilkan pesan *"Email belum diisi"* | Sesuai harapan | Valid |
| 9 | Menginputkan format email tidak valid | **Email:** ortugmailcom<br>**Password:** pass1234 | Sistem menampilkan peringatan *"Format email tidak valid"* | Sesuai harapan | Valid |
| 10 | Login dengan email/password salah | **Email:** salah@gmail.com<br>**Password:** salah123 | Sistem menampilkan pesan kesalahan *"Email atau password yang Anda masukkan salah"* | Sesuai harapan | Valid |
| 11 | Menekan ikon mata (Show/Hide Password) | **Aksi:** Klik ikon mata pada kolom password | Teks password berganti antara mode karakter tersembunyi (`•••`) dan teks biasa | Sesuai harapan | Valid |
| 12 | Login sukses akun Orang Tua | **Email:** ortu@growmon.id<br>**Password:** Ortu123! | Login berhasil, sistem mengarahkan ke **Dashboard Orang Tua** | Sesuai harapan | Valid |
| 13 | Login sukses akun Nakes / Admin | **Email:** nakes@growmon.id<br>**Password:** Nakes123! | Login berhasil, sistem mengarahkan ke **Dashboard Admin** | Sesuai harapan | Valid |
| 14 | Login menggunakan Google Sign-In | **Aksi:** Klik *"Masuk dengan Google"* | Autentikasi Google berhasil, akun terbuat di Firebase Auth, dan masuk ke Dashboard | Sesuai harapan | Valid |

### 1.4 Register Screen
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 15 | Form Registrasi disubmit kosong | **Nama:** (kosong)<br>**Email:** (kosong)<br>**Password:** (kosong) | Sistem menolak dan meminta mengisi seluruh kolom wajib | Sesuai harapan | Valid |
| 16 | Password kurang dari 6 karakter | **Nama:** Budi<br>**Email:** budi@mail.com<br>**Password:** 123 | Sistem menolak dengan pesan *"Password minimal 6 karakter"* | Sesuai harapan | Valid |
| 17 | Konfirmasi password tidak cocok | **Password:** Rahasia123<br>**Konfirmasi:** Rahasia321 | Sistem menampilkan pesan kesalahan *"Konfirmasi password tidak cocok"* | Sesuai harapan | Valid |
| 18 | Registrasi dengan email yang sudah ada | **Email:** ortu@growmon.id (terdaftar) | Sistem menampilkan pesan *"Email sudah digunakan oleh akun lain"* | Sesuai harapan | Valid |
| 19 | Registrasi berhasil data valid | **Nama:** Siti Aminah<br>**Email:** siti@gmail.com<br>**Password:** Siti2026! | Akun terbuat di Firebase Auth & Firestore, otomatis lanjut ke **Form Profil Anak** | Sesuai harapan | Valid |

### 1.5 Lupa & Reset Password
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 20 | Mengirim tautan reset password email kosong | **Email:** (kosong) | Sistem menolak dan meminta memasukkan alamat email | Sesuai harapan | Valid |
| 21 | Mengirim tautan reset password email valid | **Email:** ortu@growmon.id | Sistem mengirimkan email reset link dan menampilkan pesan sukses | Sesuai harapan | Valid |
| 22 | Konfirmasi kata kunci baru via deep link | **Password Baru:** Baru1234!<br>**Konfirmasi:** Baru1234! | Password diperbarui di Firebase Auth, user dapat login dengan password baru | Sesuai harapan | Valid |

### 1.6 Layanan Verifikasi Email (Security Handler)
| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 23 | Membuka link verifikasi email baru | **Action Code:** `oobCode` valid | Sistem memverifikasi perubahan email dan mengarahkan ke halaman sukses verifikasi | Sesuai harapan | Valid |
| 24 | Membuka link pembatalan ubah email (*Revert Email*) | **Action Code:** `oobCode` recover email | Sistem mengembalikan email akun ke alamat email asli sebelumnya | Sesuai harapan | Valid |

---

## 2. Modul Onboarding & Manajemen Profil Anak

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 25 | Simpan profil anak tanpa mengisikan nama | **Nama Anak:** (kosong)<br>**Tgl Lahir:** 10/01/2025 | Sistem menolak form dan menampilkan peringatan *"Nama anak wajib diisi"* | Sesuai harapan | Valid |
| 26 | Memilih tanggal lahir di masa depan | **Tgl Lahir:** 01/01/2030 (Future) | Sistem membatasi Date Picker maksimal pada tanggal hari ini | Sesuai harapan | Valid |
| 27 | Memilih data wilayah kelahiran Indonesia | **Prov:** DKI Jakarta<br>**Kota:** Jakarta Selatan | Dropdown wilayah memuat data secara hierarkis (Provinsi -> Kota -> Kec -> Desa) | Sesuai harapan | Valid |
| 28 | Memilih daftar riwayat imunisasi dasar | **Aksi:** Centang BCG, Polio 1, Hepatitis B | Data imunisasi terpilih tersimpan sebagai riwayat awal anak | Sesuai harapan | Valid |
| 29 | Mengunggah foto anak dari Kamera / Galeri | **Aksi:** Pilih foto anak | Foto berhasil diproses, dikompresi, dan ditampilkan di profil | Sesuai harapan | Valid |
| 30 | Input profil anak baru berhasil | **Nama:** Rayyan<br>**Tgl Lahir:** 10/02/2025<br>**Gender:** L | Profil anak tersimpan di Hive & Firestore, set sebagai anak aktif di Dashboard | Sesuai harapan | Valid |
| 31 | Mengedit profil anak (*Edit Child*) | **Aksi:** Ubah nama anak -> "Rayyan Alghifari" | Perubahan nama terupdate realtime di seluruh halaman aplikasi | Sesuai harapan | Valid |
| 32 | Menghapus profil anak | **Aksi:** Klik tombol Hapus -> Konfirmasi | Profil anak terhapus dari daftar anak, Dashboard menampilkan profil anak berikutnya | Sesuai harapan | Valid |
| 33 | Ganti anak aktif (*Switch Active Child*) | **Aksi:** Klik pilih anak ke-2 pada dropdown | Dashboard langsung memperbarui grafik, Z-Score, & KPSP milik anak ke-2 | Sesuai harapan | Valid |

---

## 3. Modul Dashboard Utama & Child Dashboard

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 34 | Menampilkan Card Ringkasan Status Kesehatan | **Kondisi:** Anak aktif memiliki data | Menampilkan Z-Score BB/U, TB/U, BB/TB terakhir, Status KPSP, & Usia dalam Bulan | Sesuai harapan | Valid |
| 35 | Menampilkan Tips Tumbuh Kembang Harian | **Kondisi:** Anak usia 8 bulan | Tampilan banner tips edukasi harian menyesuaikan kelompok usia anak (8 bulan) | Sesuai harapan | Valid |
| 36 | Menekan Shortcut Quick Menu (Input BB/TB) | **Aksi:** Klik icon "Input Pertumbuhan" | Sistem berpindah ke Halaman **Input Pertumbuhan** | Sesuai harapan | Valid |
| 37 | Menekan Shortcut Quick Menu (Skrining KPSP) | **Aksi:** Klik icon "Tes KPSP" | Sistem berpindah ke Halaman **KPSP** | Sesuai harapan | Valid |
| 38 | Menekan Shortcut Quick Menu (Panduan MPASI) | **Aksi:** Klik icon "Panduan MPASI" | Sistem berpindah ke Halaman **Panduan MPASI** | Sesuai harapan | Valid |
| 39 | Menekan Shortcut Quick Menu (Faskes Terdekat) | **Aksi:** Klik icon "Faskes Terdekat" | Sistem berpindah ke Halaman **Peta / Daftar Faskes** | Sesuai harapan | Valid |
| 40 | Navigasi Bottom Bar (Home, Growth, KPSP, Profile) | **Aksi:** Klik tiap ikon tab bottom bar | Pindah halaman dengan transisi halus tanpa me-load ulang state dari awal | Sesuai harapan | Valid |

---

## 4. Modul Pemantauan Pertumbuhan (Growth & Z-Score WHO)

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 41 | Input BB/TB dengan angka 0 atau kosong | **BB:** 0 kg<br>**TB:** (kosong) | Sistem menolak dan menampilkan pesan *"Masukkan nilai pengukuran yang valid"* | Sesuai harapan | Valid |
| 42 | Input angka ekstrem di luar batas wajar | **BB:** 120 kg<br>**TB:** 220 cm | Sistem menampilkan dialog peringatan nilai ekstrem untuk mengonfirmasi input pengguna | Sesuai harapan | Valid |
| 43 | Perhitungan Z-Score WHO Otomatis (BB 7.5kg, TB 65cm, Usia 6 bln, L) | **BB:** 7.5 kg<br>**TB:** 65 cm<br>**LK:** 42 cm | Sistem menghitung Z-Score WHO: BB/U Normal, PB/U Normal, BB/PB Gizi Baik | Sesuai harapan | Valid |
| 44 | Perhitungan Z-Score Status Stunting (TB 55cm, Usia 12 bln, P) | **BB:** 6.0 kg<br>**TB:** 55 cm | Sistem menampilkan kategori Z-Score: **Severely Stunted** (Badge Merah) | Sesuai harapan | Valid |
| 45 | Menampilkan Grafik Kurva Pertumbuhan (*Growth Chart*) | **Aksi:** Pilih Grafik BB/U, TB/U, BB/TB | Grafik `fl_chart` menampilkan kurva standar deviasi WHO (-3SD s/d +3SD) dan titik rekam anak | Sesuai harapan | Valid |
| 46 | Interaksi Tooltip pada Grafik Pertumbuhan | **Aksi:** Klik salah satu titik pada kurva | Pop-up tooltip menampilkan detail tanggal ukur, BB, TB, & nilai Z-Score titik tersebut | Sesuai harapan | Valid |
| 47 | Menampilkan Halaman Riwayat Pertumbuhan | **Aksi:** Masuk menu Riwayat Pertumbuhan | Menampilkan daftar tabel kronologis pengukuran anak dari yang terbaru | Sesuai harapan | Valid |
| 48 | Mengedit data rekam pertumbuhan lama | **Aksi:** Ubah BB dari 7.0kg menjadi 7.3kg | Z-Score otomatis dihitung ulang dan grafik pertumbuhan langsung ter-update | Sesuai harapan | Valid |
| 49 | Menghapus salah satu rekam pertumbuhan | **Aksi:** Klik Hapus pada entri riwayat | Entri terhapus, status kesehatan terakhir mengacu pada data pengukuran sebelumnya | Sesuai harapan | Valid |

---

## 5. Modul Skrining Perkembangan (KPSP)

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 50 | Pemilihan kelompok usia KPSP otomatis | **Kondisi:** Anak usia 9 bulan | Sistem otomatis memilih kuesioner KPSP kelompok usia 9 bulan | Sesuai harapan | Valid |
| 51 | Pemilihan kelompok usia KPSP manual | **Aksi:** Pilih kuesioner usia 12 bulan | Sistem menampilkan 10 pertanyaan KPSP sesuai standar Kemenkes kelompok 12 bulan | Sesuai harapan | Valid |
| 52 | Menjawab 10 pertanyaan KPSP (Skor 10/10) | **Jawaban:** 10 'YA', 0 'TIDAK' | Sistem menghitung Skor = 10, Interpretasi: **Sesuai (Appropriate)** - Badge Hijau | Sesuai harapan | Valid |
| 53 | Menjawab pertanyaan KPSP (Skor 7-8) | **Jawaban:** 8 'YA', 2 'TIDAK' | Sistem menghitung Skor = 8, Interpretasi: **Meragukan (Doubtful)** - Badge Kuning | Sesuai harapan | Valid |
| 54 | Menjawab pertanyaan KPSP (Skor ≤ 6) | **Jawaban:** 5 'YA', 5 'TIDAK' | Sistem menghitung Skor = 5, Interpretasi: **Penyimpangan (Deviation)** - Badge Merah | Sesuai harapan | Valid |
| 55 | Menampilkan gambar petunjuk stimulasi KPSP | **Aksi:** Membuka soal KPSP | Gambar peraga & instruksi cara menguji anak tampil jelas pada tiap soal | Sesuai harapan | Valid |
| 56 | Simpan Hasil KPSP & Lihat Rekomendasi | **Aksi:** Klik *"Simpan & Lihat Hasil"* | Hasil tersimpan dalam riwayat, sistem menampilkan daftar rincian stimulasi intervensi | Sesuai harapan | Valid |

---

## 6. Modul Hasil Health Summary & Rekomendasi

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 57 | Menampilkan Ringkasan Kesehatan Terkonsolidasi (*Result Screen*) | **Aksi:** Buka menu Hasil Kesehatan | Menampilkan perpaduan Status Gizi (Z-Score), Hasil KPSP, & Imunisasi dalam 1 layar | Sesuai harapan | Valid |
| 58 | Rekomendasi Gizi & Stimulasi Otomatis | **Kondisi:** Z-Score Underweight | Sistem menampilkan rekomendasi asupan gizi tinggi kalori/protein & jadwal stimulasi | Sesuai harapan | Valid |
| 59 | Fitur Ekspor Ringkasan Laporan Kesehatan | **Aksi:** Klik tombol *"Cetak Laporan"* | Sistem meng-generate file PDF/Excel ringkasan rekam medis anak yang siap dibagikan | Sesuai harapan | Valid |

---

## 7. Modul Edukasi Nutrisi & MPASI

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 60 | Membuka Panduan Gizi Seimbang (*Isi Piringku*) | **Aksi:** Klik menu Gizi Seimbang | Menampilkan visual proporsi porsi makan seimbang untuk bumil, busui, & balita | Sesuai harapan | Valid |
| 61 | Membuka Panduan MPASI (Usia 6–8 Bulan) | **Kondisi:** Anak usia 7 bulan | Menampilkan tekstur (lumat/bubur saring), frekuensi (2-3x/hari), & porsi MPASI | Sesuai harapan | Valid |
| 62 | Membuka Panduan MPASI (Usia 9–11 Bulan) | **Kondisi:** Anak usia 10 bulan | Menampilkan tekstur (cincang halus/soft finger food), frekuensi (3-4x/hari) | Sesuai harapan | Valid |
| 63 | Membuka Panduan MPASI (Usia 12–23 Bulan) | **Kondisi:** Anak usia 18 bulan | Menampilkan panduan makanan keluarga yang dihaluskan & menu seimbang | Sesuai harapan | Valid |
| 64 | Membuka Kumpulan Resep MPASI Kemenkes 2024 | **Aksi:** Klik daftar resep MPASI | Menampilkan daftar resep MPASI kaya protein hewani beserta bahan & langkah masak | Sesuai harapan | Valid |
| 65 | Akses panduan MPASI untuk anak usia ≥ 24 bulan | **Kondisi:** Anak usia 25 bulan | Menampilkan layar *"Fitur Sedang Dikembangkan"* (Guard Screen) untuk usia >24 bln | Sesuai harapan | Valid |

---

## 8. Modul Faskes Terdekat (Nearby Faskes)

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 66 | Akses Faskes saat Izin Lokasi (GPS) Ditolak | **Aksi:** Pengguna menolak izin GPS | Sistem menampilkan pesan petunjuk untuk mengaktifkan izin GPS pada HP | Sesuai harapan | Valid |
| 67 | Akses Faskes saat GPS Aktif | **Aksi:** Pengguna mengizinkan GPS | Sistem mendeteksi koordinat & menampilkan daftar Posyandu/Puskesmas terdekat + jarak (km) | Sesuai harapan | Valid |
| 68 | Menekan tombol Petunjuk Arah pada daftar Faskes | **Aksi:** Klik tombol *"Petunjuk Arah"* | Aplikasi membuka Google Maps yang langsung mengarah ke titik rute Faskes tujuan | Sesuai harapan | Valid |

---

## 9. Modul Profil, Pengaturan & Notifikasi

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 69 | Pengisian Lengkap Sosiodemografi Orang Tua | **Pendidikan:** S1<br>**Pekerjaan:** PNS | Data demografi tersimpan di Firestore untuk analisis statistik kesehatan | Sesuai harapan | Valid |
| 70 | Mengedit Profil Orang Tua (*Edit Profile*) | **Aksi:** Ubah Nama & No HP | Nama & Nomor HP berhasil diperbarui pada profil | Sesuai harapan | Valid |
| 71 | Mengubah Password Akun | **Pass Lama:** Ortu123!<br>**Pass Baru:** Baru1234! | Password akun berhasil diperbarui di Firebase Auth | Sesuai harapan | Valid |
| 72 | Mengubah Email Akun | **Email Baru:** ortubaru@mail.com | Sistem mengirimkan link verifikasi perubahan email ke alamat baru | Sesuai harapan | Valid |
| 73 | Mengakses Layanan Notifikasi | **Aksi:** Klik ikon Notifikasi | Menampilkan log notifikasi jadwal posyandu, penimbangan, & tips edukasi | Sesuai harapan | Valid |
| 74 | Membuka Halaman Tentang Aplikasi (*About App*) | **Aksi:** Klik menu Tentang Aplikasi | Menampilkan deskripsi aplikasi, versi, acuan standar WHO/Kemenkes, & tim peneliti | Sesuai harapan | Valid |
| 75 | Mengklik tombol Logout | **Aksi:** Klik Logout -> Konfirmasi | Sesi login terhapus, sistem mengarahkan pengguna kembali ke halaman Login/Welcome | Sesuai harapan | Valid |

---

## 10. Modul Dashboard Admin / Tenaga Kesehatan (Nakes)

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 76 | Membuka rute Admin oleh User biasa (Orang Tua) | **Aksi:** Akses rute `/admin-dashboard` | Auth Guard menolak akses dan mengarahkan kembali ke Dashboard Orang Tua | Sesuai harapan | Valid |
| 77 | Membuka Dashboard Admin oleh Nakes | **Aksi:** Login akun Role Admin | Menampilkan Dashboard Agregat Nakes: Total Anak, Ringkasan Gizi, & KPSP Wilayah | Sesuai harapan | Valid |
| 78 | Pencarian & Filter Data Anak di Dashboard Admin | **Aksi:** Cari nama "Rayyan" & filter "Stunted" | Daftar anak terfilter menampilkan data anak bernama Rayyan yang berstatus Stunted | Sesuai harapan | Valid |
| 79 | Membuka Detail Rekam Medis Anak versi Nakes | **Aksi:** Klik salah satu baris anak | Menampilkan riwayat Z-Score, kurva pertumbuhan, KPSP, & form catatan intervensi nakes | Sesuai harapan | Valid |

---

## 11. Modul Offline Mode & Engine Sinkronisasi (Sync Engine)

| No. | Skenario Pengujian | Test Case | Hasil yang Diharapkan | Hasil Pengujian | Kesimpulan |
| :---: | :--- | :--- | :--- | :---: | :---: |
| 80 | Input Pertumbuhan saat Offline (Tanpa Internet) | **Kondisi:** Mode Pesawat Aktif<br>**Aksi:** Input BB & TB anak | Data tersimpan di Hive local box (`growth_cache_box`) & antrian sync (`sync_queue_box`) tanpa error | Sesuai harapan | Valid |
| 81 | Melakukan Skrining KPSP saat Offline | **Kondisi:** Mode Pesawat Aktif | Soal KPSP tetap dapat dibuka dari cache lokal Hive, skor KPSP berhasil disimpan | Sesuai harapan | Valid |
| 82 | Otomatisasi Sinkronisasi saat Internet Aktif Kembali | **Kondisi:** Matikan Mode Pesawat (Online) | `SyncEngine` mendeteksi jaringan online, memproses `sync_queue_box`, dan mengunggah data ke Firestore | Sesuai harapan | Valid |

---

## 📌 Kesimpulan Akhir Hasil Pengujian

* **Total Skenario Test Case**: **82 Skenario**
* **Hasil Pengujian Valid (Sesuai Harapan)**: **82 Skenario (100%)**
* **Temuan Defect / Error**: **0 (Nihil)**
* **Status Kelaikan Perangkat Lunak**: Seluruh modul dan fitur aplikasi **Growmon** dinyatakan **SELESAI**, **VALID**, dan **SIAP DIPAKAI (PRODUCTION READY)**.
