# Panduan Belajar & Penjelasan Kode per Anggota Tim — SencyWeb

Dokumen ini disusun sebagai bahan belajar bagi masing-masing anggota **Kelompok 5** agar memahami arsitektur, alur kode, penerapan **OOP + MVC + JDBC**, serta siap menjelaskan bagiannya saat presentasi maupun sesi tanya-jawab dengan dosen/asprak.

> **Gambaran Besar Alur Aplikasi (MVC + JDBC):**  
> `Browser (HTML/JSP)` → `AuthFilter (Penjaga Sesi)` → `Servlet (Controller)` → `Service (Logika Bisnis)` → `DataRepository / MySqlDataRepository (JDBC)` ↔ `MySQL (sency_db)`  
> Untuk fitur analitik: `ReportService` memanggil `WeightedMovingAverage` & `PatternDetector` melalui interface `Analyzable`.

---

## 1. Bagian Anindya Athaya Priyanti (`103052400059`)
**Fokus:** View (HTML/CSS/JSP + Chart.js) & Controller (Java Servlet + Filter)

### A. Daftar File yang Menjadi Tanggung Jawab
- **Controller & Routing (`src/java/com/sency/controller/`):**
  - `AuthFilter.java` — Filter pengecek sesi login sebelum halaman terproteksi diakses.
  - `AppServices.java` — Penghubung terpusat (*wiring*) antara Servlet dengan instance Service.
  - `ViewHelper.java` — Helper format tanggal Indonesia (`12 Nov 2026`), flash message sesi, sanitasi XSS (`escapeHtml`), dan pembentuk JSON array untuk `Chart.js`.
  - `LoginServlet.java` (`/login`), `RegisterServlet.java` (`/register`), `LogoutServlet.java` (`/logout`), `DeleteAccountServlet.java` (`/account/delete`).
  - `DashboardServlet.java` (`/dashboard`), `CycleServlet.java` (`/cycles`), `SymptomServlet.java` (`/symptoms`), `HistoryServlet.java` (`/history`), `AnalysisServlet.java` (`/analysis`), `EducationServlet.java` (`/education`).
- **View (`web/`):**
  - `index.jsp` & `WEB-INF/web.xml` (konfigurasi welcome file & timeout sesi 30 menit).
  - `WEB-INF/views/auth.jsp` (tampilan tab Masuk & Daftar Akun).
  - `WEB-INF/views/dashboard.jsp` (beranda ringkasan siklus, estimasi WMA, status FIGO, aksi cepat, 5 gejala terbaru).
  - `WEB-INF/views/cycles.jsp` (form input/edit siklus, stepper durasi 1–14, banner >8 hari, pill aliran, tabel siklus, modal konfirmasi duplikat tanggal mulai).
  - `WEB-INF/views/symptoms.jsp` (form check-in gejala, chip gejala, skala keparahan 1–5, pilih mood, tabel gejala).
  - `WEB-INF/views/history.jsp` (filter tanggal `from`–`to`, tab Semua/Siklus/Gejala, tombol ubah & hapus).
  - `WEB-INF/views/analysis.jsp` (state *Data Belum Cukup* vs penuh, penafian medis, kartu WMA, 4 kartu statistik FIGO, 3 grafik `Chart.js`, ringkasan 4 fase siklus).
  - `WEB-INF/views/education.jsp` (4 kartu edukasi siklus & FIGO/WMA).
  - `WEB-INF/views/partials/head-assets.jspf`, `sidebar.jsp`, `flash.jsp`, serta `assets/js/chart.umd.min.js`.

### B. Konsep Penting untuk Dipelajari
1. **Siklus Hidup Request di Servlet (`doGet` vs `doPost`):**
   - `doGet` bertugas **mengambil data** dari Service, menaruhnya ke `request.setAttribute(...)`, lalu meneruskan ke JSP via `request.getRequestDispatcher("/WEB-INF/views/...").forward(req, resp)`. JSP diletakkan di dalam `WEB-INF/views/` agar **tidak bisa diakses langsung** lewat URL tanpa melewati Servlet (menjaga pola MVC).
   - `doPost` bertugas **memproses perubahan data** (login, tambah, ubah, hapus).
2. **Pola PRG (*Post-Redirect-Get*) & Flash Message:**
   - Setelah `POST` berhasil di `CycleServlet`, `SymptomServlet`, atau `RegisterServlet`, Servlet memanggil `ViewHelper.setFlash(...)` (menyimpan pesan di `HttpSession`) lalu `resp.sendRedirect(...)`.
   - Tujuannya: jika pengguna menekan *Refresh (F5)* di browser, form tidak tersubmit ulang dua kali.
