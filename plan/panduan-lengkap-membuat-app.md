# Panduan Lengkap Membuat Aplikasi Agenda Nusantara dari Nol

## 📋 Daftar Isi
1. Setup Project
2. Struktur Folder
3. Model Data (Task)
4. State Management (AppState)
5. Database SQLite (DatabaseHelper)
6. Tema Global (app.dart)
7. Halaman Login
8. Halaman Beranda (Dashboard + Chart)
9. Halaman Tambah Tugas
10. Halaman Daftar Tugas
11. Halaman Pengaturan
12. Cara Menjalankan

---

## 1. Setup Project

### 1.1 Buat Project Baru
```bash
flutter create agenda_nusantara
cd agenda_nusantara
code .  # buka di VS Code
```

### 1.2 Tambah Dependencies
Buka `pubspec.yaml`, di bagian `dependencies` tambahin:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  sqflite: ^2.4.2
  path: ^1.9.1
```

Lalu install:
```bash
flutter pub get
```

### 1.3 Buat Struktur Folder
Di dalam `lib/`, buat folder:

```
lib/
├── main.dart         (akan dibuat otomatis)
├── app.dart          (kita buat)
├── models/           (folder baru)
├── state/            (folder baru)
└── pages/            (folder baru)
```

Cara buat folder (PowerShell):
```bash
New-Item -Force -ItemType Directory -Path lib/models, lib/state, lib/pages
```

---

## 2. Buat File Satu per Satu

Sekarang kita buat semua file dari awal.

---

### 2.1 Model: `lib/models/task.dart`

File ini berisi struktur data tugas.

```dart
class Task {
  int? id;              // primary key dari SQLite
  String title;         // judul tugas
  String description;   // deskripsi tugas
  String deadline;      // deadline (format YYYY-MM-DD)
  bool isImportant;     // prioritas (true = penting, false = biasa)
  bool isDone;          // status selesai

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.isImportant,
    this.isDone = false,
  });

  // Konversi Task → Map (untuk INSERT/UPDATE ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline,
      'isImportant': isImportant ? 1 : 0,   // bool → int (SQLite ga punya bool)
      'isDone': isDone ? 1 : 0,
    };
  }

  // Konversi Map → Task (untuk SELECT dari SQLite)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      deadline: map['deadline'] as String,
      isImportant: (map['isImportant'] as int) == 1,  // int → bool
      isDone: (map['isDone'] as int) == 1,
    );
  }
}
```

**Penjelasan:**
- `toMap()` dipanggil saat kita mau INSERT atau UPDATE data ke SQLite
- `Task.fromMap()` dipanggil saat kita SELECT data dari SQLite
- `isImportant` dan `isDone` disimpan sebagai INTEGER (0/1) karena SQLite tidak punya tipe data boolean
- `id` nullable karena untuk tugas baru, id akan di-generate oleh SQLite

---

### 2.2 State: `lib/state/app_state.dart`

File ini nyimpen data statis (username & password login).

```dart
class AppState {
  static String username = 'user';
  static String password = 'user';
}
```

**Kenapa static?** Biar bisa diakses dari mana saja tanpa Provider atau context. Tinggal panggil `AppState.username`.

---

### 2.3 Database: `lib/state/database_helper.dart`

File ini yang mengatur semua operasi SQLite.

```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseHelper {
  // --- SINGLETON PATTERN ---
  // Cuma ada 1 instance di seluruh aplikasi
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;  // menyimpan koneksi database

  DatabaseHelper._init();  // private constructor

  // --- GETTER DATABASE ---
  // Kalau database belum terbuka, buka dulu
  // Kalau udah, pake yang udah ada
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agenda_nusantara.db');
    return _database!;
  }

  // --- INISIALISASI DATABASE ---
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();      // dapatkan path folder database
    final path = join(dbPath, filePath);           // gabung folder + nama file
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,                         // panggil ini kalau database belum ada
    );
  }

  // --- MEMBUAT TABEL ---
  // Fungsi ini cuma dipanggil SATU KALI seumur hidup aplikasi
  // (saat pertama kali database dibuat)
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        isImportant INTEGER NOT NULL,
        isDone INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // --- CRUD: CREATE ---
  Future<int> insertTask(Task task) async {
    final db = await database;
    // .toMap() lalu hapus 'id' karena SQLite auto-generate
    return await db.insert('tasks', task.toMap()..remove('id'));
  }

  // --- CRUD: READ ALL ---
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'deadline ASC');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // --- CRUD: UPDATE ---
  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',        // cari berdasarkan id
      whereArgs: [task.id],   // ganti ? dengan id
    );
  }

  // --- CRUD: DELETE ---
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
```

**Penjelasan detail:**

| Konsep | Penjelasan |
|--------|------------|
| **Singleton** | `static final instance` — cuma satu objek `DatabaseHelper` di seluruh app |
| **`_initDB()`** | Cari path database → buka koneksi → kalau belum ada, panggil `_createDB()` |
| **`_createDB()`** | Eksekusi SQL CREATE TABLE — cuma sekali |
| **`insertTask()`** | `..remove('id')` karena id auto-increment, gak perlu dikirim |
| **`getAllTasks()`** | `orderBy: 'deadline ASC'` — diurutkan dari deadline terdekat |
| **`query()`** | SELECT, `insert()` → INSERT, `update()` → UPDATE, `delete()` → DELETE |

**Struktur tabel:**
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

---

### 2.4 Entry Point: `lib/main.dart`

Ini titik masuk aplikasi. Cuma 3 baris.

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  runApp(AgendaNusantaraApp());
}
```

