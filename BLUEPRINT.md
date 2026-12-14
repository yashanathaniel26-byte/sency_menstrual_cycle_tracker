# BLUEPRINT PENGEMBANGAN APLIKASI SENCY
**Revisi Arsitektur: Java Web MVC (HTML/JSP/Servlet) + JDBC + MySQL (XAMPP) — NetBeans Project**

Dokumen ini merupakan rancangan teknis terperinci (*implementation blueprint*) untuk mengembangkan aplikasi **Sency** (aplikasi pencatatan dan pemantauan siklus menstruasi, gejala fisik, serta suasana hati) berdasarkan [Proposal dan Class Diagram Tugas Besar_Kelompok 5.pdf](Proposal%20dan%20Class%20Diagram%20Tugas%20Besar_Kelompok%205.pdf), dengan penyesuaian *stack* teknologi agar selaras dengan materi praktikum **PBO (Java Web MVC berbasis HTML + JDBC + MySQL XAMPP)** dan mudah dijalankan lewat **NetBeans (Import Project from ZIP)**.

---

## 1. Ringkasan Revisi Arsitektur

| Komponen | Rancangan Awal (Proposal PDF) | Revisi Blueprint (Final Praktikum PBO) | Alasan Revisi |
| :--- | :--- | :--- | :--- |
| **Antarmuka (View)** | JavaFX Desktop (`MainView`, `DashboardView`, dll.) | **HTML5 + CSS3 + JavaScript (Chart.js) dalam JSP/JSTL** dengan *desktop-first layout* | Mengikuti materi praktikum Java Web MVC berbasis HTML; UI tetap didesain untuk tampilan desktop (*sidebar* + area kerja lebar). |
| **Controller** | Handler JavaFX (`AppController`, `CycleController`, dll.) | **Java Servlet (`HttpServlet`) + `AuthFilter`** | Menangani request HTTP (`GET`/`POST`), validasi sesi (`HttpSession`), dan *routing* pola PRG (*Post-Redirect-Get*). |
| **Database & Persistence** | File CSV lokal (`CsvDataRepository`) | **MySQL / MariaDB (XAMPP)** via **JDBC** (`MySqlDataRepository`) | Menerapkan materi koneksi database **JDBC**, `PreparedStatement`, relasi foreign key, dan manajemen transaksi di PBO. |
| **Project & Server** | Proyek JavaFX Desktop NetBeans | **NetBeans Java Web Application (Ant Project)** + **Apache Tomcat / GlassFish** | Standar proyek NetBeans yang mendukung *Export/Import ZIP* dengan dependensi JAR (`mysql-connector-j`) terbundel rapi. |
| **Standardisasi Model** | Penamaan tidak konsisten (`UserRecord` di teks, `BaseEntity` di diagram, `BaseRecord` di Bab 4) | Distandarkan menjadi **`BaseEntity`** (kelas abstrak induk) | Menghindari kebingungan saat implementasi dan menyamakan seluruh diagram/kode. |

> **Catatan Penting Pindah ke Web MVC:**  
> Pada proposal awal, `AuthService` memiliki field `currentUser`. Pada aplikasi Web multi-request, status *login* **wajib disimpan per-pengguna di `HttpSession`** (`session.setAttribute("currentUser", user)`), bukan di field instance `AuthService` yang bisa tertukar antar request.

---

## 2. Stack Teknologi & Prasyarat Lingkungan

Untuk memastikan proyek bisa langsung di-**Import ZIP** dan di-**Run** di NetBeans pada komputer anggota mana pun:

1. **IDE:** Apache NetBeans (disarankan versi 17–24).
2. **JDK:** Java 17 atau Java 21 (konsisten antara *Source/Binary Format* dan server aplikasi).
3. **Web Server / Servlet Container:**
   - **Apache Tomcat 9** (menggunakan `javax.servlet.*`) **atau** **Apache Tomcat 10.1+ / GlassFish 7** (menggunakan `jakarta.servlet.*`).
   - *Rekomendasi:* Gunakan **Apache Tomcat 9** (`javax.servlet`) atau **Tomcat 10.1 / GlassFish 7** (`jakarta.servlet`) sesuai yang terpasang di NetBeans praktikum. Blueprint ini menandai bagian impor `servlet` agar mudah disesuaikan (cukup pilih satu secara konsisten saat setup Fase 0).
4. **Database:** **XAMPP** (MySQL / MariaDB pada `localhost:3306`, phpMyAdmin).
5. **Library JAR (dibundel di folder `lib/` dalam ZIP proyek):**
   - `mysql-connector-j-8.x.x.jar` (atau `9.x.x`) — Driver JDBC MySQL.
   - `jstl-1.2.jar` (untuk Tomcat 9) atau `jakarta.servlet.jsp.jstl-api` + implementasi (untuk Tomcat 10+/GlassFish 7), atau gunakan scriptlet/EL minimal bila ingin nol dependensi tambahan.
   - `chart.umd.min.js` (disimpan lokal di `web/assets/js/` agar grafik tren tetap berjalan saat demo tanpa internet).

---

## 3. Arsitektur MVC + Layered OOP