3. **Proteksi Halaman dengan `AuthFilter` & `HttpSession`:**
   - Di aplikasi web multi-pengguna, status login **tidak boleh** disimpan di field biasa pada Service (karena akan tercampur antar pengguna). Login disimpan per-pengguna di `HttpSession` (`session.setAttribute("currentUser", user)`).
   - `AuthFilter` mencegat semua URL terproteksi (`/dashboard`, `/cycles`, `/symptoms`, `/history`, `/analysis`, `/education`, `/account/delete`). Jika `currentUser == null`, request langsung di-redirect ke `/login`.
4. **Penanganan Konflik Duplikat Tanggal Siklus (`CycleServlet` + `cycles.jsp`):**
   - Saat pengguna memasukkan `startDate` yang sudah ada, `CycleService.addCycle()` melempar `DuplicateCycleException`.
   - `CycleServlet` menangkap exception tersebut, mengirim atribut `duplicateConflict = true`, dan mem-forward ke `cycles.jsp` sehingga **modal konfirmasi "Perbarui / Batal"** muncul. Jika user klik **Perbarui**, form mengirim `POST /cycles` dengan `action=overwrite`.
5. **Integrasi `Chart.js` di `analysis.jsp`:**
   - `AnalysisServlet` menyiapkan data angka/label sebagai string JSON aman melalui `ViewHelper.toJsonIntArray(...)` dan `ViewHelper.toJsonStringArray(...)`.
   - Pada grafik `cycleTrendChart`, plugin kustom `figoBandPlugin` menggambar blok hijau transparan pada rentang `y = 24` sampai `y = 38` sebagai acuan visual normal FIGO.
6. **Keamanan Dasar UI (`ViewHelper.escapeHtml`):**
   - Semua teks input pengguna (seperti `username`) di-escape sebelum dicetak ke HTML untuk mencegah serangan **XSS (Cross-Site Scripting)**.

---

## 2. Bagian Anjaly Fatimah Mardiyana (`103052430007`)
**Fokus:** Model, Enum, Validasi Domain & Skema Database MySQL

### A. Daftar File yang Menjadi Tanggung Jawab
- **Model & Enum (`src/java/com/sency/model/`):**
  - `BaseEntity.java` (`abstract class`)
  - `User.java` (`extends BaseEntity`)
  - `CycleRecord.java` (`extends BaseEntity`)
  - `SymptomRecord.java` (`extends BaseEntity`)
  - `FlowLevel.java`, `MoodLevel.java`, `SymptomType.java` (`enum`)
- **Database (`database/`):**
  - `sency_db.sql` (DDL pembuatan database & 3 tabel)
  - `seed_demo.sql` (data contoh untuk demo)
- **Pengujian Model (`test/com/sency/model/`):**
  - `ModelValidationTest.java`

### B. Konsep Penting untuk Dipelajari
1. **Abstraction & Inheritance (`BaseEntity`):**
   - `BaseEntity` adalah `abstract class` yang menyimpan atribut bersama (`protected int id` dan `protected LocalDateTime createdAt`) serta mendeklarasikan `public abstract boolean validate()`.
   - Mengapa dibuat *abstract*? Karena entitas mentah `BaseEntity` tidak pernah dibuat objeknya secara langsung; tiap kelas turunan (`User`, `CycleRecord`, `SymptomRecord`) wajib menyediakan aturan validasinya sendiri lewat `@Override public boolean validate()`.
   - `BaseEntity` juga menerapkan **constructor overloading**: `BaseEntity()` (untuk objek baru) dan `BaseEntity(int id, LocalDateTime createdAt)` (saat membaca baris dari database).
2. **Encapsulation & Method Domain:**
   - Seluruh field pada `User`, `CycleRecord`, dan `SymptomRecord` bersifat `private` agar tidak bisa diubah sembarangan dari luar kelas.
   - `CycleRecord` tidak hanya berisi getter/setter, tetapi juga logika domain milik entitas itu sendiri:
     - `getEndDate()`: menghitung tanggal selesai otomatis (`startDate.plusDays(bleedingDays - 1)`).
     - `getCycleLengthTo(CycleRecord next)`: menghitung selisih hari antar tanggal mulai menggunakan `ChronoUnit.DAYS.between(...)`.
     - `overlapsWith(CycleRecord other)`: mengecek apakah dua rentang periode saling beririsan (`!this.startDate.isAfter(otherEnd) && !other.getStartDate().isAfter(thisEnd)`).
     - `isExtendedBleeding()`: mengembalikan `true` jika `bleedingDays > 8` (acuan FIGO).
