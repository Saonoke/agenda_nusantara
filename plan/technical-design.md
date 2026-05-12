# Technical Design — Agenda Nusantara

## Ringkasan
Dokumen ini membahas bagaimana setiap fitur dalam Agenda Nusantara dirancang dan diimplementasikan, termasuk widget, library, dan pola yang digunakan.

---

## 1. Model Data — `Task`

### Widget / Tools
- **Class Dart** — `Task` adalah model data sederhana tanpa dependency framework

### Desain
```dart
class Task {
  String title;
  String description;
  String deadline;    // format: YYYY-MM-DD
  bool isImportant;
  bool isDone;
}
```

### Alasan
- Menggunakan `String` untuk deadline agar mudah ditampilkan & dikelompokkan
- `isImportant` untuk membedakan prioritas (penting vs biasa)
- `isDone` untuk tracking status selesai
- Static typing memudahkan refactor & autocomplete

---

## 2. State Management — `AppState`

### Widget / Tools
- **Static class** — tanpa state management library (Provider, Riverpod, dsb)

### Desain
```dart
class AppState {
  static String username = 'user';
  static String password = 'user';
  static List<Task> tasks = [];
}
```

### Alasan
- Aplikasi sederhana & offline — tidak perlu state management kompleks
- Static class bisa diakses dari mana saja tanpa dependency injection
- **Kelemahan:** data hilang saat aplikasi ditutup, tidak reactive (perlu `setState` manual)
- **Rekomendasi ke depan:** migrasi ke Provider/Riverpod + SQLite

---

## 3. Routing & Navigasi

### Widget / Tools
- **`Navigator.push()` / `Navigator.pushReplacement()`**
- **`MaterialPageRoute`**

### Flow Navigasi
```
LoginPage ──pushReplacement──→ BerandaPage
BerandaPage ──push──→ TambahTugasPage
BerandaPage ──push──→ DaftarTugasPage
BerandaPage ──push──→ PengaturanPage
BerandaPage ──pushAndRemoveUntil──→ LoginPage (logout)
```

### Refresh Dashboard
```dart
onTap: () async {
  await Navigator.push(context, MaterialPageRoute(...));
  setState(() {}); // refresh setelah kembali
}
```

### Alasan
- `Navigator.push` mempertahankan stack navigasi (bisa back)
- `pushReplacement` untuk login agar tidak bisa back ke login
- `pushAndRemoveUntil` untuk logout — bersihkan semua route
- `setState` setelah `await Navigator.push` memaksa rebuild dashboard

---

## 4. Tema & Styling — `ThemeData`

### Widget / Tools
- **`MaterialApp.theme`** — Material 3 dengan `ColorScheme.fromSeed`
- **`AppBarTheme`, `InputDecorationTheme`, `ElevatedButtonTheme`, `CardTheme`**

### Desain
```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF2563EB)),
  useMaterial3: true,
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey[50],
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Color(0xFF2563EB),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
)
```

### Alasan
- Material 3 memberikan tampilan modern secara default
- `ColorScheme.fromSeed()` otomatis generate skema warna dari satu warna seed
- Theme global menjaga konsistensi UI di semua halaman
- Input border 12px & button rounded 12px untuk tampilan yang lembut

---

## 5. Halaman Login — `LoginPage`

### Widget / Tools
- **`Scaffold`**
- **`Container`** dengan `BoxDecoration(gradient: LinearGradient)` — background gradient biru
- **`SafeArea`**
- **`SingleChildScrollView`** — mencegah overflow saat keyboard muncul
- **`TextField`** dengan `prefixIcon` & `suffixIcon` (toggle password)
- **`ElevatedButton`** dengan loading state

### Loading State
```dart
bool _isLoading = false;

void _login() async {
  setState(() => _isLoading = true);
  await Future.delayed(Duration(milliseconds: 800));
  // validasi & navigasi
  setState(() => _isLoading = false);
}
```

### Overflow Handling
```dart
SingleChildScrollView(
  padding: EdgeInsets.all(24),
  child: Column(...)
)
```

### Alasan
- `LinearGradient` memberikan visual yang menarik tanpa asset gambar
- `SingleChildScrollView` + `EdgeInsets.all(24)` memastikan form tidak terpotong keyboard
- Loading state memberikan feedback visual ke user

