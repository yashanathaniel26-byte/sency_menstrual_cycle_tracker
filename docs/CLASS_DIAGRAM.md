# Class Diagram Sency (versi implementasi)

Diagram ini dibuat ulang dari kode di `SencyWeb/src/java/com/sency/` dan menggantikan class diagram di proposal awal (JavaFX + CSV).

```mermaid
classDiagram
    direction TB

    class BaseEntity {
        <<abstract>>
        #int id
        #LocalDateTime createdAt
        +BaseEntity()
        +BaseEntity(int id, LocalDateTime createdAt)
        +getId() int
        +validate()* boolean
    }
    class User {
        -String username
        -String passwordHash
        -String salt
        +validate() boolean
    }
    class CycleRecord {
        -int userId
        -LocalDate startDate
        -int bleedingDays
        -FlowLevel flowLevel
        +getEndDate() LocalDate
        +getCycleLengthTo(CycleRecord next) int
        +overlapsWith(CycleRecord other) boolean
        +isExtendedBleeding() boolean
        +validate() boolean
    }
    class SymptomRecord {
        -int userId
        -LocalDate date
        -SymptomType symptomType
        -int severity
        -MoodLevel mood
        +validate() boolean
    }
    class FlowLevel {
        <<enumeration>>
        LIGHT
        MEDIUM
        HEAVY
    }
    class MoodLevel {
        <<enumeration>>
        HAPPY
        NEUTRAL
        SAD
    }
    class SymptomType {
        <<enumeration>>
        CRAMPS
        HEADACHE
        FATIGUE
        BLOATING
        BACK_PAIN
        NAUSEA
        ACNE
        BREAST_TENDERNESS
    }

    class DataRepository {
        <<interface>>
        +saveUser(User user) boolean
        +findUserByUsername(String username) User
        +saveCycle(CycleRecord c) boolean
        +loadCycles(int userId) List~CycleRecord~
        +saveSymptom(SymptomRecord s) boolean
        +loadSymptoms(int userId) List~SymptomRecord~
        +deleteAllByUser(int userId) boolean
    }
    class MySqlDataRepository {
        -mapCycle(ResultSet rs) CycleRecord
        -mapSymptom(ResultSet rs) SymptomRecord
    }
    class DatabaseConfig {
        <<final>>
        +getConnection()$ Connection
    }

    class PasswordHasher {
        -int iterations
        +generateSalt() String
        +hash(String plain, String salt) String
        +verify(String plain, String salt, String expected) boolean
    }
    class AuthService {
        -DataRepository repository
        -PasswordHasher hasher
        +register(String username, String password) User
        +login(String username, String password) User
        +deleteAccount(int userId) boolean
    }
    class CycleService {
        -DataRepository repository
        +addCycle(CycleRecord c) boolean
        +overwriteCycleByDate(CycleRecord c) boolean
        +isOverlapping(CycleRecord c) boolean
        +getCycleLengths(int userId) List~Integer~
        +isValidGap(int gap)$ boolean
    }
    class DuplicateCycleException {
        -CycleRecord existingCycle
    }
    class SymptomService {
        -DataRepository repository
        +addSymptom(SymptomRecord s) boolean
        +getByDateRange(int userId, LocalDate from, LocalDate to) List~SymptomRecord~
    }
    class ReportService {
        -Analyzable predictor
        -Analyzable detector
        +getPrediction(int userId) AnalysisResult
        +getPatternResult(int userId) AnalysisResult
        +getFigoStatistics(int userId) Map
        +getSymptomFrequency(int userId) Map
        +getPhaseSummaries(int userId) List~PhaseSummary~
    }

    class Analyzable {
        <<interface>>
        +analyze(List~Integer~ lengths) AnalysisResult
        +getName() String
    }
    class WeightedMovingAverage {
        -int maxWindow = 10
        -int minHistory = 3
        +analyze(List~Integer~ lengths) AnalysisResult
        +analyze(List~Integer~ lengths, LocalDate lastStart) AnalysisResult
        +calculate(List~Integer~ lengths) double
    }
    class PatternDetector {
        -int minCycle = 24
        -int maxCycle = 38
        -int maxSpread = 9
        -int maxBleedingDays = 8
        +analyze(List~Integer~ lengths) AnalysisResult
        +analyze(List~Integer~ lengths, List~CycleRecord~ cycles) AnalysisResult
    }
    class AnalysisResult {
        -boolean available
        -double estimatedLength
        -LocalDate estimatedNextDate
        -boolean flagged
        -List~String~ messages
        +getRoundedEstimatedLength() int
        +getSummary() String
    }

    class HttpServlet {
        <<abstract>>
        #doGet(req, resp) void
        #doPost(req, resp) void
    }
    class Servlets {
        <<10 Servlet>>
        LoginServlet, RegisterServlet, LogoutServlet
        DeleteAccountServlet, DashboardServlet
        CycleServlet, SymptomServlet, HistoryServlet
        AnalysisServlet, EducationServlet
    }
    class AuthFilter {
        +doFilter(req, resp, chain) void
    }
    class AppServices {
        <<final>>
        +auth()$ AuthService
        +cycles()$ CycleService
        +symptoms()$ SymptomService
        +reports()$ ReportService
    }
    class ViewHelper {
        <<final>>
        +escapeHtml(String s)$ String
        +setFlash(session, type, msg)$ void
    }

    BaseEntity <|-- User
    BaseEntity <|-- CycleRecord
    BaseEntity <|-- SymptomRecord
    User "1" *-- "0..*" CycleRecord
    User "1" *-- "0..*" SymptomRecord
    CycleRecord --> FlowLevel
    SymptomRecord --> SymptomType
    SymptomRecord --> MoodLevel

    DataRepository <|.. MySqlDataRepository
    MySqlDataRepository ..> DatabaseConfig : use

    AuthService --> DataRepository
    AuthService --> PasswordHasher
    CycleService --> DataRepository
    SymptomService --> DataRepository
    CycleService ..> DuplicateCycleException : throws
    ReportService --> CycleService
    ReportService --> SymptomService
    ReportService --> "2" Analyzable

    Analyzable <|.. WeightedMovingAverage
    Analyzable <|.. PatternDetector
    Analyzable ..> AnalysisResult : return
    PatternDetector ..> CycleRecord : use

    HttpServlet <|-- Servlets
    Servlets ..> AppServices : use
    Servlets ..> ViewHelper : use
    AuthFilter ..> User : cek session
    AppServices *-- AuthService
    AppServices *-- CycleService
    AppServices *-- SymptomService
    AppServices *-- ReportService
```