3. **Enum OOP (`FlowLevel`, `MoodLevel`, `SymptomType`):**
   - Enum di Java adalah tipe kelas khusus yang memiliki konstruktor private dan method. Setiap konstanta enum menyimpan label bahasa Indonesia (misal `LIGHT("Ringan")`, `CRAMPS("Kram Perut")`).
   - Keuntungannya: nilai tidak mungkin typo di kode Java, dan nama konstanta `.name()` langsung cocok dengan tipe `ENUM(...)` di MySQL.
4. **Desain Tabel & Relasi SQL (`sency_db.sql`):**
   - Relasi `users (1) -> (0..*) cycles` dan `users (1) -> (0..*) symptoms` diwujudkan lewat `FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE`. Artinya, saat akun dihapus (*Hapus Akun*), semua catatan siklus dan gejalanya otomatis terhapus (*composition*).
   - `CONSTRAINT uq_user_start_date UNIQUE (user_id, start_date)` dan `CONSTRAINT uq_user_date_symptom UNIQUE (user_id, log_date, symptom_type)` menjaga integritas aturan bisnis hingga ke level database.
   - `CHECK` constraint (`bleeding_days BETWEEN 1 AND 14`, `severity BETWEEN 1 AND 5`) memberi lapisan pengaman kedua di MySQL selain `validate()` di Java.

---

## 3. Bagian Yaser Nur Taxiano (`103052430008`)
**Fokus:** Koneksi JDBC, Repository Pattern, Keamanan Auth & Service CRUD

### A. Daftar File yang Menjadi Tanggung Jawab
- **Konfigurasi & Repository (`src/java/com/sency/config/`, `com/sency/repository/`):**
  - `DatabaseConfig.java`
  - `DataRepository.java` (`interface`)
  - `MySqlDataRepository.java` (`implements DataRepository`)
- **Service & Keamanan (`src/java/com/sency/service/`):**
  - `PasswordHasher.java`
  - `AuthService.java`
  - `CycleService.java`
  - `SymptomService.java`
- **Pengujian Service (`test/com/sency/service/`):**
  - `ServiceLogicTest.java`

### B. Konsep Penting untuk Dipelajari
1. **Repository Pattern & Dependency Inversion (`DataRepository`):**
   - `DataRepository` adalah *interface* kontrak akses data (CRUD `User`, `CycleRecord`, `SymptomRecord`).
   - Kelas `AuthService`, `CycleService`, dan `SymptomService` hanya mengenal tipe `DataRepository`, **bukan** `MySqlDataRepository`.
   - Manfaat nyatanya terlihat di `ServiceLogicTest.java`: seluruh aturan bisnis Service bisa diuji cepat menggunakan kelas palsu `InMemoryRepo implements DataRepository` tanpa harus menyalakan server MySQL! Selain itu, perpindahan dari rancangan awal CSV ke MySQL JDBC cukup dilakukan dengan membuat implementasi baru (`MySqlDataRepository`) tanpa merombak Service.
2. **Cara Kerja JDBC di `DatabaseConfig` & `MySqlDataRepository`:**
   - **Load Driver:** `Class.forName("com.mysql.cj.jdbc.Driver")` di blok `static` `DatabaseConfig`.
   - **Koneksi:** `DriverManager.getConnection(url, user, password)` ke `jdbc:mysql://127.0.0.1:3306/sency_db` (default XAMPP `root` tanpa password).
   - **Keamanan & Kebersihan Resource:** Setiap method memakai `try-with-resources` pada `Connection`, `PreparedStatement`, dan `ResultSet` agar koneksi otomatis tertutup meskipun terjadi error.
   - **Anti SQL Injection:** Menggunakan `PreparedStatement` dengan placeholder `?` (`ps.setString(...)`, `ps.setDate(...)`, `ps.setInt(...)`), bukan menggabungkan string SQL secara manual.
   - **Generated Keys & Transaksi:** `Statement.RETURN_GENERATED_KEYS` mengambil `id` hasil `AUTO_INCREMENT` setelah `INSERT`. Pada `deleteAllByUser`, digunakan transaksi manual (`conn.setAutoCommit(false)`, `conn.commit()`, `conn.rollback()`) agar penghapusan `symptoms` dan `cycles` bersifat atomik.
   - **Isolasi Data User:** Query `findCycleById`, `updateCycle`, `deleteCycle`, dan operasi gejala selalu menyertakan `AND user_id = ?` sehingga user A tidak dapat memanipulasi data milik user B.
