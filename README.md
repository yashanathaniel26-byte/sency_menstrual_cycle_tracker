# Sency — Menstrual Cycle Tracker

Sency adalah aplikasi web untuk mencatat dan memantau siklus menstruasi, gejala fisik, dan suasana hati. Dari catatan pengguna, Sency menghitung **estimasi tanggal menstruasi berikutnya** dengan metode **Weighted Moving Average (WMA)**, menyajikan **statistik dan grafik tren**, serta memberi **penanda pola** berdasarkan parameter **FIGO**.

> Tugas Besar mata kuliah **Pemodelan Berorientasi Objek** — Kelompok 5, Tahun Akademik 2026/2027.
> Dosen pengampu: Dr. Rio Nurtantyana, Ph.D.

> ⚠️ **Penafian:** Seluruh estimasi dan penanda pola di Sency hanya bersifat informatif dan **bukan diagnosis medis**.

---

## Fitur

| ID | Fitur | Keterangan |
| :-- | :-- | :-- |
| F1 | Akun pengguna | Daftar, login, logout, hapus akun. Password di-hash dengan PBKDF2 + salt acak. |
| F2 | Pencatatan siklus | Tambah, ubah, hapus catatan tanggal mulai, durasi (1–14 hari), dan tingkat aliran. Konfirmasi *Perbarui/Batal* bila tanggal mulai sudah ada. |
| F3 | Pencatatan gejala & suasana hati | 8 jenis gejala, keparahan 1–5, mood; beberapa gejala per tanggal. |
| F4 | Riwayat | Tabel siklus dan gejala dengan filter rentang tanggal; tanggal selesai & panjang siklus dihitung otomatis. |
| F5 | Estimasi siklus berikutnya | WMA dari minimal 3 panjang siklus valid (jarak 15–90 hari). |
| F6 | Statistik & visualisasi | Statistik FIGO, grafik tren siklus, distribusi aliran, dan frekuensi gejala (Chart.js). |
| F7 | Penanda pola | "Perlu diperhatikan" bila panjang siklus di luar 24–38 hari, selisih siklus > 9 hari, atau durasi haid > 8 hari. |
| F8 | Pola gejala per fase | Ringkasan gejala dan mood pada fase menstruasi, folikuler, pertengahan siklus, dan luteal. |
| F9 | Edukasi | Kartu informasi singkat tentang siklus, FIGO, dan WMA. |

## Teknologi

- **Bahasa:** Java 11+ (Servlet + JSP/JSTL)
- **Arsitektur:** MVC berlapis — Model, Repository (JDBC), Service, Analytics, Controller (Servlet), View (JSP)
- **Database:** MySQL / MariaDB via XAMPP, diakses dengan JDBC (`PreparedStatement`)
- **Server:** Apache Tomcat 9 (`javax.servlet`)
- **IDE:** Apache NetBeans (proyek Ant)
- **Grafik:** Chart.js (disimpan lokal, tetap jalan tanpa internet)
- **Pengujian:** JUnit 4

## Konsep OOP yang Diterapkan

| Konsep | Penerapan |
| :-- | :-- |
| Encapsulation | Semua field model `private`, diakses lewat getter/setter dan method domain. |
| Abstraction | `abstract class BaseEntity` dengan `abstract boolean validate()`; interface `DataRepository` dan `Analyzable`. |
| Inheritance | `User`, `CycleRecord`, `SymptomRecord` mewarisi `BaseEntity`. |
| Polymorphism | `ReportService` memakai `WeightedMovingAverage` dan `PatternDetector` lewat tipe `Analyzable`; setiap model meng-*override* `validate()`. |
| Overloading | Konstruktor `BaseEntity()` / `BaseEntity(int, LocalDateTime)`; `PatternDetector.analyze(lengths)` / `analyze(lengths, cycles)`. |
| Enum | `FlowLevel`, `MoodLevel`, `SymptomType` dengan label bahasa Indonesia. |

Class diagram lengkap: [`docs/CLASS_DIAGRAM.md`](docs/CLASS_DIAGRAM.md)

## Cara Menjalankan

### Prasyarat
- JDK 11 atau lebih baru
- Apache NetBeans + Apache Tomcat 9 yang sudah didaftarkan di NetBeans (**Tools → Servers**)
- XAMPP (MySQL)

### Langkah
1. **Clone repo**
   ```bash
   git clone https://github.com/yashanathaniel26-byte/sency_menstrual_cycle_tracker.git
   ```
2. **Siapkan database**
   - Nyalakan **MySQL** di XAMPP Control Panel.
   - Buka `http://localhost/phpmyadmin`, lalu import `SencyWeb/database/sency_db.sql`.
   - (Opsional) import `SencyWeb/database/seed_demo.sql` untuk data demo.
