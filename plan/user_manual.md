# User Manual - Agenda Nusantara

## 1. Pendahuluan

**Agenda Nusantara** adalah aplikasi manajemen tugas berbasis Flutter yang membantu pengguna mencatat, mengelola, dan memantau tugas sehari-hari. Aplikasi ini menawarkan fitur pembuatan tugas penting/biasa, pelacakan status penyelesaian, serta pengaturan profil.

---

## 2. Persyaratan Sistem

- **Platform:** Android, iOS, Web, Windows, Linux, macOS
- **Minimal SDK:** Flutter SDK ^3.9.0
- **Koneksi Internet:** Tidak diperlukan (aplikasi berjalan sepenuhnya offline)

---

## 3. Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK telah terinstal

### Langkah-langkah
1. Clone atau unduh repositori proyek
2. Buka terminal di direktori proyek
3. Jalankan perintah:
   ```bash
   flutter pub get
   flutter run
   ```

---

## 4. Halaman Login

### 4.1 Tampilan
Saat aplikasi dibuka, pengguna akan disambut dengan halaman login yang menampilkan:
- Ikon aplikasi
- Judul "Agenda Nusantara"
- Kolom **Username**
- Kolom **Password**
- Tombol **Login**

### 4.2 Cara Login
| Field       | Nilai Default |
|-------------|---------------|
| Username    | `user`        |
| Password    | `user`        |

1. Masukkan username dan password
2. Klik tombol **Login**
3. Jika berhasil, akan masuk ke halaman **Beranda**
4. Jika gagal, muncul notifikasi *"Username atau password salah"*

---

## 5. Halaman Beranda

Halaman utama setelah login, menampilkan ringkasan aktivitas.

### 5.1 Statistik Tugas
- **Tugas Selesai** — jumlah tugas yang sudah ditandai selesai
- **Tugas Belum Selesai** — jumlah tugas yang masih pending

### 5.2 Grafik Tugas
- Area placeholder untuk grafik perkembangan tugas (dapat dikembangkan lebih lanjut)

### 5.3 Menu Utama
| Menu                   | Ikon              | Warna  | Fungsi                              |
|------------------------|-------------------|--------|-------------------------------------|
| Tambah Tugas Penting   | Priority High     | Merah  | Membuat tugas dengan prioritas tinggi |
| Tambah Tugas Biasa     | List Alt          | Hijau  | Membuat tugas biasa                 |
| Daftar Tugas           | Task              | Biru   | Melihat seluruh daftar tugas        |
| Pengaturan             | Settings          | Abu    | Mengganti password & melihat profil |

### 5.4 Cara Penggunaan
- Ketuk salah satu menu untuk membuka halaman terkait
- Statistik akan ter-update secara otomatis saat tugas ditambahkan atau diubah statusnya

---

## 6. Tambah Tugas

### 6.1 Tampilan
Halaman ini menampilkan:
- **Pilih Tanggal** — memunculkan DatePicker
- **Judul Tugas** — input teks judul
- **Deskripsi** — input teks deskripsi (multi-baris)
- Tombol **Simpan**
- Tombol **<< Kembali**

### 6.2 Cara Menambah Tugas
1. Ketuk **Pilih Tanggal** untuk memilih deadline tugas
2. Isi **Judul Tugas** (wajib)
3. Isi **Deskripsi** (opsional)
4. Ketuk **Simpan**
5. Jika judul atau tanggal kosong, muncul notifikasi *"Lengkapi data"*
6. Tugas akan tersimpan dan kembali ke halaman **Beranda**

### 6.3 Perbedaan Tugas Penting vs Biasa
| Jenis           | Warna Indikator |
|-----------------|-----------------|
| Tugas Penting   | Merah           |
| Tugas Biasa     | Hijau           |

---

## 7. Daftar Tugas

### 7.1 Tampilan
Halaman ini menampilkan seluruh tugas dalam bentuk daftar dengan:
- **Checkbox** — untuk menandai selesai/belum
- **Judul Tugas**
- **Deadline** dan **Deskripsi**
- **Ikon panah** berwarna (merah untuk penting, hijau untuk biasa)

### 7.2 Cara Menggunakan
1. Ketuk **checkbox** di samping tugas untuk menandai selesai
2. Status tugas akan berubah secara real-time
3. Kembali ke **Beranda** untuk melihat perubahan statistik

---

## 8. Pengaturan

### 8.1 Tampilan
Halaman ini menampilkan:
- Kolom **Password Saat Ini**
- Kolom **Password Baru**
- Tombol **Ganti Password**
- Profil pengguna (Nama & NIM)

### 8.2 Cara Ganti Password
1. Masukkan **Password Saat Ini**
2. Masukkan **Password Baru** yang diinginkan
3. Ketuk **Ganti Password**
4. Jika password lama salah, muncul notifikasi *"Password lama salah"*
5. Jika berhasil, muncul notifikasi *"Password berhasil diganti"*

> **Catatan:** Password baru hanya berlaku selama aplikasi berjalan (data disimpan di memori).

### 8.3 Profil Pengguna
- Menampilkan **Nama** dan **NIM** sebagai identitas
- Data bersifat statis (placeholder) dan dapat disesuaikan di kode

---

## 9. Troubleshooting

| Masalah                          | Solusi                                          |
|----------------------------------|-------------------------------------------------|
| Lupa password                    | Gunakan password default: `user`                |
| Data tugas hilang setelah tutup  | Data disimpan di memori (sementara). Gunakan penyimpanan lokal jika diperlukan |
| Aplikasi tidak bisa dibuild      | Pastikan Flutter SDK terinstal dengan benar     |

---

## 10. Informasi Teknis

| Item             | Detail                        |
|------------------|-------------------------------|
| Nama Aplikasi    | Agenda Nusantara              |
| Versi            | 1.0.0+1                       |
| Framework        | Flutter                       |
| Bahasa           | Dart                          |
| State Management | Static class (`AppState`)     |

---

## 11. Pengembangan Selanjutnya (Roadmap)

- [ ] Penyimpanan data permanen (SQLite / SharedPreferences)
- [ ] Autentikasi dengan backend
- [ ] Notifikasi deadline tugas
- [ ] Grafik interaktif
- [ ] Tema gelap (dark mode)