3. **Hashing Password (`PasswordHasher` & `AuthService`):**
   - Password tidak pernah disimpan sebagai teks asli (*plaintext*).
   - `generateSalt()` membuat 16 byte acak dengan `SecureRandom` lalu di-encode Base64.
   - `hash()` menggunakan algoritma **PBKDF2WithHmacSHA256** (`10.000` iterasi, panjang kunci `256` bit) sehingga dua user dengan password sama tetap menghasilkan hash berbeda.
   - `verify()` menggunakan `MessageDigest.isEqual(...)` untuk perbandingan byte yang aman.
   - Jika login gagal (username tidak ada atau password salah), `AuthService.login()` mengembalikan `null` dan Controller menampilkan satu pesan umum (`"Username atau password salah"`) agar penyerang tidak bisa menebak apakah username terdaftar.
4. **Validasi Bisnis di `CycleService` & `SymptomService`:**
   - `CycleService` menolak tanggal masa depan, durasi di luar `1–14` hari, periode tumpang tindih (`isOverlapping`), dan melempar `DuplicateCycleException` bila tanggal mulai sudah ada agar user memilih *Perbarui* atau *Batal*.
   - `getCycleLengths()` menghitung jarak antarsiklus secara kronologis dan **hanya mengambil jarak valid `15–90` hari** (`isValidGap`). Jarak `< 15` atau `> 90` hari dilaporkan melalui `getSkippedGapWarnings()` tanpa merusak estimasi WMA.
   - `SymptomService` memastikan gejala dengan `SymptomType` yang sama tidak dicatat dua kali pada tanggal yang sama.

---

## 4. Bagian Afiqah Nazifatul Latif (`103052430014`)
**Fokus:** Analytics (WMA & FIGO), Reporting & Visualisasi Statistik

### A. Daftar File yang Menjadi Tanggung Jawab
- **Analytics (`src/java/com/sency/analytics/`):**
  - `Analyzable.java` (`interface`)
  - `AnalysisResult.java`
  - `WeightedMovingAverage.java` (`implements Analyzable`)
  - `PatternDetector.java` (`implements Analyzable`)
- **Reporting (`src/java/com/sency/service/`):**
  - `ReportService.java`
- **Pengujian Analytics (`test/com/sency/analytics/`):**
  - `WeightedMovingAverageTest.java`
  - `PatternDetectorTest.java`

### B. Konsep Penting untuk Dipelajari
1. **Interface & Polymorphism (`Analyzable`):**
   - `Analyzable` mendefinisikan kontrak `AnalysisResult analyze(List<Integer> lengths)` dan `String getName()`.
   - Baik `WeightedMovingAverage` maupun `PatternDetector` mengimplementasikan `Analyzable`.
   - Di `ReportService`, keduanya disimpan sebagai tipe interface: `private final Analyzable predictor` dan `private final Analyzable detector`. Inilah penerapan **polimorfisme**: satu tipe interface yang sama dapat menjalankan algoritma berbeda sesuai objek implementasinya.
2. **Method Overloading:**
   - `WeightedMovingAverage` memiliki `calculate(List<Integer> lengths)` dan *overload* `calculate(List<Integer> lengths, int window)`, serta `analyze(List<Integer> lengths)` dan `analyze(List<Integer> lengths, LocalDate lastStartDate)`.
   - `PatternDetector` memiliki `analyze(List<Integer> lengths)` dan *overload* `analyze(List<Integer> lengths, List<CycleRecord> cycles)` agar bisa sekaligus memeriksa apakah ada durasi perdarahan `> 8` hari.
3. **Algoritma Weighted Moving Average (`WeightedMovingAverage`):**
   - Mengambil maksimal `maxWindow = 10` panjang siklus valid terakhir `[L₁, L₂, ..., Lₙ]` (dari terlama ke terbaru).
   - Syarat minimal: `minHistory = 3` panjang siklus valid (setara minimal 4 catatan siklus). Jika kurang, mengembalikan `available = false` ("Data belum cukup").
   - Rumus bobot linear:
     $$\hat{y} = \frac{1 \cdot L_1 + 2 \cdot L_2 + \dots + n \cdot L_n}{1 + 2 + \dots + n}$$
   - Contoh di `WeightedMovingAverageTest`: untuk `[28, 29, 28, 30]`, hasilnya $(1\times28 + 2\times29 + 3\times28 + 4\times30) / 10 = 290 / 10 = 29.0$ hari.
   - Rentang tanggal estimasi (`computeRange`) dihitung dari standar deviasi panjang siklus dalam jendela dikalikan `bandFactor = 1.5` (minimal ±1 hari), lalu diterapkan ke `lastStartDate.plusDays(roundedLength)`.
