# PRODUCT REQUIREMENTS DOCUMENT (PRD)
# TENNISBOOK

## 1. Informasi Proyek

| Keterangan | Detail |
|---|---|
| Nama aplikasi | TennisBook |
| Jenis aplikasi | Aplikasi pemesanan lapangan tenis |
| Platform | Android |
| Framework | Flutter |
| Bahasa pemrograman | Dart |
| State Management | Provider |
| Backend | Supabase |
| Database | PostgreSQL |
| Push Notification | Firebase Cloud Messaging |
| Navigasi | Google Maps |
| Version Control | Git dan GitHub |

## 2. Identitas Anggota Kelompok

| No. | Nama | NIM | Tanggung Jawab |
|---|---|---|---|
| 1 | Jamilatul Amalia | 2415051107 | Admin (Mila) |
| 2 | Sesilia Constantiana Tea | 2415051112 | Backend dan Integrasi (Tanti) |
| 3 | Putu Tasya Putri Ayuni | 2415051031 | Manager (Tasya) |
| 4 | Putri Ari Laksmi | 2415051091 | Customer (Putri) |

## 3. Latar Belakang

Pemesanan lapangan tenis membutuhkan informasi mengenai lokasi venue, ketersediaan lapangan, jadwal, dan biaya penyewaan. Apabila proses tersebut dilakukan secara manual, pengguna perlu menghubungi pengelola venue untuk menanyakan informasi dan melakukan pemesanan.

Proses manual dapat menyulitkan pelanggan dalam memperoleh informasi dan memantau status pemesanan. Pengelola juga membutuhkan cara yang lebih terorganisasi untuk mengelola lapangan, jadwal, pemesanan, dan pembayaran.

Oleh karena itu, dikembangkan TennisBook sebagai aplikasi Android untuk membantu pelanggan melakukan pemesanan lapangan tenis serta membantu pengelola dan administrator mengelola operasional aplikasi.

## 4. Rumusan Masalah

1. Bagaimana memudahkan pelanggan mencari informasi venue dan lapangan tenis?
2. Bagaimana memudahkan pelanggan melakukan pemesanan dan memantau status booking?
3. Bagaimana membantu Manager mengelola lapangan, jadwal, pemesanan, dan pembayaran?
4. Bagaimana membantu Admin mengelola pengguna dan penugasan Manager?
5. Bagaimana menyediakan penyimpanan data terpusat dan autentikasi pengguna yang aman?
6. Bagaimana memberikan informasi perubahan status pemesanan melalui notifikasi?

## 5. Tujuan Aplikasi

1. Menyediakan aplikasi pemesanan lapangan tenis berbasis Android.
2. Mempermudah pelanggan melihat venue, lapangan, dan jadwal.
3. Menyediakan proses booking dan pembayaran melalui unggah bukti transfer.
4. Mempermudah Manager mengelola operasional venue.
5. Mempermudah Admin mengelola pengguna dan hak akses.
6. Mengintegrasikan backend, penyimpanan data, notifikasi, dan navigasi lokasi.

## 6. Target Pengguna

### 6.1 Customer
Pengguna yang ingin mencari venue tenis, melihat lapangan dan jadwal, melakukan pemesanan, mengunggah bukti pembayaran, serta melihat status booking.

### 6.2 Manager
Pengelola venue yang bertugas mengatur lapangan, jadwal, pemesanan, dan verifikasi pembayaran.

### 6.3 Admin
Pengelola sistem yang bertugas mengatur role pengguna dan penugasan Manager pada venue.

## 7. Kebutuhan Fungsional

### 7.1 Autentikasi dan Hak Akses
- Pengguna dapat melakukan registrasi dan login.
- Sistem mengenali role Customer, Manager, dan Admin.
- Pengguna memperoleh akses sesuai role masing-masing.
- Pengguna dapat mengakhiri sesi login.

### 7.2 Modul Customer
- Melihat daftar venue.
- Melihat detail venue dan lapangan.
- Melihat jadwal lapangan.
- Melakukan pemesanan.
- Melihat riwayat dan detail booking.
- Mengunggah bukti pembayaran.
- Mengirim ulang bukti pembayaran jika diperlukan.
- Membatalkan booking sesuai ketentuan sistem.
- Melihat profil.
- Membuka navigasi menuju venue melalui Google Maps.

### 7.3 Modul Manager
- Melihat dashboard Manager.
- Mengelola data lapangan.
- Mengelola jadwal lapangan.
- Melihat daftar booking.
- Menyetujui atau menolak booking.
- Melihat bukti pembayaran.
- Menerima atau menolak verifikasi pembayaran.
- Mengelola informasi koordinat venue.

### 7.4 Modul Admin
- Melihat dashboard Admin.
- Melihat dan mengelola role pengguna.
- Menetapkan Manager ke venue.
- Menghapus penugasan Manager dari venue.

### 7.5 Database dan Backend
- Menyimpan data pengguna dan role.
- Menyimpan data venue, lapangan, jadwal, booking, dan pembayaran.
- Menyediakan autentikasi melalui Supabase.
- Menyimpan gambar dan bukti pembayaran melalui Supabase Storage.
- Menerapkan Row Level Security (RLS) untuk membatasi akses data.
- Menyediakan fungsi dan proses backend yang diperlukan aplikasi.

### 7.6 Notifikasi
- Mengintegrasikan Firebase Cloud Messaging.
- Mengelola token perangkat pengguna.
- Mendukung pengiriman push notification melalui backend.
- Menghubungkan aktivitas aplikasi dengan proses notifikasi.