---

## 6. Dashboard — `BerandaPage`

### Widget / Tools
- **`Scaffold`** + **`AppBar`** dengan logout action
- **`ListView`** — scrollable content
- **`GridView.count`** — grid 2 kolom untuk menu
- **Widget `_StatCard`** — card statistik (selesai/belum)
- **Widget `_MenuCard`** — card menu dengan icon container

### Statistik
```dart
int get selesai => AppState.tasks.where((t) => t.isDone).length;
int get belum => AppState.tasks.where((t) => !t.isDone).length;
```

### Alasan
- `ListView` menggabungkan semua section dalam satu scroll
- `GridView` dengan `shrinkWrap: true` + `NeverScrollableScrollPhysics()` di dalam ListView
- Statistik dihitung real-time dari `AppState.tasks`

---

## 7. Bar Chart — Grafik Tugas per Deadline

### Widget / Tools
- **`CustomPaint`** + **`CustomPainter`** — garis grid horizontal
- **`Stack`** + **`Positioned`** — stacked bar (total + selesai)
- **`Container`** dengan tinggi proporsional — bar vertikal

### Cara Kerja
```dart
// 1. Group tasks by deadline
final grouped = <String, int>{};
for (final task in tasks) {
  grouped[task.deadline] = (grouped[task.deadline] ?? 0) + 1;
}

// 2. Sort by date
final entries = grouped.entries.toList()
  ..sort((a, b) => a.key.compareTo(b.key));

// 3. Hitung tinggi bar proporsional
final barHeight = (count / maxCount) * (chartHeight - 20);

// 4. Stack: background biru (total) + hijau di atasnya (selesai)
Stack(
  children: [
    Container(height: barHeight, color: blue.withOpacity(0.15)), // total
    Positioned(
      bottom: 0,
      child: Container(
        height: (doneCount / count) * barHeight,
        color: green,
      ), // selesai
    ),
  ],
)
```

### Grid Lines
```dart
class _GridPainter extends CustomPainter {
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i <= maxY; i++) {
      final y = chartHeight - (i / maxY) * (chartHeight - 20);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
}
```

### Alasan
- `CustomPaint` digunakan tanpa dependency tambahan (tidak perlu fl_chart)
- Stacked bar membandingkan total vs selesai per deadline
- `CustomPainter` untuk grid lines ringan & efisien
- Label sumbu X menampilkan `MM-DD` (substring dari YYYY-MM-DD)

---

## 8. Form Tambah Tugas — `TambahTugasPage`

### Widget / Tools
- **`ListView`** — form dalam scroll
- **`InkWell`** + **`Container`** — date picker custom
- **`showDatePicker`** — date picker dialog bawaan Flutter
- **`TextField`** — judul & deskripsi
- **`ElevatedButton`** + **`OutlinedButton`** — simpan & batal

### Validasi
```dart
void _simpan() {
  if (_titleController.text.isEmpty || _selectedDate.isEmpty) {
    ScaffoldMessenger.showSnackBar('Lengkapi data');
    return;
  }
  AppState.tasks.add(Task(...));
  Navigator.pop(context);
}
```

### Alasan
- `showDatePicker` bawaan Flutter, tidak perlu library eksternal
- Warna aksen (merah/hijau) berubah sesuai prioritas tugas
- `OutlinedButton` untuk batal tampil lebih ringan dari `TextButton`

---

## 9. Daftar Tugas — `DaftarTugasPage`

### Widget / Tools
- **`ListView.builder`** — performant untuk list dinamis
- **`Checkbox`** custom dengan `AnimatedContainer`
- **Widget `_TaskCard`** — card per tugas
- **`LinearProgressIndicator`** di AppBar bottom — progress bar

### Custom Checkbox
```dart
GestureDetector(
  onTap: () => onToggle(!task.isDone),
  child: AnimatedContainer(
    duration: Duration(milliseconds: 200),
    decoration: BoxDecoration(
      color: task.isDone ? color : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: task.isDone ? color : Colors.grey[400]!),
    ),
    child: task.isDone ? Icon(Icons.check, size: 16) : null,
  ),
)
```

