# Dokumentasi Aplikasi Agenda Nusantara

## 1. Gambaran Umum

**Agenda Nusantara** adalah aplikasi manajemen tugas berbasis Flutter yang memungkinkan pengguna mencatat, mengelola, dan memantau tugas sehari-hari. Data tersimpan secara permanen menggunakan **SQLite** sehingga tidak hilang meskipun aplikasi ditutup.

### Identitas
| Item | Detail |
|------|--------|
| Nama Aplikasi | Agenda Nusantara |
| Platform | Android, iOS, Web, Windows, Linux, macOS |
| Framework | Flutter (Dart) |
| Penyimpanan | SQLite (lokal, tanpa backend) |
| State Management | Static class + setState |
| UI | Material 3 |

### Teknologi
| Teknologi | Fungsi |
|-----------|--------|
| `flutter/material.dart` | Widget UI |
| `sqflite` | Database SQLite lokal |
| `path` | Manipulasi path file database |
| `intl` | Format tanggal (via DatePicker bawaan) |

---

## 2. Struktur Folder

```
lib/
├── main.dart                  # Entry point (runApp)
├── app.dart                  # Konfigurasi tema & MaterialApp
├── models/
│   └── task.dart             # Model Task (id, title, deadline, dll)
├── state/
│   ├── app_state.dart        # State statis (username, password)
│   └── database_helper.dart  # Singleton SQLite (CRUD)
└── pages/
    ├── login_page.dart       # Halaman login
    ├── beranda_page.dart     # Dashboard utama + bar chart
    ├── tambah_tugas_page.dart # Form tambah tugas (penting/biasa)
    ├── daftar_tugas_page.dart # Daftar tugas + toggle selesai
    └── pengaturan_page.dart   # Ganti password & profil
```

### Alur File

```
main.dart
  └── app.dart
        └── login_page.dart
              └── beranda_page.dart
                    ├── tambah_tugas_page.dart
                    ├── daftar_tugas_page.dart
                    └── pengaturan_page.dart
```

Semua halaman mengakses:
- `DatabaseHelper` → baca/tulis data tugas (SQLite)
- `AppState` → baca username/password (in-memory)

---

## 3. Alur Aplikasi

### 3.1 Flow Navigasi

```
┌───────────┐
│  main()   │
│ runApp()  │
└─────┬─────┘
      │
┌─────▼──────┐         ┌──────────────┐
│  LoginPage │ ──────► │  BerandaPage │ (pushReplacement)
│            │  login  │              │
└────────────┘         └──────┬───────┘
                              │
              ┌───────────────┼───────────────┐
              │               │               │
       ┌──────▼──────┐  ┌────▼─────┐  ┌──────▼──────┐
       │TambahTugas  │  │DaftarTgs │  │ Pengaturan  │
       │Page         │  │Page      │  │ Page        │
       │(push)       │  │(push)    │  │ (push)      │
       └─────────────┘  └──────────┘  └─────────────┘
              │               │               │
              └───────┬───────┘               │
                      │ (pop)                 │
                      │                       │
                ┌─────▼──────┐                │
                │ BerandaPage│◄───────────────┘
                │ setState() │
                └────────────┘

Logout: pushAndRemoveUntil → LoginPage
```

### 3.2 Login / Logout
- **Login:** `Navigator.pushReplacement` → BerandaPage (tidak bisa back)
- **Logout:** `Navigator.pushAndRemoveUntil` → LoginPage (bersihkan semua route)

### 3.3 Refresh Dashboard
Setelah balik dari page lain, Beranda panggil `_loadTasks()` → baca ulang dari SQLite → `setState`.

---

## 4. Halaman & Fitur

### 4.1 Login Page (`login_page.dart`)

**Deskripsi:** Halaman pertama saat aplikasi dibuka.

**Fitur:**
- Gradient background biru (`#2563EB` → `#1D4ED8`)
- Container ikon & judul aplikasi
- Card putih berisi form login
- Input username dengan icon person
- Input password dengan toggle visibility
- Loading state (CircularProgressIndicator) 800ms delay
- Validasi: jika salah → Snackbar floating merah
- `SingleChildScrollView` → tidak overflow saat keyboard muncul

**Widget:**
| Widget | Fungsi |
|--------|--------|
| `Container` + `BoxDecoration(gradient)` | Background gradient |
| `SafeArea` | Hindari notch/status bar |
| `SingleChildScrollView` | Scroll saat keyboard |
| `TextField` + `prefixIcon` | Input dengan icon |
| `IconButton` + `suffixIcon` | Toggle visibility password |
| `ElevatedButton` | Tombol login |
| `CircularProgressIndicator` | Loading spinner |

---

### 4.2 Beranda / Dashboard (`beranda_page.dart`)

**Deskripsi:** Halaman utama setelah login.