```mermaid
flowchart LR
    Browser["Browser Desktop<br/>(HTML/CSS/JSP + Chart.js)"] <-->|HTTP GET / POST| Filter["AuthFilter<br/>(Session Guard)"]
    Filter --> Servlet["Controller Layer<br/>(LoginServlet, CycleServlet, dll.)"]
    Servlet --> Service["Service Layer<br/>(AuthService, CycleService,<br/>SymptomService, ReportService)"]
    Service --> Analytics["Analytics Layer<br/>(Analyzable: WMA & PatternDetector)"]
    Service --> RepoInt["Repository Interface<br/>(DataRepository)"]
    RepoImpl["MySqlDataRepository<br/>(JDBC Implementation)"] -.->|implements| RepoInt
    RepoImpl <-->|JDBC / PreparedStatement| DB[("MySQL XAMPP<br/>sency_db")]
    Service --> Model["Model Layer<br/>(BaseEntity, User, CycleRecord,<br/>SymptomRecord, Enums)"]
    RepoImpl --> Model
```

### Penerapan Pilar OOP dalam Arsitektur
1. **Encapsulation:** Seluruh atribut pada kelas `Model`, `Service`, dan `Analytics` bersifat `private` dengan akses terukur melalui *getter*, *setter*, atau metode domain (`verifyPassword()`, `getEndDate()`).
2. **Abstraction:**
   - `abstract class BaseEntity` mendefinisikan atribut umum (`id`, `createdAt`) serta `public abstract boolean validate();`.
   - `interface DataRepository` memisahkan kontrak penyimpanan data dari detail implementasi JDBC.
   - `interface Analyzable` memisahkan kontrak analisis dari algoritma spesifik (WMA vs deteksi pola FIGO).
3. **Inheritance:** `User`, `CycleRecord`, dan `SymptomRecord` mewarisi `BaseEntity`.
4. **Polymorphism & Method Overloading:**
   - `ReportService` menyimpan atribut bertipe `Analyzable predictor` dan `Analyzable detector`, lalu memanggil `analyze(...)` secara polimorfik.
   - *Overloading* diterapkan pada `WeightedMovingAverage.calculate(List<Integer> lengths)` dan `WeightedMovingAverage.calculate(List<Integer> lengths, int window)` serta pada `PatternDetector.analyze(...)` untuk menerima panjang siklus maupun daftar `CycleRecord` (pengecekan durasi haid > 8 hari).
5. **Relasi Antarkelas:**
   - *Realization:* `MySqlDataRepository` -> `DataRepository`; `WeightedMovingAverage` & `PatternDetector` -> `Analyzable`.
   - *Composition / Ownership:* `User` memiliki (`1 -> 0..*`) `CycleRecord` dan `SymptomRecord` (diterapkan juga di SQL dengan `ON DELETE CASCADE`).
   - *Dependency & Association:* Servlet bergantung pada Service; Service menggunakan `DataRepository` dan `Analyzable`.

---

## 4. Desain Database MySQL (XAMPP)

Nama database: **`sency_db`**

### 4.1 Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ CYCLES : "memiliki (1..*)"
    USERS ||--o{ SYMPTOMS : "mencatat (1..*)"

    USERS {
        int id PK "AUTO_INCREMENT"
        varchar username UK "MIN 4 char, UNIQUE"
        varchar password_hash "SHA-256 / PBKDF2 Base64"
        varchar salt "Random 16-byte Base64"
        timestamp created_at
    }

    CYCLES {
        int id PK "AUTO_INCREMENT"
        int user_id FK "REFERENCES users(id) ON DELETE CASCADE"
        date start_date "UNIQUE per user"
        int bleeding_days "1..14"
        enum flow_level "LIGHT, MEDIUM, HEAVY"
        timestamp created_at
    }

    SYMPTOMS {
        int id PK "AUTO_INCREMENT"
        int user_id FK "REFERENCES users(id) ON DELETE CASCADE"
        date log_date "UNIQUE(user_id, log_date, symptom_type)"
        enum symptom_type "CRAMPS, HEADACHE, FATIGUE, ..."
        int severity "1..5"
        enum mood "HAPPY, NEUTRAL, SAD"
        timestamp created_at
    }
```

### 4.2 Skrip SQL (`database/sency_db.sql`)

```sql
CREATE DATABASE IF NOT EXISTS sency_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sency_db;

-- 1. Tabel Users
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    salt VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tabel Cycles (Catatan Siklus Menstruasi)
CREATE TABLE IF NOT EXISTS cycles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    start_date DATE NOT NULL,
    bleeding_days INT NOT NULL,
    flow_level ENUM('LIGHT', 'MEDIUM', 'HEAVY') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cycles_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_start_date UNIQUE (user_id, start_date),
    CONSTRAINT chk_bleeding_days CHECK (bleeding_days BETWEEN 1 AND 14)
) ENGINE=InnoDB;