**Notasi:** `<|--` inheritance · `<|..` realization · `-->` association · `..>` dependency · `*--` composition · `$` static · `*` abstract

## Perubahan dari Proposal

| Proposal (JavaFX + CSV) | Implementasi (Web MVC + MySQL) |
| :-- | :-- |
| `UserRecord` (abstract) | `BaseEntity` (abstract) + `User` |
| `CycleRecord`, `SymptomRecord` | Tetap, mewarisi `BaseEntity` |
| `FlowLevel`, `MoodLevel` | Tetap + enum baru `SymptomType` |
| `CsvDataRepository` | `MySqlDataRepository` (JDBC) + `DatabaseConfig` |
| — | `AuthService`, `PasswordHasher` (fitur akun F1) |
| `CycleAnalytics` | Dipecah menjadi `WeightedMovingAverage` dan `PatternDetector` (keduanya `implements Analyzable`) |
| `AppController`, `CycleController`, `SymptomController`, `AnalysisController` | 10 Servlet + `AuthFilter`, `AppServices`, `ViewHelper` |
| `MainView`, `DashboardView`, dll. (JavaFX) | File JSP di `web/WEB-INF/views/` |

## Relasi Utama

| Relasi | Contoh |
| :-- | :-- |
| Inheritance | `User`, `CycleRecord`, `SymptomRecord` → `BaseEntity`; Servlet → `HttpServlet` |
| Realization | `MySqlDataRepository` → `DataRepository`; `WeightedMovingAverage`, `PatternDetector` → `Analyzable` |
| Association | `CycleService` / `SymptomService` / `AuthService` → `DataRepository`; `ReportService` → `Analyzable` (2 objek: predictor & detector) |
| Composition | `User` 1 ◆— 0..* `CycleRecord` / `SymptomRecord` (`ON DELETE CASCADE`); `AppServices` memiliki instance service |
| Dependency | Servlet → `AppServices`, `ViewHelper`; `MySqlDataRepository` → `DatabaseConfig`; `CycleService` → `DuplicateCycleException` |