### Alasan
- `AnimatedContainer` memberikan transisi halus saat toggle
- `ListView.builder` hanya build widget yang terlihat (efisien)
- Progress bar di AppBar memberikan visual progress keseluruhan
- Empty state dengan icon & pesan jika belum ada tugas

---

## 10. Pengaturan — `PengaturanPage`

### Widget / Tools
- **`ListView`** — scroll content
- **`Container`** dengan border — card sections (profil, keamanan, about)
- **`CircleAvatar`** — foto profil placeholder
- **`TextField`** dengan toggle visibility — form password
- **`SnackBar`** — feedback sukses/gagal

### Validasi Password
```dart
void _gantiPassword() {
  if (_oldPassController.text != AppState.password) {
    // snackbar error
    return;
  }
  if (_newPassController.text.isEmpty) {
    // snackbar error
    return;
  }
  AppState.password = _newPassController.text;
  // snackbar sukses
}
```

### Alasan
- Layout terbagi dalam card-card terpisah untuk grouping visual
- Validasi password lama sebelum mengganti
- Toggle visibility pada input password

---

## 11. Bar Chart Detail — `_BarChart`

### Widget / Tools
- **`CustomPaint`** — `_GridPainter` untuk garis grid horizontal
- **`Row`** dengan `Expanded` — bar otomatis terdistribusi merata
- **`Stack`** — overlay bar selesai di atas bar total
- **`Container`** — bar dengan `BorderRadius`

### Komponen
| Elemen | Widget | Fungsi |
|--------|--------|--------|
| Grid lines | `CustomPainter` | Garis horizontal sebagai referensi sumbu Y |
| Bar background | `Container` | Warna biru transparan — total tugas |
| Bar selesai | `Container (Positioned)` | Warna hijau — tugas selesai |
| Label angka | `Text` | Di atas setiap bar |
| Label tanggal | `Text` | Di bawah setiap bar |
| Legend | Row + Container | Indikator warna & keterangan |

### Sumbu
- **Sumbu X (horizontal):** Deadline tugas (format MM-DD), diurutkan ascending
- **Sumbu Y (vertikal):** Jumlah tugas, dengan grid line setiap integer

---

## 12. Struktur Folder & Navigasi

### Folder
```
lib/
├── main.dart              # Entry: hanya runApp()
├── app.dart              # Theme & MaterialApp
├── models/
│   └── task.dart         # Model data
├── state/
│   └── app_state.dart    # State static
└── pages/                # 5 halaman
    ├── login_page.dart
    ├── beranda_page.dart
    ├── tambah_tugas_page.dart
    ├── daftar_tugas_page.dart
    └── pengaturan_page.dart
```

### Alasan Pemisahan
- **`models/`** — struktur data murni, tanpa logika UI
- **`state/`** — state management terpusat
- **`pages/`** — setiap halaman file terpisah, mudah maintenance
- **`main.dart`** — hanya entry point (clean)

---

## Ringkasan Widget & Tools

| Fitur | Widget / Tool Utama | Dependency |
|-------|-------------------|------------|
| Model data | `class Task` | None |
| State management | `static class AppState` | None |
| Navigasi | `Navigator.push/pushReplacement` | Flutter SDK |
| Theme | `ThemeData` + `ColorScheme.fromSeed` | Flutter SDK |
| Gradient | `LinearGradient` | Flutter SDK |
| Overflow | `SingleChildScrollView` | Flutter SDK |
| Date picker | `showDatePicker` | Flutter SDK |
| Bar chart | `CustomPaint` + `Row` + `Stack` | Flutter SDK |
| Grid chart lines | `CustomPainter` | Flutter SDK |
| Loading state | `Future.delayed` + `CircularProgressIndicator` | Flutter SDK |
| Snackbar | `ScaffoldMessenger.showSnackBar` | Flutter SDK |
| Progress bar | `LinearProgressIndicator` | Flutter SDK |
| Custom checkbox | `AnimatedContainer` | Flutter SDK |
| Toggle password | `IconButton` + boolean state | Flutter SDK |
| Empty state | `Icon` + `Text` | Flutter SDK |
| **Total dependency tambahan** | **0** | Hanya Flutter SDK |

---

> **Catatan:** Aplikasi ini dibangun tanpa dependency pihak ketiga — semua widget menggunakan Flutter SDK bawaan.
