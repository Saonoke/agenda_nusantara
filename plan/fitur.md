# Fitur Agenda Nusantara

## Ringkasan
Aplikasi manajemen tugas berbasis Flutter dengan arsitektur sederhana (static state).

---

## Fitur Saat Ini

### 1. Autentikasi
- Login dengan username/password statis (default: user/user)
- Loading state pada tombol login
- Validasi input kosong
- Snackbar error jika credential salah
- Overflow handling: SingleChildScrollView saat keyboard muncul

### 2. Beranda (Dashboard)
- Statistik tugas selesai vs belum selesai
- Placeholder grafik tugas
- 4 menu shortcut: Tambah Tugas Penting, Tambah Tugas Biasa, Daftar Tugas, Pengaturan

### 3. Manajemen Tugas
- **Model Task**: title, description, deadline, isImportant, isDone
- **Tambah Tugas Penting**: prioritas tinggi (indikator merah)
- **Tambah Tugas Biasa**: prioritas normal (indikator hijau)
- **DatePicker** untuk memilih deadline
- **Daftar Tugas**: list dengan checkbox untuk toggle status selesai
- Validasi: judul & tanggal wajib diisi

### 4. Pengaturan
- Ganti password (verifikasi password lama)
- Profil pengguna (Nama & NIM placeholder)

### 5. State Management
- `AppState` static class (in-memory)
- Data hilang saat aplikasi ditutup

---

## Fitur yang Akan Datang (Roadmap)

### Prioritas Tinggi
- [ ] **Penyimpanan permanen** — SQLite atau SharedPreferences agar data tidak hilang
- [ ] **Edit & Hapus tugas** — swipe to delete / tap to edit
- [ ] **Filter & Search** — cari tugas berdasarkan judul, filter penting/biasa/selesai

### Prioritas Sedang
- [ ] **Notifikasi deadline** — local notification H-1 / H-0
- [ ] **Grafik interaktif** — chart perkembangan tugas per bulan
- [ ] **Dark mode** — tema gelap
- [ ] **Bottom navigation / Drawer** — navigasi yang lebih baik

### Prioritas Rendah
- [ ] **Backend API** — autentikasi & sinkronisasi data via server
- [ ] **Multi-user** — registrasi & login dengan akun berbeda
- [ ] **Export data** — CSV / PDF
- [ ] **Widget halaman utama** — ringkasan tugas di home screen

---

## Struktur Folder

```
lib/
├── main.dart              # Entry point (runApp)
├── app.dart              # MaterialApp config
├── models/
│   └── task.dart         # Model Task
├── state/
│   └── app_state.dart    # State management (static)
├── pages/
│   ├── login_page.dart   # Halaman login
│   ├── beranda_page.dart # Dashboard
│   ├── tambah_tugas_page.dart
│   ├── daftar_tugas_page.dart
│   └── pengaturan_page.dart
└── widgets/              # Belum dipakai
```