**Fitur:**
- AppBar biru dengan ikon logout
- **Statistik:** 2 card (Selesai / Belum) dengan icon & angka
- **Bar Chart:** Grafik tugas per deadline (CustomPaint)
- **Menu Cepat:** Grid 2×2 (Tugas Penting, Tugas Biasa, Daftar Tugas, Pengaturan)
- Setiap menu → `Navigator.push` → await → `_loadTasks()` refresh

**Widget:**
| Widget | Fungsi |
|--------|--------|
| `ListView` | Scrollable content |
| `_StatCard` | Card statistik (color-coded) |
| `_BarChart` | Bar chart per deadline |
| `_MenuCard` | Card menu dengan icon container |
| `GridView.count` | Grid 2 kolom |
| `CustomPaint` + `_GridPainter` | Grid lines chart |
| `Stack` + `Positioned` | Stacked bar (total + selesai) |

---

### 4.3 Tambah Tugas (`tambah_tugas_page.dart`)

**Deskripsi:** Form untuk menambahkan tugas baru.

**Fitur:**
- Satu halaman untuk Tugas Penting (merah) dan Tugas Biasa (hijau)
- **Date Picker:** `showDatePicker` → pilih deadline
- Input judul (wajib) dengan icon
- Input deskripsi (opsional) multiline
- Validasi: judul & tanggal harus diisi
- Simpan → `DatabaseHelper.insertTask()` → `Navigator.pop`
- Tombol "<< Kembali" → `Navigator.pop`

**Widget:**
| Widget | Fungsi |
|--------|--------|
| `InkWell` + `Container` | Date picker row |
| `showDatePicker` | Dialog kalender |
| `TextField` | Judul & deskripsi |
| `ElevatedButton` (warna aksen) | Tombol simpan |
| `OutlinedButton` | Tombol kembali |

---

### 4.4 Daftar Tugas (`daftar_tugas_page.dart`)

**Deskripsi:** Menampilkan semua tugas yang tersimpan.

**Fitur:**
- AppBar dengan progress bar di bottom
- Jika kosong → empty state (icon + teks)
- List tugas dengan card per item
- **Custom checkbox** (`AnimatedContainer`) → toggle selesai
- Update SQLite → `DatabaseHelper.updateTask()`
- Indikator prioritas: aksen merah (penting) / hijau (biasa)
- Garis vertikal samping sebagai aksen warna
- Arrow icon di kanan

**Widget:**
| Widget | Fungsi |
|--------|--------|
| `ListView.builder` | List dinamis |
| `_TaskCard` | Card per tugas |
| `AnimatedContainer` | Custom checkbox animasi |
| `LinearProgressIndicator` | Progress bar di AppBar |
| `GestureDetector` | Tap untuk toggle |

---

### 4.5 Pengaturan (`pengaturan_page.dart`)

**Deskripsi:** Halaman pengaturan akun.

**Fitur:**
- **Ganti Password:** 2 field (password lama + baru) dengan spacing
- Validasi: password lama harus cocok, baru tidak boleh kosong
- Snackbar sukses/gagal
- **Profil:** Avatar, Nama, NIM
- **Divider** pemisah antar section

**Widget:**
| Widget | Fungsi |
|--------|--------|
| `TextField` + `obscureText` | Input password |
| `ElevatedButton` | Tombol ganti password |
| `CircleAvatar` | Avatar profil |
| `Divider` | Separator |

---

## 5. Model Data

### 5.1 Task (`models/task.dart`)

```dart
class Task {
  int? id;              // auto-increment dari SQLite
  String title;         // judul tugas (wajib)
  String description;   // deskripsi (opsional)
  String deadline;      // format: YYYY-MM-DD
  bool isImportant;     // true = penting, false = biasa
  bool isDone;          // status selesai
}
```

**Method:**
| Method | Fungsi |
|--------|--------|
| `toMap()` | Konversi ke Map untuk SQLite |
| `Task.fromMap()` | Buat Task dari Map SQLite |

### 5.2 AppState (`state/app_state.dart`)

```dart
class AppState {
  static String username = 'user';
  static String password = 'user';
}
```

- Static field untuk login credential (in-memory)
- Password bisa diubah dari halaman Pengaturan

### 5.3 Database Helper (`state/database_helper.dart`)

**Pattern:** Singleton

```dart
DatabaseHelper.instance     // akses global
```

**Method:**
| Method | SQL | Fungsi |
|--------|-----|--------|
| `insertTask(Task)` | INSERT | Simpan tugas baru |
| `getAllTasks()` | SELECT * ORDER BY deadline | Ambil semua tugas |
| `updateTask(Task)` | UPDATE SET ... WHERE id = | Update status selesai |
| `deleteTask(int id)` | DELETE WHERE id = | Hapus tugas |