- `runApp()` — fungsi bawaan Flutter untuk menjalankan aplikasi
- `AgendaNusantaraApp()` — root widget aplikasi (dari `app.dart`)

---

### 2.5 Tema: `lib/app.dart`

Mengatur tema global (warna, font, style button, dll).

```dart
import 'package:flutter/material.dart';
import 'pages/login_page.dart';

class AgendaNusantaraApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agenda Nusantara',
      debugShowCheckedModeBanner: false,        // hilangkan banner DEBUG
      theme: ThemeData(
        // --- WARNA ---
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),   // biru sebagai warna dasar
          brightness: Brightness.light,
        ),
        useMaterial3: true,                      // pakai gaya Material 3

        // --- APPBAR ---
        appBarTheme: AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),

        // --- INPUT TEXT ---
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF2563EB), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),

        // --- TOMBOL ---
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),

        // --- CARD ---
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey[200]!),
          ),
        ),
      ),
      home: LoginPage(),  // halaman pertama yang muncul
    );
  }
}
```

**Penjelasan tiap bagian tema:**

| Bagian | Fungsi | Efek |
|--------|--------|------|
| `ColorScheme.fromSeed()` | Generate warna tema dari 1 warna seed | Semua komponen otomatis punya warna senada |
| `AppBarTheme` | Style semua AppBar | Biru, tulisan putih, center title |
| `InputDecorationTheme` | Style semua TextField | Border radius 12, background abu terang, fokus border biru |
| `ElevatedButtonTheme` | Style semua tombol | Biru, rounded 12, padding 16 |
| `CardTheme` | Style semua Card | Border abu, radius 16, tanpa bayangan |

---

### 2.6 Halaman Login: `lib/pages/login_page.dart`

Halaman pertama yang dilihat user.

