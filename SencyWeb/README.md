# SencyWeb — Java Web MVC + JDBC + MySQL (XAMPP)

Aplikasi pencatatan dan pemantauan siklus menstruasi, gejala fisik, dan suasana hati dengan estimasi **Weighted Moving Average (WMA)** serta penanda pola berbasis parameter **FIGO**.

## Cara Menjalankan di NetBeans + XAMPP
1. Nyalakan **Apache** dan **MySQL** di **XAMPP Control Panel**.
2. Buka `http://localhost/phpmyadmin`, lalu import/jalankan `database/sency_db.sql`.
3. Di **NetBeans** (`12.2+`), pilih **File -> Import Project -> From ZIP...** dan pilih `SencyWeb.zip` (atau **Open Project** folder `SencyWeb`).
4. Pastikan **Project Properties -> Run -> Server** diarahkan ke **Apache Tomcat 9** (Java EE 8 / `javax.servlet`).
5. Klik **Run** (`F6`) — browser akan membuka halaman login Sency.

## Konfigurasi Database Default (`DatabaseConfig.java`)
- URL: `jdbc:mysql://127.0.0.1:3306/sency_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta`
- Username: `root`
- Password: `""` (kosong, sesuai default XAMPP)