**Struktur Tabel:**
```sql
CREATE TABLE tasks (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT NOT NULL,
  description TEXT NOT NULL,
  deadline    TEXT NOT NULL,
  isImportant INTEGER NOT NULL,
  isDone      INTEGER NOT NULL DEFAULT 0
);
```

- `isImportant` dan `isDone` disimpan sebagai INTEGER (0/1)
- File database: `agenda_nusantara.db` di path database HP

---

## 6. State Management

### Konsep
Aplikasi menggunakan **static class** + **`setState`** — tanpa Provider/Riverpod.

### Alur Data
```
SQLite (.db file)
    ↑ read / ↓ write
DatabaseHelper (singleton)
    ↑
BerandaPage ── baca di initState, refresh via _loadTasks()
TambahTugas  ── insertTask() lalu pop
DaftarTugas  ── load di initState, updateTask() lalu reload
```

### Refresh Antar Halaman
```dart
// BerandaPage: setelah navigasi
onTap: () async {
  await Navigator.push(context, MaterialPageRoute(...));
  _loadTasks();  // baca ulang dari SQLite
};
```

### Kenapa Tanpa Provider?
- Flow linear: push page → ubah data → pop → refresh
- Tidak perlu real-time sync antar halaman
- 0 dependency tambahan selain Flutter SDK + sqflite

---

## 7. Theme & Styling

### Tema Global (`app.dart`)
```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Color(0xFF2563EB),  // biru
  brightness: Brightness.light,
),
useMaterial3: true,
```

### Komponen Tema
| Komponen | Styling |
|----------|---------|
| AppBar | Biru solid, title center, no elevation |
| Input | Filled background grey[50], border radius 12, focus border biru |
| Button | Biru, border radius 12, padding vertikal 16 |
| Card | White, border radius 16, border grey[200], no elevation |
| Font | Poppins (jika tersedia) |

---

## 8. Grafik (Bar Chart)

### Cara Kerja
1. Grouping: `Map<String, int>` → deadline → jumlah tugas
2. Sorting: urut ascending berdasarkan tanggal
3. Bar height: proporsional terhadap `maxCount`
4. Stack: biru transparan (total) + hijau di atas (selesai)
5. Grid lines: CustomPainter horizontal per integer

### Komponen Chart
| Bagian | Widget | Warna |
|--------|--------|-------|
| Bar total | `Container` | Biru `#2563EB` 15% opacity |
| Bar selesai | `Container` (Positioned) | Hijau |
| Grid lines | `CustomPainter` | Grey 200 |
| Label angka | `Text` di atas bar | Grey 700 |
| Label tanggal | `Text` di bawah bar | Grey 500 (format MM-DD) |
| Legend | Row + Container | Biru, Hijau, Orange |

### Empty State
Jika belum ada tugas → card dengan teks "Belum ada data tugas"

---

## 9. Keamanan & Validasi

### Login
| Skenario | Response |
|----------|----------|
| Username/password benar | Navigasi ke Beranda |
| Username/password salah | Snackbar merah floating |
| Loading | Button disabled + spinner |

### Tambah Tugas
| Skenario | Response |
|----------|----------|
| Judul kosong | Snackbar "Lengkapi data" |
| Tanggal belum dipilih | Snackbar "Lengkapi data" |
| Semua terisi | Insert SQLite → pop |

### Ganti Password
| Skenario | Response |
|----------|----------|
| Password lama salah | Snackbar merah |
| Password baru kosong | Snackbar merah |
| Berhasil | Snackbar hijau |

---

## 10. Dependencies

### pubspec.yaml
```yaml
dependencies:
  flutter:  sdk: flutter
  cupertino_icons: ^1.0.8
  sqflite:  ^2.4.2   # SQLite untuk Flutter
  path:     ^1.9.1   # Manipulasi path file
```

**Total dependency: 2** (sqflite + path), sisanya Flutter SDK bawaan.

---

## 11. Cara Menjalankan

### Prasyarat
- Flutter SDK terinstal
- Emulator / device terhubung

### Langkah
```bash
# 1. Clone project
git clone <repo-url>

# 2. Masuk direktori
cd agenda_nusantara

# 3. Install dependencies
flutter pub get

# 4. Jalankan
flutter run
```

### Login Default
| Field | Nilai |
|-------|-------|
| Username | `user` |
| Password | `user` |

---

## 12. Ringkasan

| Aspek | Detail |
|-------|--------|
| **Arsitektur** | Static class + setState |
| **Database** | SQLite (sqflite) |
| **UI Framework** | Flutter Material 3 |
| **Jumlah Halaman** | 5 (Login, Beranda, Tambah Tugas, Daftar Tugas, Pengaturan) |
| **Model** | 1 (Task) |
| **Dependency Tambahan** | 2 (sqflite, path) |
| **Penyimpanan** | Permanen (SQLite .db) |
| **Backend** | Tidak ada (100% offline) |
