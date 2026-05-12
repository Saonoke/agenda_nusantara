# Agenda Nusantara
## Aplikasi Manajemen Tugas Berbasis Flutter

---

## 📋 Daftar Isi

1. Latar Belakang
2. Tujuan
3. Fitur Aplikasi
4. Teknologi yang Digunakan
5. Struktur Proyek
6. Demo Fitur
7. Tangkapan Layar
8. Kelebihan & Kekurangan
9. Pengembangan Selanjutnya
10. Penutup

---

## 1. Latar Belakang

- Banyak mahasiswa kesulitan mengelola tugas kuliah
- Deadline tugas sering terlewat karena tidak tercatat
- Belum ada aplikasi sederhana yang fokus pada pencatatan tugas prioritas
- **Solusi:** Agenda Nusantara — aplikasi ringan untuk mencatat dan memantau tugas

---

## 2. Tujuan

| Tujuan | Deskripsi |
|--------|-----------|
| **Produktivitas** | Membantu mahasiswa mencatat & mengelola tugas |
| **Prioritas** | Membedakan tugas penting vs biasa |
| **Tracking** | Memantau progress penyelesaian tugas |
| **Sederhana** | UI yang clean, mudah digunakan |

---

## 3. Fitur Aplikasi

### 3.1 Autentikasi
- Halaman login dengan username & password
- Validasi input
- Loading state saat proses login
- Toggle visibility password

### 3.2 Dashboard (Beranda)
- Statistik tugas selesai vs belum selesai
- Progress bar grafik
- 4 menu cepat:
  - ➕ **Tambah Tugas Penting** (prioritas tinggi)
  - ➕ **Tambah Tugas Biasa** (prioritas normal)
  - 📋 **Daftar Tugas** (lihat & kelola tugas)
  - ⚙️ **Pengaturan** (ganti password & profil)

### 3.3 Manajemen Tugas
- Input judul, deskripsi, deadline (DatePicker)
- Validasi data wajib diisi
- Toggle status selesai via checkbox
- Indikator warna: 🟢 Biasa / 🔴 Penting
- Empty state jika belum ada tugas

### 3.4 Pengaturan
- Ganti password (verifikasi password lama)
- Profil pengguna (Nama & NIM)
- Informasi versi aplikasi

---

## 4. Teknologi yang Digunakan

| Teknologi | Keterangan |
|-----------|------------|
| **Flutter** | Framework UI cross-platform |
| **Dart** | Bahasa pemrograman |
| **Material 3** | Design system modern |
| **State Management** | Static class (`AppState`) |
| **Penyimpanan** | In-memory (sementara) |

### Alasan Flutter:
- Satu kode untuk Android, iOS, Web, Desktop
- Hot reload untuk development cepat
- Material 3 siap pakai
- Komunitas besar & dokumentasi lengkap

---

## 5. Struktur Proyek

```
lib/
├── main.dart              # Entry point (runApp)
├── app.dart              # Konfigurasi tema & routing
├── models/
│   └── task.dart         # Model data tugas
├── state/
│   └── app_state.dart    # State management (static)
└── pages/
    ├── login_page.dart       # Halaman login
    ├── beranda_page.dart     # Dashboard utama
    ├── tambah_tugas_page.dart # Form tambah tugas
    ├── daftar_tugas_page.dart # Daftar semua tugas
    └── pengaturan_page.dart   # Pengaturan akun
```

### Alur Navigasi

```
Login → Beranda → (+ Tambah Tugas Penting)
                → (+ Tambah Tugas Biasa)
                → (📋 Daftar Tugas)
                → (⚙️ Pengaturan)
                → (🚪 Logout)
```

---

## 6. Demo Fitur

### Login
1. Buka aplikasi → tampilan login dengan gradient biru
2. Masukkan username: `user`, password: `user`
3. Klik Login → loading 800ms → masuk ke Beranda
4. Jika salah → snackbar error

### Tambah Tugas
1. Pilih **Tambah Tugas Penting** atau **Tugas Biasa**
2. Pilih tanggal deadline via DatePicker
3. Isi judul & deskripsi
4. Klik Simpan → otomatis kembali ke Beranda

### Daftar Tugas
1. Lihat semua tugas yang sudah dibuat
2. Centang checkbox untuk menandai selesai
3. Ada indikator prioritas (Penting/Biasa)
4. Progress bar di AppBar

### Pengaturan
1. Ganti password lama dengan yang baru
2. Lihat profil & informasi aplikasi

### Logout
- Klik ikon logout di pojok kanan atas Beranda

---

## 8. Kelebihan & Kekurangan

### ✅ Kelebihan
- UI bersih, modern, Material 3
- Mudah digunakan (user-friendly)
- Responsive terhadap keyboard (SingleChildScrollView)
- Loading state pada tombol login
- Progress tracking visual

### ❌ Kekurangan
- Data hilang saat aplikasi ditutup (masih in-memory)
- Belum ada fitur edit & hapus tugas
- Belum ada notifikasi deadline
- Autentikasi masih statis

---

## 9. Pengembangan Selanjutnya

### Prioritas Tinggi
- [ ] **Penyimpanan permanen** — SQLite / SharedPreferences
- [ ] **Edit & Hapus tugas** — swipe to delete / tap to edit
- [ ] **Filter & Search** — cari tugas berdasarkan judul

### Prioritas Sedang
- [ ] **Notifikasi deadline** — local notification H-1 / H-0
- [ ] **Grafik interaktif** — chart progress per bulan
- [ ] **Dark mode** — tema gelap
- [ ] **Bottom navigation** — navigasi lebih baik

### Prioritas Rendah
- [ ] **Backend API** — autentikasi & sinkronisasi server
- [ ] **Multi-user** — registrasi & login akun berbeda
- [ ] **Export data** — CSV / PDF
- [ ] **Widget home screen** — ringkasan tugas

---

## 10. Penutup

### Kesimpulan
- Agenda Nusantara berhasil dibuat sebagai aplikasi manajemen tugas sederhana
- UI bersih & modern menggunakan Flutter Material 3
- Fitur dasar sudah lengkap: CRUD tugas, tracking progress, pengaturan
- Siap dikembangkan lebih lanjut dengan fitur penyimpanan permanen & notifikasi

### Link & Kontak
- **Repositori:** [link repositori]
- **Nama:** [Nama Anda]
- **NIM:** [NIM Anda]

---

> **"Kelola tugasmu dengan mudah, raih prestasi tanpa batas."**