-- 3. Tabel Symptoms (Catatan Gejala & Suasana Hati)
CREATE TABLE IF NOT EXISTS symptoms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    log_date DATE NOT NULL,
    symptom_type ENUM(
        'CRAMPS',
        'HEADACHE',
        'FATIGUE',
        'BLOATING',
        'BACK_PAIN',
        'NAUSEA',
        'ACNE',
        'BREAST_TENDERNESS'
    ) NOT NULL,
    severity INT NOT NULL,
    mood ENUM('HAPPY', 'NEUTRAL', 'SAD') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_symptoms_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_date_symptom UNIQUE (user_id, log_date, symptom_type),
    CONSTRAINT chk_severity CHECK (severity BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- Indeks untuk mempercepat query riwayat & analitik per user
CREATE INDEX idx_cycles_user_date ON cycles (user_id, start_date ASC);
CREATE INDEX idx_symptoms_user_date ON symptoms (user_id, log_date DESC);
```

> **Catatan Data Demo:** Sertakan pula file opsional `database/seed_demo.sql` berisi 1 akun demo (dibuat via registrasi atau hash yang cocok dengan `PasswordHasher`) beserta 5–6 data siklus agar fitur WMA (butuh ≥ 4 catatan siklus) dan grafik FIGO dapat langsung didemonstrasikan saat presentasi.

---

## 5. Struktur Proyek NetBeans (Siap Export/Import ZIP)

Gunakan format **NetBeans Web Application (Ant-based)** agar ketika di-ZIP dan di-import lewat *File -> Import Project -> From ZIP...* di NetBeans lain, proyek langsung terbaca tanpa perlu mengunduh artefak Maven dari internet (dependensi `.jar` ikut terbawa di folder `lib/`).

```text
SencyWeb/
├── build.xml                        # Ant build script bawaan NetBeans
├── nbproject/                       # Konfigurasi proyek NetBeans (referensi relatif ke lib/)
│   ├── project.properties
│   ├── project.xml
│   └── build-impl.xml
├── lib/
│   ├── mysql-connector-j-8.4.0.jar  # Driver JDBC MySQL
│   └── jstl-1.2.jar                 # (Jika pakai Tomcat 9 / JSTL)
├── database/
│   ├── sency_db.sql                 # DDL pembuatan tabel
│   └── seed_demo.sql                # Data contoh untuk presentasi
├── src/
│   └── java/
│       └── com/
│           └── sency/
│               ├── config/
│               │   └── DatabaseConfig.java
│               ├── model/
│               │   ├── BaseEntity.java
│               │   ├── User.java
│               │   ├── CycleRecord.java
│               │   ├── SymptomRecord.java
│               │   ├── FlowLevel.java
│               │   ├── MoodLevel.java
│               │   └── SymptomType.java
│               ├── repository/
│               │   ├── DataRepository.java
│               │   └── MySqlDataRepository.java
│               ├── analytics/
│               │   ├── Analyzable.java
│               │   ├── AnalysisResult.java
│               │   ├── WeightedMovingAverage.java
│               │   └── PatternDetector.java
│               ├── service/
│               │   ├── PasswordHasher.java
│               │   ├── AuthService.java
│               │   ├── CycleService.java
│               │   ├── SymptomService.java
│               │   └── ReportService.java
│               └── controller/
│                   ├── AuthFilter.java
│                   ├── LoginServlet.java
│                   ├── RegisterServlet.java
│                   ├── LogoutServlet.java
│                   ├── DashboardServlet.java
│                   ├── CycleServlet.java
│                   ├── SymptomServlet.java
│                   ├── HistoryServlet.java
│                   └── AnalysisServlet.java
├── test/                            # Unit test JUnit (tanpa server/UI, sesuai Kebutuhan Fungsional #4)
│   └── com/
│       └── sency/
│           ├── ModelValidationTest.java
│           ├── WeightedMovingAverageTest.java
│           └── PatternDetectorTest.java
└── web/
    ├── index.jsp                    # Redirect ke /dashboard atau /login
    ├── login.jsp
    ├── register.jsp
    ├── WEB-INF/
    │   ├── web.xml                  # Konfigurasi welcome-file & session timeout
    │   └── views/
    │       ├── partials/
    │       │   ├── sidebar.jsp      # Navigasi desktop permanen
    │       │   └── header.jsp
    │       ├── dashboard.jsp
    │       ├── cycles.jsp
    │       ├── symptoms.jsp
    │       ├── history.jsp
    │       └── analysis.jsp
    └── assets/
        ├── css/
        │   └── style.css            # Desktop-first layout & tema Sency
        └── js/
            ├── chart.umd.min.js     # Chart.js lokal (offline-ready)
            └── app.js               # Interaksi modal edit/konfirmasi duplikat & render chart
```

---

## 6. Spesifikasi Detail Kelas & Method

### 6.1 Package `com.sency.config`
- **`DatabaseConfig`**:
  - Konstanta koneksi XAMPP default:
    - `URL = "jdbc:mysql://localhost:3306/sency_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta"`
    - `USER = "root"`
    - `PASSWORD = ""` (default XAMPP kosong; bisa dioverride via environment variable / properties jika pengguna mengubah password root).
  - `static { Class.forName("com.mysql.cj.jdbc.Driver"); }`
  - `public static Connection getConnection() throws SQLException`
  - `public static boolean testConnection()` untuk pengecekan startup/diagnosa cepat.

### 6.2 Package `com.sency.model`
1. **`BaseEntity` (Abstract Class)**:
   - Fields: `protected int id;`, `protected LocalDateTime createdAt;`
   - Constructor default (set `createdAt = LocalDateTime.now()`) & constructor berparameter `(int id, LocalDateTime createdAt)` (*overloading*).
   - Method: `getId()`, `setId(int)`, `getCreatedAt()`, `setCreatedAt(LocalDateTime)`, `public abstract boolean validate();`
2. **`User` extends `BaseEntity`**:
   - Fields: `private String username;`, `private String passwordHash;`, `private String salt;`
   - Method:
     - `verifyPassword(String plain, PasswordHasher hasher): boolean`
     - `validate(): boolean` -> `username != null && username.trim().length() >= 4` serta `passwordHash != null && !passwordHash.isEmpty()`
3. **`CycleRecord` extends `BaseEntity`**:
   - Fields: `private int userId;`, `private LocalDate startDate;`, `private int bleedingDays;`, `private FlowLevel flowLevel;`
   - Method:
     - `getEndDate(): LocalDate` -> mengembalikan `startDate.plusDays(bleedingDays - 1)`
     - `getCycleLengthTo(CycleRecord next): int` -> `ChronoUnit.DAYS.between(this.startDate, next.startDate)`
     - `overlapsWith(CycleRecord other): boolean` -> cek irisan `[this.startDate, this.getEndDate()]` dan `[other.startDate, other.getEndDate()]`
     - `isExtendedBleeding(): boolean` -> mengembalikan `bleedingDays > 8` (untuk memberi catatan di UI sesuai aturan validasi)
     - `validate(): boolean` -> `userId > 0`, `startDate != null && !startDate.isAfter(LocalDate.now())`, `bleedingDays >= 1 && bleedingDays <= 14`, `flowLevel != null`.
4. **`SymptomRecord` extends `BaseEntity`**:
   - Fields: `private int userId;`, `private LocalDate date;`, `private SymptomType symptomType;`, `private int severity;`, `private MoodLevel mood;`
   - Method:
     - `validate(): boolean` -> `userId > 0`, `date != null && !date.isAfter(LocalDate.now())`, `symptomType != null`, `severity >= 1 && severity <= 5`, `mood != null`.
5. **Enums**:
   - `FlowLevel`: `LIGHT("Ringan")`, `MEDIUM("Sedang")`, `HEAVY("Berat")`
   - `MoodLevel`: `HAPPY("Senang")`, `NEUTRAL("Netral")`, `SAD("Sedih")`
   - `SymptomType`: `CRAMPS("Kram Perut")`, `HEADACHE("Sakit Kepala")`, `FATIGUE("Lelah")`, `BLOATING("Kembung")`, `BACK_PAIN("Nyeri Punggung")`, `NAUSEA("Mual")`, `ACNE("Jerawat")`, `BREAST_TENDERNESS("Nyeri Payudara")`

### 6.3 Package `com.sency.repository`
- **`DataRepository` (Interface)** — memperluas kontrak dari proposal agar mendukung penuh operasi Edit/Update dan verifikasi kepemilikan user di Web MVC:
  - User:
    - `boolean saveUser(User u)`
    - `User findUserByUsername(String username)`
    - `boolean deleteUser(int userId)`
  - Cycle:
    - `boolean saveCycle(CycleRecord c)`
    - `boolean updateCycle(CycleRecord c)`
    - `List<CycleRecord> loadCycles(int userId)` (diurutkan `ORDER BY start_date ASC`)
    - `CycleRecord findCycleById(int id, int userId)`
    - `CycleRecord findCycleByStartDate(int userId, LocalDate startDate)`
    - `boolean deleteCycle(int id, int userId)`
  - Symptom:
    - `boolean saveSymptom(SymptomRecord s)`
    - `boolean updateSymptom(SymptomRecord s)`
    - `List<SymptomRecord> loadSymptoms(int userId)` (diurutkan `ORDER BY log_date DESC, id DESC`)
    - `List<SymptomRecord> loadSymptomsByDateRange(int userId, LocalDate from, LocalDate to)`
    - `SymptomRecord findSymptomById(int id, int userId)`
    - `boolean deleteSymptom(int id, int userId)`
  - Cleanup:
    - `boolean deleteAllByUser(int userId)`
- **`MySqlDataRepository implements DataRepository`**:
  - Setiap method menggunakan `try (Connection conn = DatabaseConfig.getConnection(); PreparedStatement ps = conn.prepareStatement(...))` untuk menjamin koneksi selalu tertutup dan aman dari SQL Injection.
  - Konversi `LocalDate` <-> `java.sql.Date.valueOf(...)`, `Enum` <-> `String` (`.name()`), dan `Timestamp` <-> `LocalDateTime`.

### 6.4 Package `com.sency.analytics`
1. **`Analyzable` (Interface)**:
   - `AnalysisResult analyze(List<Integer> lengths);`
   - `String getName();`
2. **`AnalysisResult` (DTO / Hasil Analisis)**:
   - Fields:
     - `boolean available`
     - `double estimatedLength`
     - `LocalDate estimatedNextDate`
     - `LocalDate rangeStart`
     - `LocalDate rangeEnd`
     - `int cyclesUsed`
     - `boolean flagged`
     - `List<String> messages`
     - `String disclaimer` (default: *"Hasil estimasi dan penanda pola bersifat informatif berdasarkan catatan Anda, bukan merupakan diagnosis medis."*)
   - Method: `getSummary()`, `isAvailable()`, `isFlagged()`, beserta getter/setter.
3. **`WeightedMovingAverage implements Analyzable`**:
   - Atribut: `private int maxWindow = 10;`, `private int minHistory = 3;`, `private double bandFactor = 1.5;`
   - **Rumus WMA:**
     Ambil maksimal `maxWindow` (10) panjang siklus valid terakhir `[L₁, L₂, ..., Lₙ]` (terlama ke terbaru).  
     Syarat: `n >= minHistory` (3 panjang siklus valid, diperoleh dari ≥ 4 catatan siklus dengan jarak 15–90 hari).
     $$\hat{y} = \frac{1 \cdot L_1 + 2 \cdot L_2 + \dots + n \cdot L_n}{1 + 2 + \dots + n}$$
   - **Perkiraan Tanggal & Rentang (`computeRange`):**
     - `roundedEstimate = Math.round(estimate)`
     - `estimatedNextDate = lastStartDate.plusDays(roundedEstimate)`
     - Hitung deviasi standar $s$ (atau rata-rata deviasi absolut) dari panjang siklus valid; margin rentang = `Math.max(1, (int) Math.round(bandFactor * s))` hari.
     - `rangeStart = estimatedNextDate.minusDays(margin)`, `rangeEnd = estimatedNextDate.plusDays(margin)`.
   - Jika `lengths.size() < minHistory`: kembalikan `AnalysisResult` dengan `available = false` dan pesan `"Data belum cukup (minimal 4 catatan siklus dengan 3 jarak siklus valid 15–90 hari)."`.
4. **`PatternDetector implements Analyzable`**:
   - Parameter acuan FIGO (perempuan dewasa usia reproduktif):
     - `minCycle = 24` hari
     - `maxCycle = 38` hari
     - `maxSpread = 9` hari (selisih `max - min` panjang siklus valid)
     - `maxBleedingDays = 8` hari (durasi menstruasi normal ≤ 8 hari)
   - Method:
     - `analyze(List<Integer> lengths)` -> memeriksa `isOutOfRange` (ada panjang siklus `< 24` atau `> 38`) dan `isSpreadTooWide` (`max - min > 9`).
     - *Overload:* `analyze(List<Integer> lengths, List<CycleRecord> cycles)` -> selain memeriksa 2 aturan di atas, memeriksa apakah ada catatan siklus dengan `bleedingDays > maxBleedingDays` (> 8 hari).
   - Output: `flagged = true` jika salah satu kondisi terdeteksi (lencana **"Perlu Diperhatikan"** + daftar alasan spesifik), atau `flagged = false` (lencana **"Dalam Rentang"**), selalu menyertakan `disclaimer`.

### 6.5 Package `com.sency.service`
1. **`PasswordHasher`**:
   - `generateSalt()`: menghasilkan 16-byte random dengan `SecureRandom`, di-encode Base64.
   - `hash(String plain, String salt)`: menggunakan `MessageDigest` (`SHA-256` dengan salt, atau `PBKDF2WithHmacSHA256` dengan `iterations = 10000`) -> output Base64.
   - `verify(String plain, String salt, String expectedHash)`: membandingkan hash dengan aman (`MessageDigest.isEqual`).
2. **`AuthService`**:
   - `register(String username, String password)`:
     - Validasi username ≥ 4 karakter (trimmed), password ≥ 8 karakter.
     - Cek duplikasi username via `findUserByUsername`.
     - Generate salt + hash password, simpan `User` baru.
   - `login(String username, String password)`:
     - Mengembalikan objek `User` jika cocok, atau `null` jika gagal (Controller menampilkan satu pesan umum `"Username atau password salah."` tanpa membocorkan apakah username ada atau tidak).
   - `deleteAccount(int userId)`: menghapus akun beserta seluruh catatan (`ON DELETE CASCADE`).
3. **`CycleService`**:
   - `addCycle(CycleRecord c)` & `updateCycle(CycleRecord c)`:
     - Validasi `c.validate()`.
     - Cek duplikat `startDate`: jika `addCycle` menemukan `startDate` sudah ada, lempar/kembalikan status konflik agar UI menawarkan pilihan **Perbarui** atau **Batal** (sesuai Bab 2.3.2).
     - Cek tumpang tindih (`isOverlapping`): memastikan rentang `[startDate, endDate]` tidak beririsan dengan siklus lain milik user yang sama (kecuali dirinya sendiri saat update).
   - `getCycles(int userId)` & `getCycleLengths(int userId)`:
     - Menghitung selisih hari antar `startDate` berurutan.
     - **Filter jarak valid (15–90 hari):** Jarak `< 15` atau `> 90` hari **tidak dimasukkan** ke daftar panjang siklus valid untuk estimasi WMA, dan dicatat sebagai `skippedGapWarnings` untuk ditampilkan ke pengguna.
4. **`SymptomService`**:
   - `addSymptom(SymptomRecord s)` & `updateSymptom(SymptomRecord s)`:
     - Validasi `s.validate()`.
     - Cek aturan: gejala yang sama (`symptomType`) tidak boleh dicatat dua kali pada tanggal (`date`) yang sama untuk user yang sama.
   - `getAll(int userId)` & `getByDate(int userId, LocalDate from, LocalDate to)`.
5. **`ReportService`**:
   - Mengoordinasikan `CycleService`, `SymptomService`, `WeightedMovingAverage`, dan `PatternDetector`:
     - `getPrediction(int userId): AnalysisResult` (mengisi `estimatedNextDate`, `rangeStart`, `rangeEnd` berdasarkan tanggal mulai siklus terakhir).
     - `getPatternResult(int userId): AnalysisResult`
     - `getFigoStatistics(int userId): Map<String, Double>` (`avgCycleLength`, `minCycleLength`, `maxCycleLength`, `cycleVariation`, `avgBleedingDays`, `totalCycles`, `validIntervals`).
     - `getCycleLengthSeries(int userId): List<Integer>` & label tanggal untuk grafik tren.
     - `getSymptomFrequency(int userId): Map<SymptomType, Integer>`
     - `getFlowDistribution(int userId): Map<FlowLevel, Integer>`
     - `getMoodDistribution(int userId): Map<MoodLevel, Integer>`

### 6.6 Package `com.sency.controller` (Servlet & Routing)

| Endpoint | Servlet / Filter | Method HTTP | Tanggung Jawab |
| :--- | :--- | :--- | :--- |
| `/*` (halaman terproteksi) | `AuthFilter` | `Filter` | Mengecek `session.getAttribute("currentUser")`. Jika belum login dan mengakses `/dashboard`, `/cycles`, `/symptoms`, `/history`, `/analysis`, redirect ke `/login`. |
| `/login` | `LoginServlet` | `GET`, `POST` | Menampilkan `login.jsp`; memvalidasi kredensial via `AuthService`, set `HttpSession`, redirect `/dashboard`. |
| `/register` | `RegisterServlet` | `GET`, `POST` | Menampilkan `register.jsp`; memvalidasi input (username ≥ 4, password ≥ 8, konfirmasi password), simpan user baru, redirect `/login` dengan pesan sukses. |
| `/logout` | `LogoutServlet` | `POST` / `GET` | `session.invalidate()` lalu redirect ke `/login`. |
| `/dashboard` | `DashboardServlet` | `GET` | Mengambil ringkasan siklus terakhir, hasil prediksi WMA, dan badge status FIGO; forward ke `dashboard.jsp`. |
| `/cycles` | `CycleServlet` | `GET`, `POST` | `GET`: tampilkan form & daftar siklus. `POST`: parameter `action=create \| update \| overwrite \| delete`. Menggunakan PRG (*redirect* setelah `POST` dengan flash message di session). |
| `/symptoms` | `SymptomServlet` | `GET`, `POST` | `GET`: tampilkan form gejala & daftar gejala terbaru. `POST`: `action=create \| update \| delete`. Validasi duplikat gejala di tanggal yang sama. |
| `/history` | `HistoryServlet` | `GET` | Mengambil catatan siklus (beserta `endDate` & `cycleLength` terhitung) dan catatan gejala, mendukung parameter query `?from=YYYY-MM-DD&to=YYYY-MM-DD`. |
| `/analysis` | `AnalysisServlet` | `GET` | Memanggil `ReportService`, mengirim data statistik FIGO, hasil WMA, badge penanda pola + disclaimer, serta data JSON/array untuk Chart.js ke `analysis.jsp`. |

---

## 7. Desain Antarmuka Web & Pemetaan UI GitHub

UI telah ditarik dari repositori `sency_menstrual_cycle_tracker/ui/` menggunakan sistem desain pada [DESIGN.md](sency_menstrual_cycle_tracker/ui/sency/DESIGN.md) (palet *Warm Off-White* `#fcf9f9`, aksen *Dusty Rose* `#9c3a4f`, font `Plus Jakarta Sans` & `Inter`, ikon `Material Symbols Outlined`, Tailwind CSS, dan `Chart.js`).

### Pemetaan Template HTML GitHub -> View JSP SencyWeb

| Halaman / Fitur | Sumber Template di Repo (`ui/`) | Target JSP & Servlet | Keterangan Integrasi |
| :--- | :--- | :--- | :--- |
| **Login & Daftar Akun** | `sency_autentikasi_masuk_daftar_akun/code.html` | `login.jsp`, `register.jsp` (`LoginServlet`, `RegisterServlet`) | Tab switch Masuk/Daftar, toggle password, banner error seragam (`Username atau password salah`). |
| **Beranda (Dashboard)** | `sency_beranda_dashboard/code.html` | `WEB-INF/views/dashboard.jsp` (`DashboardServlet`) | 3 kartu ringkasan (Siklus Terakhir, Estimasi WMA, Status FIGO), Aksi Cepat, tabel 4–5 gejala terbaru. |
| **Catat Siklus** | `sency_catat_siklus_menstruasi/code.html` | `WEB-INF/views/cycles.jsp` (`CycleServlet`) | Split layout form + tabel; stepper durasi 1–14 hari, info banner >8 hari, pill `LIGHT`/`MEDIUM`/`HEAVY`, modal konfirmasi duplikat tanggal mulai (*Perbarui / Batal*). |
| **Catat Gejala & Mood** | `sency_catat_gejala_suasana_hati/code.html` | `WEB-INF/views/symptoms.jsp` (`SymptomServlet`) | Split layout form + tabel; chip jenis gejala, skala keparahan 1–5, selector `HAPPY`/`NEUTRAL`/`SAD`, validasi duplikat per tanggal. |
| **Riwayat Pencatatan** | `sency_riwayat_pencatatan/code.html` | `WEB-INF/views/history.jsp` (`HistoryServlet`) | Filter rentang tanggal, tab Semua/Siklus/Gejala, hitung otomatis Tanggal Selesai & Panjang Siklus (penanda `<15` / `>90` hari). |
| **Analisis & Statistik** | `sency_analisis_statistik_pola_siklus/code.html` & `sency_analisis_statistik_data_belum_cukup/code.html` | `WEB-INF/views/analysis.jsp` (`AnalysisServlet`) | State *Data Belum Cukup* (<4 siklus) vs penuh; banner penafian medis, kartu WMA, 4 kartu statistik FIGO, lencana *Dalam Rentang / Perlu Diperhatikan*, 3 grafik `Chart.js`, dan ringkasan gejala per fase (F8). |
| **Edukasi (F9)** | `sency_aplikasi_pemantauan_siklus_menstruasi/code.html` (`#page-education`) | `WEB-INF/views/education.jsp` (`EducationServlet`) | 4 kartu edukatif (Fase Siklus, Parameter FIGO, Gejala & Mood, Cara Kerja WMA). |
| **Sidebar Shell & Akun** | Konsisten di seluruh halaman | `WEB-INF/views/partials/sidebar.jsp` & `head-assets.jsp` | Sidebar kiri tetap 240px, indikator `Penyimpanan Lokal (MySQL)`, tombol `Logout` & `Hapus Akun` (`DeleteAccountServlet`). |

---

## 8. Pembagian Tugas Kelompok (Diperbarui)

| Anggota | NIM | Tanggung Jawab Utama | Modul / File yang Dikerjakan |
| :--- | :--- | :--- | :--- |
| **Anindya Athaya Priyanti** | `103052400059` | **View (HTML/CSS/JSP) & Controller (Servlet)** | `AuthFilter`, `LoginServlet`, `RegisterServlet`, `LogoutServlet`, `DashboardServlet`, `CycleServlet`, `SymptomServlet`, `HistoryServlet`, `AnalysisServlet`, seluruh `.jsp`, `style.css`, `app.js` + `Chart.js`. |
| **Anjaly Fatimah Mardiyana** | `103052430007` | **Model, Enum & Skema SQL** | `BaseEntity`, `User`, `CycleRecord`, `SymptomRecord`, `FlowLevel`, `MoodLevel`, `SymptomType`, `sency_db.sql`, `seed_demo.sql`, `ModelValidationTest`. |
| **Yaser Nur Taxiano** | `103052430008` | **Service CRUD/Auth & JDBC Repository** | `DatabaseConfig`, `DataRepository`, `MySqlDataRepository`, `PasswordHasher`, `AuthService`, `CycleService`, `SymptomService`, setup proyek NetBeans & integrasi XAMPP. |
| **Afiqah Nazifatul Latif** | `103052430014` | **Analytics, Reporting & Eksperimen WMA** | `Analyzable`, `AnalysisResult`, `WeightedMovingAverage`, `PatternDetector`, `ReportService`, `WeightedMovingAverageTest`, `PatternDetectorTest`, eksperimen Google Colab WMA. |

---

## 9. Rencana Implementasi Bertahap (*Implementation Plan*)

### Fase 0 — Setup Lingkungan & Kerangka Proyek NetBeans (Hari 1)
1. Pastikan **XAMPP** terpasang dan jalankan service **Apache** & **MySQL**.
2. Buka `http://localhost/phpmyadmin`, jalankan skrip `database/sency_db.sql`.
3. Di **NetBeans**, buat proyek baru: *Java with Ant -> Java Web -> Web Application* bernama `SencyWeb`, pilih server (Tomcat 9 atau Tomcat 10.1 / GlassFish 7), lalu catat API servlet yang aktif (`javax.servlet` vs `jakarta.servlet`).
4. Salin `mysql-connector-j-*.jar` (dan `jstl-1.2.jar` jika dibutuhkan) ke folder `SencyWeb/lib/`, lalu tambahkan melalui *Project Properties -> Libraries -> Add JAR/Folder* dengan opsi **Use Relative Path** agar portabel saat di-ZIP.
5. Buat `DatabaseConfig.java` dan uji koneksi JDBC ke `sency_db` hingga berhasil.

### Fase 1 — Lapisan Model & Database DAO/JDBC (Hari 2–3)
1. Implementasikan enum (`FlowLevel`, `MoodLevel`, `SymptomType`) dan `BaseEntity`.
2. Implementasikan `User`, `CycleRecord`, `SymptomRecord` lengkap dengan `validate()`, `getEndDate()`, `overlapsWith()`, dan `getCycleLengthTo()`.
3. Implementasikan interface `DataRepository` dan `MySqlDataRepository` menggunakan `PreparedStatement` untuk seluruh operasi CRUD `users`, `cycles`, dan `symptoms`.
4. Buat `ModelValidationTest.java` untuk memastikan seluruh batas validasi model lulus.

### Fase 2 — Lapisan Service & Keamanan Auth (Hari 4–5)
1. Implementasikan `PasswordHasher` (salt acak + hash) dan `AuthService` (register, login, delete account).
2. Implementasikan `CycleService` (validasi duplikat tanggal mulai, deteksi tumpang tindih periode, perhitungan panjang siklus & filter jarak 15–90 hari).
3. Implementasikan `SymptomService` (validasi gejala unik per tanggal & filter rentang tanggal).

### Fase 3 — Lapisan Analytics & ReportService (Hari 6–7)
1. Implementasikan `Analyzable` dan `AnalysisResult`.
2. Implementasikan `WeightedMovingAverage` (rumus WMA bobot linear 1..n, min 3 panjang siklus valid, rentang prediksi `bandFactor = 1.5`).
3. Implementasikan `PatternDetector` (aturan FIGO: siklus 24–38 hari, variasi ≤ 9 hari, durasi haid ≤ 8 hari + *method overloading*).
4. Implementasikan `ReportService` yang menggabungkan hasil WMA, `PatternDetector`, statistik FIGO, frekuensi gejala, serta distribusi aliran/mood.
5. Buat unit test `WeightedMovingAverageTest` dan `PatternDetectorTest` (uji kasus 4 catatan siklus `28, 29, 28, 30`, <4 catatan, jarak >90 hari, dan siklus 45 hari).

### Fase 4 — Controller (Servlet) & View (HTML/CSS/JSP + Chart.js) (Hari 8–10)
1. Buat `AuthFilter` dan `LoginServlet`, `RegisterServlet`, `LogoutServlet` beserta `login.jsp` dan `register.jsp`.
2. Buat template layout desktop (`sidebar.jsp`, `style.css`) dan `DashboardServlet` -> `dashboard.jsp`.
3. Buat `CycleServlet` -> `cycles.jsp` (termasuk mekanisme konfirmasi Perbarui/Batal saat tanggal mulai duplikat).
4. Buat `SymptomServlet` -> `symptoms.jsp` dan `HistoryServlet` -> `history.jsp` (filter tanggal + tabel otomatis `endDate` & `cycleLength`).
5. Buat `AnalysisServlet` -> `analysis.jsp` yang merender kartu WMA, statistik FIGO, lencana penanda pola, disclaimer, dan grafik `Chart.js`.

### Fase 5 — Pengujian End-to-End & Packaging ZIP NetBeans (Hari 11–12)
1. Jalankan seluruh skenario uji pada Bagian 10 secara manual lewat browser + verifikasi isi tabel di phpMyAdmin.
2. Siapkan `database/seed_demo.sql` untuk keperluan demo dosen/asprak.
3. Di NetBeans, klik kanan proyek `SencyWeb` -> **Clean**, lalu **File -> Export Project -> To ZIP...** (atau kompres folder `SencyWeb` dengan menyertakan `nbproject/`, `src/`, `web/`, `lib/`, `database/`, `build.xml`, tanpa folder `build/` dan `dist/`).
4. Uji impor ulang ZIP tersebut di workspace/NetBeans baru untuk memastikan tidak ada *missing library* atau *absolute path*.

---

## 10. Rencana Verifikasi & Skenario Uji

### 10.1 Unit Test (Tanpa Server/UI)
- **Model:** `CycleRecord.validate()` menolak durasi `< 1` atau `> 14`, menolak `startDate` di masa depan; `SymptomRecord.validate()` menolak `severity` di luar `1..5`.
- **WMA:** Dengan panjang siklus `[28, 29, 28, 30]`:
  $$\hat{y} = \frac{1(28) + 2(29) + 3(28) + 4(30)}{1+2+3+4} = \frac{290}{10} = 29.0 \text{ hari}$$
  Jumlah `< 3` panjang siklus valid menghasilkan `available = false` ("Data belum cukup").
- **PatternDetector (FIGO):** Siklus `45` hari atau variasi `> 9` hari atau durasi haid `> 8` hari menghasilkan `flagged = true` ("Perlu Diperhatikan").

### 10.2 Integration Test (Browser + Servlet + JDBC + MySQL XAMPP)
1. **Auth & Isolasi Data:**
   - Daftar dengan username `< 4` karakter atau password `< 8` karakter -> ditolak.
   - Daftar 2 akun berbeda (Akun A & Akun B) -> cek di phpMyAdmin tabel `users` bahwa `password_hash` & `salt` tersimpan (bukan plaintext).
   - Login sebagai Akun A tanpa akses langsung ke `/dashboard` sebelum login -> `AuthFilter` mengarahkan ke `/login`.
   - Data yang dicatat Akun A tidak muncul saat login sebagai Akun B.
2. **Siklus & Gejala:**
   - Input siklus bertumpang tindih dengan periode yang ada -> ditolak dengan pesan error jelas.
   - Input siklus dengan tanggal mulai yang sama -> muncul opsi Perbarui / Batal.
   - Input gejala jenis sama dua kali pada tanggal yang sama -> ditolak.
   - Tutup browser / restart Tomcat -> data tetap tersimpan di MySQL XAMPP dan tampil kembali saat login.
3. **Riwayat & Analisis:**
   - Filter riwayat berdasarkan rentang tanggal menampilkan hasil akurat.
   - Dengan `< 4` catatan siklus: kartu estimasi menampilkan "Data belum cukup", sementara statistik gejala tetap muncul.
   - Dengan `≥ 4` catatan siklus (min. 3 jarak valid 15–90 hari): estimasi WMA, grafik tren `Chart.js`, statistik FIGO, lencana penanda pola, dan disclaimer tampil tanpa error.