### 7.7 GPS dan Navigasi
- Menyediakan informasi koordinat venue.
- Membantu pelanggan membuka Google Maps untuk menuju lokasi venue.

## 8. Kebutuhan Nonfungsional

1. **Kemudahan penggunaan:** antarmuka mudah dipahami oleh setiap role.
2. **Keamanan:** autentikasi dan pembatasan akses data diterapkan sesuai hak pengguna.
3. **Kinerja:** aplikasi menyediakan indikator loading dan menangani kondisi error.
4. **Keandalan:** aplikasi menangani kondisi data kosong dan kegagalan koneksi.
5. **Pemeliharaan:** kode disusun dengan pemisahan Screen, Provider, dan Repository.
6. **Kompatibilitas:** aplikasi dapat dijalankan pada perangkat Android yang didukung Flutter.

## 9. Teknologi yang Digunakan

| Teknologi | Fungsi |
|---|---|
| Flutter | Pengembangan aplikasi Android |
| Dart | Bahasa pemrograman |
| Provider | State management |
| Supabase | Backend dan layanan database |
| PostgreSQL | Penyimpanan data relasional |
| Supabase Auth | Autentikasi pengguna |
| Supabase Storage | Penyimpanan gambar dan bukti pembayaran |
| Firebase Cloud Messaging | Push notification |
| Supabase Edge Functions | Proses backend untuk integrasi notifikasi |
| Google Maps | Navigasi lokasi venue |
| Git dan GitHub | Pengelolaan source code dan kolaborasi |

## 10. Arsitektur Aplikasi

Aplikasi menggunakan pola pemisahan tanggung jawab:

**Screen → Provider → Repository → Supabase**

- Screen bertanggung jawab menampilkan antarmuka dan menerima interaksi pengguna.
- Provider mengelola state dan logika penghubung antara tampilan dan repository.
- Repository menangani proses pengambilan serta pengiriman data.
- Supabase menyediakan layanan backend, database, autentikasi, dan penyimpanan.

Firebase Cloud Messaging digunakan sebagai layanan pendukung notifikasi, sedangkan Google Maps digunakan untuk navigasi lokasi.

## 11. Ruang Lingkup Proyek

### Termasuk dalam ruang lingkup
- Aplikasi Android untuk pemesanan lapangan tenis.
- Tiga role pengguna: Customer, Manager, dan Admin.
- Pengelolaan venue, lapangan, jadwal, booking, dan pembayaran.
- Pembayaran melalui unggah bukti transfer dan verifikasi Manager.
- Backend menggunakan Supabase.
- Push notification menggunakan Firebase Cloud Messaging.
- Navigasi lokasi menggunakan Google Maps.
- Pengelolaan source code melalui GitHub.

### Di luar ruang lingkup
- Pembayaran otomatis melalui payment gateway.
- Fitur percakapan langsung antar pengguna.
- Sistem rating dan ulasan venue.
- Aplikasi versi iOS.
- Fitur lain yang belum ditetapkan sebagai kebutuhan proyek.

## 12. Kriteria Keberhasilan

1. Pengguna dapat melakukan registrasi dan login sesuai hak aksesnya.
2. Customer dapat mencari informasi venue dan melakukan booking.
3. Customer dapat melihat status booking dan mengunggah bukti pembayaran.
4. Manager dapat mengelola lapangan, jadwal, booking, dan pembayaran.
5. Admin dapat mengelola role dan penugasan Manager.
6. Data aplikasi tersimpan dan diakses melalui backend.
7. Integrasi notifikasi dan navigasi dapat digunakan sesuai fungsi yang dirancang.
8. Aplikasi dapat dijalankan pada perangkat Android.
9. Fitur utama telah diuji, termasuk kondisi berhasil, gagal, dan data kosong.

## 13. Pembagian Tanggung Jawab

### Sesilia Constantiana Tea — Backend dan Integrasi
- Konfigurasi proyek dan autentikasi.
- Supabase Database, Authentication, dan Storage.
- RLS, SQL migration, dan fungsi database.
- Konfigurasi Firebase dan FCM.
- Registrasi token perangkat.
- Supabase Webhook dan Edge Function.
- Integrasi notifikasi dan konfigurasi inti aplikasi.

### Putri Ari Laksmi — Modul Customer
- Daftar dan detail venue.
- Lapangan dan jadwal.
- Booking.
- Riwayat dan detail booking.
- Profil.
- Pembayaran dan unggah bukti pembayaran.
- Pembatalan booking.
- Navigasi GPS melalui Google Maps.

### Putu Tasya Putri Ayuni — Modul Manager
- Dashboard Manager.
- Pengelolaan lapangan.
- Pengelolaan jadwal.
- Persetujuan dan penolakan booking.
- Melihat dan memverifikasi bukti pembayaran.
- Pengelolaan koordinat venue.

### Jamilatul Amalia — Modul Admin
- Dashboard Admin.
- Pengelolaan role pengguna.
- Penetapan Manager ke venue.
- Penghapusan penugasan Manager.

## 14. Penutup

TennisBook dikembangkan sebagai aplikasi Android yang mengintegrasikan proses pemesanan lapangan tenis dengan pengelolaan operasional venue. Melalui pembagian role dan integrasi layanan backend, aplikasi diharapkan dapat membantu pelanggan, Manager, dan Admin menjalankan aktivitasnya dengan lebih terorganisasi.