# Cara Kerja State Management (Tanpa Provider)

## Konsep Dasar

Aplikasi ini menggunakan **static class** + **`setState`** — tanpa Provider, Riverpod, Bloc, atau library state management lainnya.

```
User klik → ubah data di AppState → balik halaman → setState → UI rebuild
```

---

## 1. Static Class: `AppState`

Semua data disimpan di `lib/state/app_state.dart` sebagai **static fields**.

```dart
class AppState {
  static String username = 'user';
  static String password = 'user';
  static List<Task> tasks = [/* data awal */];
}
```

### Kenapa static?
- Bisa diakses dari mana saja tanpa `Provider.of` atau `context`
- Tidak perlu dependency injection
- Cukup panggil `AppState.tasks` langsung

### Akses dari halaman manapun
```dart
// TambahTugasPage — menulis
AppState.tasks.add(Task(...));

// BerandaPage — membaca
AppState.tasks.where((t) => t.isDone).length

// DaftarTugasPage — mengubah
task.isDone = !task.isDone;
```

### Kelemahan
- Tidak reaktif — Flutter tidak tahu kalau data berubah
- Harus manual trigger rebuild dengan `setState`

---

## 2. Trigger Rebuild: `setState`

Karena `AppState` tidak reaktif, setiap halaman harus **manual rebuild** setelah ada perubahan data.

### Pattern: await + setState

```dart
onTap: () async {
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => HalamanLain()),
  );
  setState(() {}); // ← rebuild setelah balik
},
```

### Flow lengkap

```
┌─────────────────────────────────────────────────┐
│ 1. User di Beranda                              │
│ 2. Tap "Tambah Tugas Penting"                   │
│ 3. Navigator.push → TambahTugasPage             │
│ 4. User isi form & klik Simpan                  │
│ 5. AppState.tasks.add(Task(...))                │ ← data berubah
│ 6. Navigator.pop → kembali ke Beranda           │
│ 7. await selesai → setState(() {})              │ ← rebuild
│ 8. build() dijalankan ulang                     │
│ 9. baca AppState.tasks → tampil data baru       │
└─────────────────────────────────────────────────┘
```

### Dipakai di semua menu Beranda

```dart
// Tambah Tugas Penting
onTap: () async {
  await Navigator.push(...TambahTugasPage(isImportant: true));
  setState(() {});
},

// Daftar Tugas
onTap: () async {
  await Navigator.push(...DaftarTugasPage());
  setState(() {});
},
// ... sama untuk Tugas Biasa & Pengaturan
```

---

## 3. Update di Dalam Halaman: `setState` Lokal

Kalau perubahan terjadi di halaman yang sama (misal centang tugas di DaftarTugasPage), cukup `setState` biasa.

```dart
// DaftarTugasPage
ListView.builder(
  itemBuilder: (context, index) {
    final task = AppState.tasks[index];
    return _TaskCard(
      task: task,
      onToggle: () {
        setState(() {   // ← rebuild halaman ini
          task.isDone = !task.isDone;
        });
      },
    );
  },
);
```

Data langsung berubah di `AppState.tasks`. Ketika balik ke Beranda, `setState(() {})` di sana yang nge-rebuild dashboard.

---

## 4. Kenapa Tidak Perlu Provider?

| Kebutuhan | Provider | `AppState` + `setState` |
|-----------|----------|------------------------|
| Baca data dari banyak halaman | ✅ | ✅ via static |
| Update otomatis tanpa navigasi | ✅ | ❌ |
| Rebuild hanya bagian tertentu | ✅ | ❌ (rebuild seluruh halaman) |
| Dependency tambahan | ✅ (provider pkg) | ❌ (0 dependency) |
| Cocok untuk | App kompleks, real-time | App sederhana, flow linear |

**Keputusan:** Karena aplikasi ini:

1. **Flow linear** — user selalu push page → balik → refresh
2. **Tidak perlu real-time sync** antar halaman
3. **0 dependency** — Flutter SDK murni

Maka `AppState` + `setState` sudah cukup. Provider baru diperlukan jika ada skenario seperti:

- Centang tugas di DaftarTugas → dashboard langsung update (tanpa navigasi)
- Bottom navigation dengan multiple tabs yang perlu data sama
- Data dari WebSocket / API real-time

---

## 5. Diagram Alur Data

```
                    ┌─────────────┐
                    │  AppState   │
                    │  tasks[]    │
                    └──────┬──────┘
                           │
          ┌────────────────┼────────────────┐
          │                │                │
     ┌────▼────┐     ┌────▼────┐     ┌────▼────┐
     │ Beranda │     │TambahTgs│     │DaftarTgs│
     │ baca    │     │ tulis   │     │ baca/   │
     │ data    │     │ (add)   │     │ tulis   │
     └─────────┘     └─────────┘     └─────────┘
          │                │                │
          └────────────────┼────────────────┘
                           │
                    ┌──────▼──────┐
                    │  setState   │
                    │ () {}       │
                    └─────────────┘
```

- **TambahTugasPage** — `AppState.tasks.add(...)` → `Navigator.pop`
- **DaftarTugasPage** — `task.isDone = !task.isDone` → `setState((){})`
- **BerandaPage** — baca `AppState.tasks` di `build()` → `await push(...)` → `setState((){})`

---

## 6. Ringkasan

| Komponen | Peran |
|----------|-------|
| `AppState` | Menyimpan data (static) |
| `setState` | Trigger rebuild UI |
| `Navigator.push` + await | Deteksi saat user balik ke halaman |
| **Total dependency** | **0** |

> **Kesimpulan:** `AppState` static sebagai "storage", `setState` sebagai "notifier", dan `Navigator.push` + await sebagai "trigger". Simple, ringan, tanpa library tambahan.
