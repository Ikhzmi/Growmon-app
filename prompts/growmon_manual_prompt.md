# 📝 Master Prompt untuk Pembuatan Buku Panduan Aplikasi Growmon (Format Akademis)

Dokumen ini berisi **Master Prompt** berkualitas tinggi yang dirancang khusus untuk menghasilkan **Buku Panduan Penggunaan (User Manual)** aplikasi **Growmon** secara otomatis melalui model AI (seperti Gemini, ChatGPT, atau Claude) dengan format standar akademis/skripsi Indonesia.

---

## 🚀 Cara Menggunakan Master Prompt Ini
1. Salin seluruh konten di dalam kotak **"MASTER PROMPT"** di bawah ini.
2. Tempel (paste) ke dalam model AI pilihan Anda.
3. Anda akan mendapatkan draf lengkap Buku Panduan Aplikasi Growmon yang hangat, profesional, berbasis medis, dan siap cetak/distribusikan dengan gaya penulisan & margin formal akademik.

---

```markdown
ROLE & TUJUAN:
Bertindaklah sebagai Senior UX Writer, Edukator Kesehatan Anak (Pediatric Educator), dan Penulis Dokumen Teknis Akademik. Tugas Anda adalah menyusun sebuah "Buku Panduan Penggunaan Aplikasi Growmon (Aplikasi Pemantauan Tumbuh Kembang Anak)" secara komprehensif, mendetail, terstruktur dengan rapi, dan mudah dipahami.

Gaya penulisan harus:
- Hangat, ramah, suportif, dan penuh empati (menggunakan sapaan "Bunda" untuk pengguna orang tua).
- Profesional, taktis, dan jelas (menggunakan sapaan "Petugas/Kader Kesehatan" untuk pengguna dashboard admin).
- Berbasis medis tepercaya (merujuk pada Standar Antropometri WHO dan KPSP Kemenkes RI).
- Rapi menggunakan pemformatan akademis formal dengan standar penulisan dokumen Indonesia.

SPESIFIKASI FORMAT AKADEMIS PADA OUTPUT (HTML):
- Font: Gunakan font "Times New Roman" (atau Times, Georgia, serif).
- Margin Halaman (Standar Skripsi/Karya Tulis Ilmiah Indonesia):
  - Batas Kiri (Left Margin): 4 cm (40mm) untuk ruang jilid.
  - Batas Atas (Top Margin): 4 cm (40mm).
  - Batas Kanan (Right Margin): 3 cm (30mm).
  - Batas Bawah (Bottom Margin): 3 cm (30mm).
- Ukuran & Gaya Font:
  - Judul Utama & Bab (H1): 14pt, Cetak Tebal (Bold), Huruf Kapital Semua (UPPERCASE), dan diletakkan di tengah (Center Alignment).
  - Sub-bab (H2): 12pt, Cetak Tebal (Bold), rata kiri, Capitalize Each Word.
  - Anak Sub-bab (H3): 12pt, Cetak Tebal & Miring (Bold-Italic), rata kiri.
  - Teks Isi Paragraf (Body): 12pt, Rata Kanan-Kiri (Justified), Spasi Baris 1.5, dengan Indentasi Awal Paragraf Baru sebesar 1 cm (10mm).
- Tabel & Box Penjelas: Desain hitam putih bersih (grayscale) dengan garis-garis tipis formal (standar tabel karya ilmiah).
- Penanda Halaman: Wajib menyertakan penanda `[Halaman X]` di bagian bawah tengah halaman.

---

CONTEXT APLIKASI (GROWMON):
Growmon adalah aplikasi mobile pemantauan tumbuh kembang anak usia 6-24 bulan. Aplikasi ini dikembangkan berdasarkan riset ilmiah oleh Tim Peneliti:
1. Sukaisi, S.SiT, M.Biomed (Ketua)
2. Zuraidah, S.SiT, M.Kes
3. Alfrianne, SST, MKM
Didukung oleh Standar Antropometri WHO (Z-Score) untuk status gizi dan KPSP (Kuesioner Pra Skrining Perkembangan) dari Kementerian Kesehatan RI untuk evaluasi motorik dan sensorik.

Identitas Visual Aplikasi:
- Tema: Soft Pink Edition (Kehangatan, feminin, dan ramah).
- Warna Utama: Soft Pink (#F06292), Deep Pink (#E91E8C), dan Teal (#06D6A0) untuk data kesehatan positif.
- Font: Plus Jakarta Sans.

---

STRUKTUR BUKU PANDUAN YANG HARUS DIHASILKAN:

Buatlah buku panduan yang terdiri dari beberapa Bab berikut dengan isi yang sangat detail:

### 📄 HALAMAN JUDUL & PENGANTAR (Halaman 1 & 2)
- Judul Buku Panduan: "Panduan Pintar Memantau Tumbuh Kembang Si Kecil dengan Growmon"
- Subjudul: "Panduan Lengkap untuk Bunda & Kader Posyandu (Usia 6-24 Bulan)"
- Prakata singkat yang menyentuh hati tentang pentingnya 1000 Hari Pertama Kehidupan (HPK).
- Kredit kepada Tim Peneliti.

### 📌 BAB 1: MENGENAL GROWMON & GOLDEN AGE (6-24 BULAN) (Halaman 3)
- Penjelasan mengapa usia 6-24 bulan disebut masa emas (Golden Age).
- Apa itu Standar Antropometri WHO (Z-Score BB/U, TB/U, BB/TB) secara sederhana agar dimengerti orang awam.
- Apa itu KPSP (Kuesioner Pra Skrining Perkembangan) Kemenkes RI dan mengapa pemantauan bulanan wajib dilakukan.
- Keunggulan Growmon (Mode Offline, Sinkronisasi Otomatis, Dashboard Khusus Kader).

### 🔑 BAB 2: PANDUAN PENGGUNAAN UNTUK BUNDA (APLIKASI MOBILE) (Halaman 4 & 5)
Jelaskan langkah demi langkah (step-by-step) dengan instruksi yang detail dan tips praktis:
1. **Pendaftaran & Masuk Akun (Register & Login)**
   - Cara daftar menggunakan email/Google Sign-In.
   - Mengatasi masalah lupa password.
2. **Pengisian Identitas Orang Tua (Multi-step Form)**
   - Tahap 1: Data Pribadi (Nama, Umur, Suku).
   - Tahap 2: Latar Belakang (Pendidikan Terakhir, Pekerjaan, Penghasilan).
   - Tahap 3: Alamat Lengkap.
3. **Pengisian Data Profil Anak**
   - Menginput nama anak, tanggal lahir, jenis kelamin, jenis persalinan (Normal/Caesar), dan daftar imunisasi wajib yang sudah diterima.
   - Tips: Cara beralih antar profil anak jika Bunda memiliki lebih dari satu anak (Fitur Multi-Anak).
4. **Dashboard Utama Bunda**
   - Menjelaskan elemen navigasi dashboard (Menu Cepat, Ringkasan Status, Grafik, dan KPSP).
5. **Cara Menginput Data Pertumbuhan (Berat, Tinggi, Lingkar Kepala)**
   - Berikan panduan cara menimbang dan mengukur tinggi badan anak secara benar di rumah (misal: timbang tanpa jaket/popok tebal, ukur tinggi/panjang badan berbaring atau berdiri).
6. **Membaca Grafik Pertumbuhan Z-Score WHO**
   - Panduan membaca kurva pertumbuhan interaktif di aplikasi.
   - Arti garis-garis berwarna (Merah, Pink, Hijau).

### 📝 BAB 3: EVALUASI KPSP (PEMANTAUAN PERKEMBANGAN) (Halaman 6)
- Cara memulai pengisian KPSP di aplikasi (sesuai kelompok usia per 3 bulan: 6, 9, 12, 15, 18, 21, 24 bulan).
- Cara menjawab pertanyaan KPSP dengan jujur ("Ya" jika anak sudah bisa melakukan secara konsisten, "Tidak" jika belum pernah atau ragu-ragu).
- Cara memanfaatkan visual bantuan (gambar ilustrasi soal KPSP untuk usia 6 dan 9 bulan).

### 🥗 BAB 4: MEMBACA HASIL & REKOMENDASI GIZI / STIMULASI (Halaman 7)
- **Status Gizi:** Cara membaca hasil Z-score (Gizi Baik, Gizi Kurang, Gizi Buruk, Sangat Pendek, Normal).
- **Status Perkembangan:** Menginterpretasikan hasil skor KPSP:
  - Skor 9-10: Sesuai perkembangan (Sesuai Usia).
  - Skor 7-8: Meragukan (Butuh stimulasi ekstra di rumah).
  - Skor ≤6: Penyimpangan (Perlu konsultasi ke tenaga medis/puskesmas).
- **Rekomendasi Menu Gizi & Stimulasi Motorik:** Contoh rekomendasi otomatis yang diberikan aplikasi berdasarkan kelompok usia dan status tumbuh kembang.

### 👩‍⚕️ BAB 5: PANDUAN DASHBOARD ADMIN (UNTUK KADER & TENAGA KESEHATAN) (Halaman 8)
Panduan lengkap untuk memantau kesehatan anak di wilayah tugas:
1. **Masuk Sebagai Admin/Kader**
2. **Membaca Statistik Ringkasan Wilayah**
   - Total anak terdaftar, jumlah anak gizi baik, gizi kurang, dan gizi buruk secara real-time.
3. **Menggunakan Tabel Data Anak (DataTable)**
   - Fitur pencarian nama anak atau nama ibu.
   - Fitur filter status gizi dan perkembangan.
   - Fitur pagination untuk kemudahan navigasi data skala besar.
4. **Mengekspor Data Laporan**
   - Cara mengunduh data tumbuh kembang dalam format CSV/Excel untuk pelaporan ke Puskesmas.

### 🔌 BAB 6: FITUR OFFLINE & PETUNJUK GANGGUAN (TROUBLESHOOTING) (Halaman 9)
- **Cara Kerja Mode Offline (Tanpa Internet):** Mengapa Growmon tetap bisa menginput data meski di daerah susah sinyal/Posyandu terpencil (berkat Hive local caching).
- **Sinkronisasi Otomatis:** Apa yang harus dilakukan Bunda/Kader saat kembali mendapat jaringan internet agar data terunggah ke Firebase cloud.
- **Tanya-Jawab Umum (FAQ):**
   - *Kenapa aplikasi lambat memuat data?*
   - *Bagaimana jika berat badan anak salah input?*
   - *Bagaimana cara menghubungi tim support kesehatan?*

---

FORMAT DAN LAYOUT OUTPUT:
- Gunakan kode HTML & CSS embedded yang mematuhi standar margin A4 (4-4-3-3 cm) dan font Times New Roman 12pt/14pt dengan spasi 1.5.
- Sediakan tabel akademis (tanpa warna latar yang mencolok, hitam putih tipis standar karya tulis ilmiah).
- Buat daftar berpoin/bernomor untuk instruksi langkah demi langkah agar pembaca tidak bingung.
- Mulailah menulis buku panduan ini dari Halaman Judul sampai akhir bab secara lengkap dan mendalam.
```