3. **Buka proyek** di NetBeans: **File → Open Project →** pilih folder `SencyWeb`.
4. **Atur server:** klik kanan proyek → **Properties → Run → Server:** Apache Tomcat 9.
5. **Run** (`F6`). Browser akan membuka halaman login Sency (biasanya `http://localhost:8080/SencyWeb/`).

### Akun demo
Setelah `seed_demo.sql` di-import:

| Username | Password |
| :-- | :-- |
| `demo_anindya` | `Sency1234!` |

### Konfigurasi database
Default (`DatabaseConfig.java`) memakai pengaturan bawaan XAMPP:

- URL: `jdbc:mysql://127.0.0.1:3306/sency_db`
- User: `root`
- Password: *(kosong)*

Jika MySQL kamu memakai password atau port lain, atur lewat environment variable `SENCY_DB_URL`, `SENCY_DB_USER`, dan `SENCY_DB_PASSWORD` tanpa perlu mengubah kode.

### Menjalankan unit test
Di NetBeans: klik kanan proyek → **Test** (`Alt+F6`). Pengujian mencakup validasi model, logika service (memakai repository in-memory, tanpa MySQL), perhitungan WMA, dan aturan FIGO.

## Struktur Proyek

```
sency_menstrual_cycle_tracker/
├── SencyWeb/                      # Proyek NetBeans (Java Web)
│   ├── src/java/com/sency/
│   │   ├── model/                 # BaseEntity, User, CycleRecord, SymptomRecord, enum
│   │   ├── repository/            # DataRepository (interface), MySqlDataRepository (JDBC)
│   │   ├── config/                # DatabaseConfig
│   │   ├── service/               # AuthService, CycleService, SymptomService, ReportService, PasswordHasher
│   │   ├── analytics/             # Analyzable, WeightedMovingAverage, PatternDetector, AnalysisResult
│   │   └── controller/            # Servlet + AuthFilter
│   ├── web/                       # JSP (WEB-INF/views), aset JS
│   ├── test/                      # Unit test JUnit 4
│   ├── database/                  # sency_db.sql, seed_demo.sql
│   └── lib/, lib-test/            # JAR dependensi
├── docs/
│   ├── CLASS_DIAGRAM.md           # Class diagram versi implementasi
│   ├── EKSPERIMEN_WMA.md          # Hasil eksperimen pemilihan model
│   └── Eksperimen_WMA_Sency.ipynb # Notebook Google Colab
├── ui/                            # Mockup desain antarmuka
├── BLUEPRINT.md                   # Rancangan teknis & revisi arsitektur
├── PANDUAN_BELAJAR_TIM.md         # Penjelasan kode per anggota
└── Proposal dan Class Diagram Tugas Besar_Kelompok 5.pdf
```

## Alur Aplikasi

```
Browser → AuthFilter → Servlet (Controller) → Service → DataRepository (JDBC) ↔ MySQL
                                                 └→ ReportService → Analyzable (WMA, PatternDetector)
```

## Estimasi WMA

Untuk panjang siklus valid L₁ … Lₙ (terlama → terbaru):

```
ŷ = (1·L₁ + 2·L₂ + … + n·Lₙ) / (1 + 2 + … + n)
```

Hasil dibulatkan ke hari terdekat lalu ditambahkan ke tanggal mulai menstruasi terakhir.
Contoh: siklus 28, 29, 28, 30 → ŷ = 290 / 10 = **29 hari**.

Pemilihan WMA didukung eksperimen pada data sintetis 100 pengguna. Lihat [`docs/EKSPERIMEN_WMA.md`](docs/EKSPERIMEN_WMA.md).

## Tim — Kelompok 5

| Nama | NIM | Tanggung Jawab |
| :-- | :-- | :-- |
| Anindya Athaya Priyanti | 103052400059 | View (JSP) & Controller (Servlet) |
| Anjaly Fatimah Mardiyana | 103052430007 | Model, Enum & Skema Database |
| Yaser Nur Taxiano | 103052430008 | Repository JDBC, Auth & Service |
| Afiqah Nazifatul Latif | 103052430014 | Analytics (WMA & FIGO) & Reporting |

## Catatan Revisi

Proposal awal merancang Sency sebagai aplikasi desktop JavaFX dengan penyimpanan CSV. Implementasi akhir diubah menjadi aplikasi **Java Web MVC + JDBC + MySQL** agar sesuai dengan materi praktikum. Rincian perubahan ada di [`BLUEPRINT.md`](BLUEPRINT.md).