```dart
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'beranda_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // --- STATE ---
  final _userController = TextEditingController();  // input username
  final _passController = TextEditingController();  // input password
  bool _isLoading = false;                          // status loading
  bool _obscurePass = true;                         // password tersembunyi?

  // --- FUNGSI LOGIN ---
  void _login() async {
    setState(() => _isLoading = true);              // tampilkan loading
    await Future.delayed(Duration(milliseconds: 800)); // simulasi delay

    // Cek username & password
    if (_userController.text == AppState.username &&
        _passController.text == AppState.password) {
      // Berhasil → pindah ke Beranda
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BerandaPage()),
      );
    } else {
      // Gagal → tampilkan error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Username atau password salah'),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);  // hilangkan loading
  }

  // --- BUILD UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Background gradient biru
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
          ),
        ),
        child: SafeArea(  // hindari notch/status bar
          child: Center(
            child: SingleChildScrollView(  // biar bisa scroll pas keyboard muncul
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- IKON APLIKASI ---
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 48,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  SizedBox(height: 24),
                  // --- JUDUL ---
                  Text(
                    'Agenda Nusantara',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kelola tugasmu dengan mudah',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: 48),

                  // --- CARD FORM LOGIN ---
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Masuk', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Silakan login untuk melanjutkan',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                        SizedBox(height: 24),

                        // --- INPUT USERNAME ---
                        TextField(
                          controller: _userController,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        SizedBox(height: 16),

                        // --- INPUT PASSWORD ---
                        TextField(
                          controller: _passController,
                          obscureText: _obscurePass,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePass
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePass = !_obscurePass),
                            ),
                          ),
                        ),
                        SizedBox(height: 24),

                        // --- TOMBOL LOGIN ---
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              disabledBackgroundColor:
                                  const Color(0xFF2563EB).withValues(alpha: 0.6),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text('Login'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

**Step by step login:**
1. User input username & password
2. Klik Login → `_isLoading = true` → button disable + spinner muncul
3. Delay 800ms (simulasi proses)
4. Cek: `username == 'user' && password == 'user'`
5. ✅ Berhasil → `Navigator.pushReplacement` ke BerandaPage
6. ❌ Gagal → Snackbar "Username atau password salah"
7. `_isLoading = false`

---

### 2.7 Halaman Beranda: `lib/pages/beranda_page.dart`

Ini halaman utama setelah login, paling kompleks karena ada statistik, chart, dan grid menu.

```dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../state/database_helper.dart';
import 'login_page.dart';
import 'tambah_tugas_page.dart';
import 'daftar_tugas_page.dart';
import 'pengaturan_page.dart';

class BerandaPage extends StatefulWidget {
  @override
  _BerandaPageState createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  List<Task> _tasks = [];                              // data tugas dari SQLite
  int get selesai => _tasks.where((t) => t.isDone).length;
  int get belum => _tasks.where((t) => !t.isDone).length;

  @override
  void initState() {
    super.initState();
    _loadTasks();  // baca data dari SQLite saat halaman pertama dibuka
  }

  // --- BACA DATA DARI SQLITE ---
  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();
    setState(() => _tasks = tasks);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Beranda'),
        actions: [
          // --- TOMBOL LOGOUT ---
          IconButton(
            icon: Icon(Icons.logout_rounded),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginPage()),
                (route) => false,  // hapus semua route sebelumnya
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // ========== SECTION: RINGKASAN ==========
          Text('Ringkasan Tugas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatCard(
                icon: Icons.check_circle_rounded,
                label: 'Selesai', value: '$selesai', color: Colors.green,
              )),
              SizedBox(width: 12),
              Expanded(child: _StatCard(
                icon: Icons.pending_rounded,
                label: 'Belum', value: '$belum', color: Colors.orange,
              )),
            ],
          ),
          SizedBox(height: 24),

          // ========== SECTION: CHART ==========
          Text('Grafik Tugas per Deadline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 16),
          _BarChart(tasks: _tasks),
          SizedBox(height: 24),

          // ========== SECTION: MENU CEPAT ==========
          Text('Menu Cepat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              _MenuCard(
                icon: Icons.priority_high_rounded, label: 'Tugas Penting',
                color: Colors.red,
                onTap: () async {
                  await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TambahTugasPage(isImportant: true)));
                  _loadTasks();  // refresh data setelah balik
                },
              ),
              _MenuCard(
                icon: Icons.list_alt_rounded, label: 'Tugas Biasa',
                color: Colors.green,
                onTap: () async {
                  await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TambahTugasPage(isImportant: false)));
                  _loadTasks();
                },
              ),
              _MenuCard(
                icon: Icons.task_alt_rounded, label: 'Daftar Tugas',
                color: colorScheme.primary,
                onTap: () async {
                  await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DaftarTugasPage()));
                  _loadTasks();
                },
              ),
              _MenuCard(
                icon: Icons.settings_rounded, label: 'Pengaturan',
                color: Colors.grey[600]!,
                onTap: () async {
                  await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PengaturanPage()));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== WIDGET: STAT CARD ====================
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon, required this.label,
    required this.value, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.grey[900])),
          SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      ),
    );
  }
}