4. **Aturan Parameter FIGO (`PatternDetector`):**
   - Menggunakan parameter acuan FIGO untuk perempuan dewasa usia reproduktif:
     - `minCycle = 24` hari dan `maxCycle = 38` hari (`isOutOfRange`).
     - `maxSpread = 9` hari untuk selisih `max - min` panjang siklus (`isSpreadTooWide`).
     - `maxBleedingDays = 8` hari untuk durasi perdarahan (`countExtendedBleeding`).
   - Jika salah satu aturan terlewati, `flagged = true` (lencana **Perlu Diperhatikan**) beserta daftar alasan spesifiknya. Jika semua normal, lencana **Dalam Rentang**.
   - `AnalysisResult` selalu menyertakan `DEFAULT_DISCLAIMER` bahwa hasil bersifat informatif, bukan diagnosis medis.
5. **Koordinasi Statistik & Analisis Fase (`ReportService`):**
   - `getFigoStatistics()`: menghitung `totalCycles`, `validIntervals`, `avgBleedingDays`, `avgCycleLength`, `minCycleLength`, `maxCycleLength`, dan `cycleVariation`.
   - `getCycleLengthSeries()` & `getCycleLengthLabels()`: menyediakan data sumbu X dan Y untuk grafik tren.
   - `getSymptomFrequency()`, `getFlowDistribution()`, `getMoodDistribution()`: agregasi frekuensi menggunakan `EnumMap` dan sorting descending.
   - `getPhaseSummaries()` (Fitur F8): memetakan tanggal setiap catatan gejala ke siklus terdekatnya (`resolvePhaseIndex`) menjadi 4 fase (*Menstruasi*, *Folikuler*, *Pertengahan Siklus*, *Luteal*) dan mencari 2 gejala terbanyak serta mood dominan di tiap fase.

---

## 5. Daftar Pertanyaan Umum Saat Presentasi / Ujian PBO (Siap Jawab)

1. **"Di mana penerapan Encapsulation, Inheritance, Abstraction, Polymorphism, dan Overloading di proyek ini?"**
   - *Encapsulation:* Field `private` di semua Model (`User`, `CycleRecord`, `SymptomRecord`), `Service`, dan `Analytics` diakses lewat getter/setter/method domain.
   - *Abstraction:* Abstract class `BaseEntity` dan interface `DataRepository` & `Analyzable`.
   - *Inheritance:* `User`, `CycleRecord`, `SymptomRecord` mewarisi `BaseEntity`.
   - *Polymorphism:* `ReportService` menggunakan `Analyzable` untuk `WeightedMovingAverage` & `PatternDetector`; Service menggunakan `DataRepository` yang bisa diisi `MySqlDataRepository` maupun `InMemoryRepo` saat testing.
   - *Overloading:* Constructor `BaseEntity`, method `calculate(...)` & `analyze(...)` di `WeightedMovingAverage`, serta `analyze(...)` di `PatternDetector`.
2. **"Kenapa memakai JDBC `PreparedStatement`, bukan `Statement` biasa?"**
   - `PreparedStatement` memisahkan perintah SQL dan nilai parameter (`?`) sehingga aman dari **SQL Injection**, tipe data lebih terjamin (`Date.valueOf`, `setInt`), dan dikelola dalam `try-with-resources` agar tidak bocor koneksi.
3. **"Bagaimana menjaga data antar pengguna agar tidak tertukar di web?"**
   - Setiap login menyimpan objek `User` ke `HttpSession` masing-masing browser. `AuthFilter` memblokir akses halaman jika belum login, dan seluruh query di `MySqlDataRepository` memfilter `WHERE user_id = ?`.
4. **"Apa yang terjadi jika user baru mencatat 2 atau 3 siklus?"**
   - Panjang siklus valid baru 1 atau 2 (kurang dari 3). Estimasi WMA dan deteksi pola FIGO menampilkan status **"Data Belum Cukup" / "Menunggu Data"**, sementara statistik gejala dan riwayat tetap dapat dilihat.