// ==================== WIDGET: MENU CARD ====================
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              SizedBox(height: 12),
              Text(label, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey[700])),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== WIDGET: BAR CHART ====================
class _BarChart extends StatelessWidget {
  final List<Task> tasks;
  const _BarChart({required this.tasks});

  @override
  Widget build(BuildContext context) {
    // --- EMPTY STATE ---
    if (tasks.isEmpty) {
      return Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Center(child: Text('Belum ada data tugas',
            style: TextStyle(color: Colors.grey[400], fontSize: 14))),
      );
    }

    // --- GROUPING: deadline → jumlah tugas ---
    final grouped = <String, int>{};
    for (final task in tasks) {
      grouped[task.deadline] = (grouped[task.deadline] ?? 0) + 1;
    }

    // --- SORT BY DATE ---
    final entries = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxCount = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    const chartHeight = 160.0;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Legend
          Row(children: [
            _Legend(color: Color(0xFF2563EB), label: 'Jumlah Tugas'),
            SizedBox(width: 16),
            _Legend(color: Colors.green, label: 'Selesai'),
            SizedBox(width: 16),
            _Legend(color: Colors.orange, label: 'Belum'),
          ]),
          SizedBox(height: 20),

          // Chart area
          SizedBox(
            height: chartHeight + 30,
            child: CustomPaint(
              size: Size(double.infinity, chartHeight + 30),
              painter: _GridPainter(maxY: maxCount, chartHeight: chartHeight, gridColor: Colors.grey[200]!),
              child: Padding(
                padding: EdgeInsets.only(left: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(entries.length, (i) {
                    final date = entries[i].key;
                    final count = entries[i].value;
                    final barHeight = (count / maxCount) * (chartHeight - 20);
                    final doneCount = tasks
                        .where((t) => t.deadline == date && t.isDone)
                        .length;

                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Label angka di atas bar
                          Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                          SizedBox(height: 4),
                          // Stacked bar
                          Stack(
                            children: [
                              // Bar background (total)
                              Container(
                                width: 32,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: Color(0xFF2563EB).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              // Bar hijau di atas (selesai)
                              if (doneCount > 0)
                                Positioned(
                                  bottom: 0, left: 0, right: 0,
                                  child: Container(
                                    height: (doneCount / count) * barHeight,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 8),
                          // Label tanggal di bawah bar
                          Text(date.substring(5), style: TextStyle(fontSize: 9, color: Colors.grey[500])),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== CUSTOM PAINTER: GRID LINES ====================
class _GridPainter extends CustomPainter {
  final int maxY;
  final double chartHeight;
  final Color gridColor;

  _GridPainter({required this.maxY, required this.chartHeight, required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = gridColor..strokeWidth = 0.5;
    for (var i = 0; i <= maxY; i++) {
      final y = chartHeight - (i / maxY) * (chartHeight - 20);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== WIDGET: LEGEND ====================
class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      ],
    );
  }
}
```

**Cara kerja chart step by step:**
1. Grouping: Iterasi semua tugas → `Map<deadline, count>`
2. Sorting: Urutkan entry berdasarkan tanggal (ascending)
3. Hitung `maxCount` untuk proporsi tinggi bar
4. Untuk setiap deadline:
   - Tinggi bar = `(count / maxCount) * (chartHeight - 20)`
   - Stack: bar biru transparan (total) + bar hijau (selesai)
5. Grid lines: `CustomPainter` gambar garis horizontal
6. Label: angka di atas bar, tanggal (MM-DD) di bawah bar

---

### 2.8 Halaman Tambah Tugas: `lib/pages/tambah_tugas_page.dart`

```dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../state/database_helper.dart';

class TambahTugasPage extends StatefulWidget {
  final bool isImportant;
  TambahTugasPage({required this.isImportant});

  @override
  _TambahTugasPageState createState() => _TambahTugasPageState();
}

class _TambahTugasPageState extends State<TambahTugasPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedDate = '';

  // --- DATE PICKER ---
  void _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  // --- SIMPAN KE SQLITE ---
  Future<void> _simpan() async {
    // Validasi
    if (_titleController.text.isEmpty || _selectedDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lengkapi data'), backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }

    // Insert ke SQLite
    await DatabaseHelper.instance.insertTask(
      Task(
        title: _titleController.text,
        description: _descController.text,
        deadline: _selectedDate,
        isImportant: widget.isImportant,
      ),
    );
    Navigator.pop(context);  // kembali ke Beranda
  }

  Color get _accentColor => widget.isImportant ? Colors.red : Colors.green;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isImportant ? 'Tugas Penting' : 'Tugas Biasa')),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Card form
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.isImportant ? Icons.priority_high_rounded : Icons.list_alt_rounded,
                        color: _accentColor, size: 22),
                  ),
                  SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Detail Tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[900])),
                    Text('Isi informasi tugas dengan lengkap', style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                  ]),
                ]),
                SizedBox(height: 24),

                // Date picker
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50], borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(children: [
                      Icon(Icons.calendar_today_rounded, color: _accentColor, size: 20),
                      SizedBox(width: 12),
                      Text(_selectedDate.isEmpty ? 'Pilih Tanggal Deadline' : _selectedDate,
                          style: TextStyle(fontSize: 15, color: _selectedDate.isEmpty ? Colors.grey[500] : Colors.grey[900])),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey[400]),
                    ]),
                  ),
                ),
                SizedBox(height: 16),

                // Input judul
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: 'Judul Tugas', prefixIcon: Icon(Icons.title_rounded)),
                ),
                SizedBox(height: 16),

                // Input deskripsi
                TextField(
                  controller: _descController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    prefixIcon: Padding(padding: EdgeInsets.only(bottom: 60), child: Icon(Icons.description_outlined)),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Tombol simpan
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _simpan,
              style: ElevatedButton.styleFrom(backgroundColor: _accentColor),
              child: Text('Simpan'),
            ),
          ),
          SizedBox(height: 12),

          // Tombol kembali
          SizedBox(width: double.infinity, height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey[600],
                side: BorderSide(color: Colors.grey[300]!),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('<< Kembali'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**Flow tambah tugas:**
1. User pilih tanggal → `showDatePicker()` → format `YYYY-MM-DD`
2. User isi judul & deskripsi
3. Klik Simpan:
   - Validasi: judul & tanggal wajib
   - ✅ Lanjut → `DatabaseHelper.insertTask()` → `Navigator.pop()`
   - ❌ Gagal → Snackbar error
4. Balik ke Beranda → `_loadTasks()` (di Beranda) baca ulang dari SQLite → dashboard update

---

### 2.9 Halaman Daftar Tugas: `lib/pages/daftar_tugas_page.dart`

```dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../state/database_helper.dart';

class DaftarTugasPage extends StatefulWidget {
  @override
  _DaftarTugasPageState createState() => _DaftarTugasPageState();
}

class _DaftarTugasPageState extends State<DaftarTugasPage> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Baca dari SQLite
  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();
    setState(() => _tasks = tasks);
  }

  // Toggle status selesai
  Future<void> _toggleTask(Task task) async {
    task.isDone = !task.isDone;
    await DatabaseHelper.instance.updateTask(task);
    _loadTasks();  // reload list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Tugas'),
        // Progress bar di appbar
        bottom: _tasks.isNotEmpty
            ? PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: _tasks.where((t) => t.isDone).length / _tasks.length,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation(Colors.green[300]),
                ),
              )
            : null,
      ),
      body: _tasks.isEmpty
          // Empty state
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.task_alt_rounded, size: 64, color: Colors.grey[300]),
              SizedBox(height: 16),
              Text('Belum ada tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey[400])),
              SizedBox(height: 6),
              Text('Tambahkan tugas dari halaman Beranda', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
            ]))
          // List tugas
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return _TaskCard(task: task, onToggle: () => _toggleTask(task));
              },
            ),
    );
  }
}

// Widget card per tugas
class _TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;

  const _TaskCard({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final color = task.isImportant ? Colors.red : Colors.green;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          // Custom checkbox
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: task.isDone ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: task.isDone ? color : Colors.grey[400]!, width: 2),
              ),
              child: task.isDone ? Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
          ),
          SizedBox(width: 14),

          // Garis aksen
          Container(width: 3, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(2))),
          SizedBox(width: 14),

          // Konten
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                color: Colors.grey[900], decoration: task.isDone ? TextDecoration.lineThrough : null)),
            SizedBox(height: 4),
            Row(children: [
              Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey[500]),
              SizedBox(width: 4),
              Text(task.deadline, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              if (task.description.isNotEmpty) ...[
                SizedBox(width: 12),
                Expanded(child: Text(task.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]), overflow: TextOverflow.ellipsis)),
              ],
            ]),
          ])),

          // Arrow
          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color),
        ],
      ),
    );
  }
}
```

---

### 2.10 Halaman Pengaturan: `lib/pages/pengaturan_page.dart`

```dart
import 'package:flutter/material.dart';
import '../state/app_state.dart';

class PengaturanPage extends StatefulWidget {
  @override
  _PengaturanPageState createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();

  void _gantiPassword() {
    // Validasi password lama
    if (_oldPassController.text != AppState.password) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password lama salah'), backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }
    if (_newPassController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password baru tidak boleh kosong'), backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }
    // Simpan password baru
    setState(() {
      AppState.password = _newPassController.text;
    });
    _oldPassController.clear();
    _newPassController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Password berhasil diganti'), backgroundColor: Colors.green[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pengaturan')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            // Form ganti password
            TextField(
              controller: _oldPassController,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Password Saat Ini'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _newPassController,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Password Baru'),
            ),
            SizedBox(height: 24),
            ElevatedButton(onPressed: _gantiPassword, child: Text('Ganti Password')),
            SizedBox(height: 32),
            Divider(height: 1),

            // Profil
            SizedBox(height: 24),
            Center(child: Column(children: [
              CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
              SizedBox(height: 8),
              Text('Nama: Krisna Andika Wijaya', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('NIM: 2241720118'),
              Text('DEVELOPER APLIKASI',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            ])),
          ],
        ),
      ),
    );
  }
}
```

---

## 3. Jalankan Aplikasi

```bash
flutter clean
flutter pub get
flutter run
```

**Login:**
| Field | Nilai |
|-------|-------|
| Username | `user` |
| Password | `user` |

---

## 4. Ringkasan File & Ukuran

| No | File | Baris | Fungsi |
|----|------|-------|--------|
| 1 | `pubspec.yaml` | 91 | Konfigurasi project + dependencies |
| 2 | `lib/main.dart` | 6 | Entry point |
| 3 | `lib/app.dart` | 63 | Tema global |
| 4 | `lib/models/task.dart` | 39 | Model data |
| 5 | `lib/state/app_state.dart` | 5 | Login credential |
| 6 | `lib/state/database_helper.dart` | 61 | SQLite CRUD |
| 7 | `lib/pages/login_page.dart` | 199 | Halaman login |
| 8 | `lib/pages/beranda_page.dart` | 453 | Dashboard + chart |
| 9 | `lib/pages/tambah_tugas_page.dart` | 206 | Form tambah tugas |
| 10 | `lib/pages/daftar_tugas_page.dart` | 174 | Daftar tugas |
| 11 | `lib/pages/pengaturan_page.dart` | 79 | Pengaturan |

**Total: ~1376 baris kode, 3 dependencies (cupertino_icons, sqflite, path)**
