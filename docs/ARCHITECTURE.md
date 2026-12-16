# ARCHITECTURE.md
# TENNISBOOK – Arsitektur Aplikasi

## 1. Gambaran Umum

TennisBook merupakan aplikasi pemesanan lapangan tenis berbasis Flutter yang dikembangkan untuk platform Android. Aplikasi ini menghubungkan pelanggan, pengelola venue (Manager), dan Admin dalam satu sistem pemesanan lapangan tenis.

Aplikasi menggunakan pola arsitektur berlapis dengan alur:

**Screen → Provider → Repository → Supabase**

Setiap lapisan memiliki tanggung jawab berbeda agar kode lebih terstruktur, mudah dipelihara, dan dapat diuji.

Backend menggunakan Supabase sebagai layanan autentikasi, database PostgreSQL, penyimpanan data, serta pengelolaan akses. Firebase Cloud Messaging (FCM) digunakan untuk mendukung push notification.

## 2. Teknologi yang Digunakan

| Teknologi | Fungsi |
|---|---|
| Flutter | Framework pengembangan aplikasi Android |
| Dart | Bahasa pemrograman |
| Provider | State management |
| Supabase Flutter | Integrasi aplikasi dengan Supabase |
| Supabase Auth | Autentikasi pengguna |
| PostgreSQL | Database utama |
| Supabase Storage | Penyimpanan file dan bukti pembayaran |
| Firebase Core | Inisialisasi Firebase |
| Firebase Messaging | Push notification |
| Geolocator | Dukungan layanan lokasi |
| URL Launcher | Membuka navigasi melalui Google Maps |
| Image Picker | Mengambil gambar dari kamera atau galeri |
| Git dan GitHub | Version control dan kolaborasi |

## 3. Pola Arsitektur Aplikasi

### 3.1 Screen Layer

Screen merupakan lapisan antarmuka yang berinteraksi langsung dengan pengguna.

Screen bertugas:
- Menampilkan data aplikasi.
- Menerima input pengguna.
- Menampilkan loading, error, dan empty state.
- Memanggil fungsi yang tersedia pada Provider.

Screen tidak menangani query database secara langsung.

Contoh screen berdasarkan struktur proyek:

**Auth**
- LoginScreen
- RegisterScreen

**Customer**
- HomeScreen
- VenueDetailScreen
- CourtListScreen
- CourtScheduleScreen
- BookingFormScreen
- BookingHistoryScreen
- BookingDetailScreen
- ProfileScreen

**Manager**
- ManagerDashboardScreen
- ManagerCourtScreen
- ManagerScheduleScreen
- ManagerBookingScreen

**Admin**
- AdminDashboardScreen

### 3.2 Provider Layer

Provider bertanggung jawab mengelola state dan menghubungkan Screen dengan Repository.

Provider yang digunakan:
- AuthProvider
- VenueProvider
- CourtProvider
- CourtScheduleProvider
- BookingProvider
- PaymentProvider
- ManagerProvider
- AdminProvider

Provider menangani:
- Pemanggilan fungsi Repository.
- Pengelolaan data yang ditampilkan pada Screen.
- Status loading dan error.
- Pembaruan state setelah suatu operasi berhasil.

### 3.3 Repository Layer

Repository menangani komunikasi dengan backend Supabase.

Repository yang digunakan:
- AuthRepository
- VenueRepository
- CourtRepository
- CourtScheduleRepository
- BookingRepository
- PaymentRepository
- ManagerRepository
- AdminRepository

Repository bertanggung jawab untuk:
- Mengambil data dari database.
- Menambahkan dan memperbarui data.
- Menghapus data sesuai hak akses.
- Menjalankan operasi autentikasi.
- Memanggil fungsi database yang diperlukan.

### 3.4 Backend Layer

Backend menggunakan Supabase yang terdiri dari:
- Supabase Auth untuk autentikasi.
- PostgreSQL untuk penyimpanan data.
- Row Level Security (RLS) untuk pembatasan akses.
- Supabase Storage untuk file.
- Database Functions dan Triggers untuk proses otomatis.
- Edge Function untuk integrasi push notification.

## 4. Struktur Folder Proyek

Struktur utama folder `lib` berdasarkan implementasi aplikasi:

```text
lib/
├── app.dart
├── main.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── supabase_config.dart
│   ├── services/
│   │   └── supabase_service.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_theme_backup.dart
│   └── utils/
│
├── models/
│   ├── booking.dart
│   ├── court.dart
│   ├── court_schedule.dart
│   ├── payment.dart
│   ├── user_profile.dart
│   └── venue.dart
│
├── providers/
│   ├── admin_provider.dart
│   ├── auth_provider.dart
│   ├── booking_provider.dart
│   ├── court_provider.dart
│   ├── court_schedule_provider.dart
│   ├── manager_provider.dart
│   ├── payment_provider.dart
│   └── venue_provider.dart
│
├── repositories/
│   ├── admin_repository.dart
│   ├── auth_repository.dart
│   ├── booking_repository.dart
│   ├── court_repository.dart
│   ├── court_schedule_repository.dart
│   ├── manager_repository.dart
│   ├── payment_repository.dart
│   └── venue_repository.dart
│
├── screens/
│   ├── admin/
│   │   └── admin_dashboard_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── customer/
│   │   ├── booking_detail_screen.dart
│   │   ├── booking_form_screen.dart
│   │   ├── booking_history_screen.dart
│   │   ├── court_list_screen.dart
│   │   ├── court_schedule_screen.dart
│   │   ├── home_screen.dart
│   │   ├── profile_screen.dart
│   │   └── venue_detail_screen.dart
│   └── manager/
│       ├── manager_booking_screen.dart
│       ├── manager_court_screen.dart
│       ├── manager_dashboard_screen.dart
│       └── manager_schedule_screen.dart
│
├── services/
│   └── fcm_service.dart
│
└── widgets/
```

## 5. Database Architecture

Database TennisBook menggunakan PostgreSQL pada Supabase. Struktur database dibuat melalui empat file migration.

### 5.1 Tabel profiles

Menyimpan informasi profil pengguna.

Kolom utama:
- id: UUID pengguna yang terhubung dengan Supabase Auth.
- full_name: Nama lengkap pengguna.
- phone: Nomor telepon.
- role: Peran pengguna (customer, manager, admin).
- created_at: Waktu pembuatan profil.
- updated_at: Waktu pembaruan profil.

### 5.2 Tabel venues

Menyimpan informasi tempat penyewaan lapangan tenis.

Kolom utama:
- id: ID venue.
- name: Nama venue.
- address: Alamat venue.
- description: Deskripsi venue.
- image_url: URL gambar venue.
- is_active: Status aktif venue.
- latitude: Koordinat lintang.
- longitude: Koordinat bujur.
- created_at: Waktu pembuatan data.

### 5.3 Tabel courts

Menyimpan informasi lapangan pada setiap venue.

Kolom utama:
- id: ID lapangan.
- venue_id: Relasi dengan tabel venues.
- name: Nama lapangan.
- description: Deskripsi lapangan.
- price_per_hour: Harga sewa per jam.
- image_url: URL gambar lapangan.
- is_active: Status aktif lapangan.
- created_at: Waktu pembuatan data.

Satu venue dapat memiliki beberapa lapangan dengan harga masing-masing.

### 5.4 Tabel venue_managers

Menghubungkan Manager dengan venue yang dikelola.

Kolom utama:
- id: ID penugasan.
- venue_id: ID venue.
- manager_id: ID pengguna dengan role manager.
- created_at: Waktu pembuatan penugasan.

Kombinasi venue_id dan manager_id dibuat unik untuk mencegah penugasan yang sama berulang.

### 5.5 Tabel court_schedules

Menyimpan jadwal ketersediaan lapangan berdasarkan tanggal dan waktu.

Kolom utama:
- id: ID jadwal.
- court_id: ID lapangan.
- schedule_date: Tanggal jadwal.
- start_time: Jam mulai.
- end_time: Jam selesai.
- is_available: Status ketersediaan.
- created_at: Waktu pembuatan jadwal.

Database memvalidasi agar jam selesai lebih besar daripada jam mulai dan kombinasi lapangan, tanggal, serta jam mulai tidak duplikat.

### 5.6 Tabel bookings

Menyimpan data pemesanan lapangan oleh pelanggan.

Kolom utama:
- id: ID booking.
- customer_id: ID pelanggan.
- court_id: ID lapangan.
- booking_date: Tanggal pemesanan.
- start_time: Jam mulai.
- end_time: Jam selesai.
- duration_hours: Durasi pemesanan, yaitu 1 atau 2 jam.
- total_price: Total biaya pemesanan.
- status: Status booking.
- notes: Catatan tambahan.
- created_at: Waktu pembuatan booking.

Status booking:
- pending
- approved
- rejected
- cancelled
- completed

Database menggunakan exclusion constraint untuk mencegah pemesanan dengan waktu yang bertumpang tindih pada lapangan yang sama. Booking berstatus pending dan approved menjadi penghalang untuk slot waktu tersebut.

### 5.7 Tabel payments

Menyimpan informasi pembayaran booking.

Kolom utama:
- id: ID pembayaran.
- booking_id: Relasi ke booking.
- amount: Jumlah pembayaran.
- payment_method: Metode pembayaran.
- payment_proof_url: URL bukti pembayaran.
- status: Status pembayaran.
- verified_by: ID pengguna yang melakukan verifikasi.
- verified_at: Waktu verifikasi.
- created_at: Waktu pembuatan pembayaran.

Status pembayaran:
- unpaid
- awaiting_verification
- paid
- rejected

Pembayaran dilakukan melalui transfer manual. Pelanggan mengunggah bukti pembayaran, kemudian Manager melakukan verifikasi.

### 5.8 Tabel notifications

Menyimpan notifikasi dalam aplikasi.

Kolom utama:
- id: ID notifikasi.
- user_id: ID penerima notifikasi.
- title: Judul notifikasi.
- message: Isi notifikasi.
- is_read: Status sudah dibaca.
- created_at: Waktu pembuatan notifikasi.

### 5.9 Tabel device_tokens

Menyimpan token perangkat untuk kebutuhan Firebase Cloud Messaging.

Kolom utama:
- id: ID data token.
- user_id: ID pengguna.
- token: Token registrasi perangkat.
- platform: Platform perangkat, dengan nilai default android.
- updated_at: Waktu pembaruan token.

Token dihubungkan dengan pengguna agar pengiriman notifikasi dapat ditujukan kepada perangkat yang sesuai.

## 6. Database Functions dan Triggers

Database memiliki beberapa fungsi untuk mendukung proses aplikasi.

### 6.1 Fungsi autentikasi dan hak akses

- `is_venue_manager()`: Memeriksa apakah pengguna merupakan Manager dari suatu venue.
- `is_admin()`: Memeriksa role Admin.
- `handle_new_user()`: Membuat profil ketika pengguna baru terdaftar.

Trigger `on_auth_user_created` menjalankan proses pembuatan profil secara otomatis setelah pengguna dibuat melalui Supabase Auth.

### 6.2 Fungsi Admin

- `admin_set_user_role()`: Mengubah role pengguna.
- `admin_assign_venue_manager()`: Menetapkan Manager ke venue.
- `admin_remove_venue_manager()`: Menghapus penugasan Manager dari venue.

Fungsi Admin melakukan pemeriksaan role sebelum menjalankan perubahan data.

### 6.3 Fungsi notifikasi booking

`notify_booking_status_change()` membuat notifikasi ketika status booking berubah menjadi approved atau rejected.

Trigger `trigger_booking_notification` menjalankan fungsi tersebut setelah status booking diperbarui.

### 6.4 Fungsi notifikasi pembayaran

`notify_payment_status_change()` membuat notifikasi ketika status pembayaran berubah menjadi paid atau rejected.

Trigger `trigger_payment_notification` menjalankan fungsi tersebut setelah status pembayaran diperbarui.

## 7. Integrasi Firebase Cloud Messaging

TennisBook menggunakan Firebase Cloud Messaging untuk mendukung push notification pada perangkat Android.

Komponen yang digunakan:
- Firebase Core.
- Firebase Messaging.
- FcmService pada `lib/services/fcm_service.dart`.
- Tabel `device_tokens` pada Supabase.
- Supabase Database Webhook.
- Supabase Edge Function `send-push-notification`.

Alur notifikasi:
1. Pengguna melakukan autentikasi.
2. Aplikasi meminta izin notifikasi.
3. FcmService mendaftarkan perangkat melalui Firebase Messaging.
4. Token perangkat disimpan atau diperbarui pada tabel `device_tokens`.
5. Ketika status booking atau pembayaran berubah, database menjalankan trigger yang membuat data notifikasi pada tabel `notifications`.
6. Perubahan data yang sesuai memicu Supabase Database Webhook.
7. Database Webhook memanggil Edge Function `send-push-notification`.
8. Edge Function menggunakan konfigurasi kredensial Firebase pada lingkungan server untuk mengirim push notification melalui Firebase Cloud Messaging.
9. Perangkat penerima menerima notifikasi jika token dan konfigurasi notifikasi valid.

Token perangkat dapat diperbarui atau dihapus ketika proses unregister dijalankan.

## 8. Integrasi GPS dan Google Maps

TennisBook menyediakan dukungan navigasi menuju lokasi venue.

Teknologi yang digunakan:
- Geolocator untuk layanan lokasi.
- Latitude dan longitude pada tabel venues.
- URL Launcher untuk membuka aplikasi navigasi.

Alur navigasi:
1. Aplikasi mengambil koordinat venue dari database.
2. Aplikasi menggunakan informasi koordinat sebagai tujuan.
3. URL Launcher membuka Google Maps.
4. Pengguna dapat melanjutkan navigasi menuju venue.

Pengujian navigasi dasar telah dilakukan pada perangkat Android dan berhasil membuka Google Maps dengan petunjuk arah menuju venue. Pengujian akurasi lokasi dan berbagai kondisi izin lokasi masih perlu dilengkapi.

## 9. Integrasi Gambar dan Penyimpanan File

Aplikasi menggunakan Image Picker untuk mengambil gambar melalui kamera atau galeri perangkat.

Supabase Storage digunakan untuk menyimpan file yang dibutuhkan aplikasi, termasuk gambar dan bukti pembayaran. Informasi URL file disimpan pada kolom terkait di database.

Akses file mengikuti konfigurasi penyimpanan dan kebijakan keamanan Supabase.

## 10. Keamanan Aplikasi

Keamanan diterapkan pada sisi aplikasi dan backend.

### 10.1 Autentikasi

Supabase Auth digunakan untuk proses registrasi, login, dan pengelolaan sesi pengguna.

### 10.2 Role-Based Access Control

Terdapat tiga role utama:
- Customer: melakukan pemesanan dan mengelola data miliknya.
- Manager: mengelola venue yang ditugaskan serta memproses booking dan pembayaran.
- Admin: mengelola role pengguna dan penugasan Manager.

### 10.3 Row Level Security

Row Level Security (RLS) diterapkan pada tabel database untuk membatasi akses berdasarkan identitas dan role pengguna.

Contoh aturan akses:
- Pengguna dapat melihat dan memperbarui profil miliknya sesuai policy.
- Manager hanya dapat mengelola venue yang menjadi tanggung jawabnya.
- Customer dapat melihat booking dan pembayaran yang berkaitan dengan dirinya.
- Admin memiliki hak khusus untuk mengelola penugasan Manager.

Implementasi policy RLS dan fungsi keamanan database telah dikerjakan. Pengujian menyeluruh untuk seluruh kombinasi role dan skenario akses masih perlu dilengkapi.

### 10.4 Perlindungan Kredensial

Kredensial backend dan konfigurasi rahasia tidak boleh ditulis langsung pada source code atau dimasukkan ke repository publik.

Konfigurasi aplikasi menggunakan environment/build configuration. Secret untuk layanan backend disimpan pada konfigurasi lingkungan server.

## 11. Struktur Supabase

Struktur folder Supabase:

```text
supabase/
├── config.jsonc
├── README.md
├── functions/
│   └── send-push-notification/
│       ├── .npmrc
│       ├── deno.json
│       ├── deno.lock
│       └── index.ts
└── migrations/
    ├── 001_complete_database.sql
    ├── 002_admin_management.sql
    ├── 003_add_venue_coordinates.sql
    └── 004_firebase_notifications.sql
```

Keterangan migration:
- `001_complete_database.sql`: pembuatan tabel utama, fungsi dasar, RLS, policy, dan index.
- `002_admin_management.sql`: fungsi pengelolaan role dan penugasan Manager.
- `003_add_venue_coordinates.sql`: penambahan koordinat venue.
- `004_firebase_notifications.sql`: tabel token perangkat dan trigger notifikasi.

## 12. Alur Utama Aplikasi

### 12.1 Alur Customer

1. Customer melakukan registrasi atau login.
2. Customer melihat daftar venue.
3. Customer memilih venue dan lapangan.
4. Customer melihat jadwal yang tersedia.
5. Customer mengisi formulir booking.
6. Data booking disimpan ke database.
7. Manager memproses booking.
8. Customer melihat status booking dan notifikasi.
9. Customer mengunggah bukti transfer.
10. Manager memverifikasi pembayaran.
11. Customer dapat melihat status pembayaran.

### 12.2 Alur Manager

1. Manager melakukan login.
2. Manager membuka dashboard.
3. Manager mengelola lapangan dan jadwal pada venue yang ditugaskan.
4. Manager melihat daftar booking.
5. Manager menyetujui atau menolak booking.
6. Manager memeriksa bukti pembayaran.
7. Manager menerima atau menolak verifikasi pembayaran.

### 12.3 Alur Admin

1. Admin melakukan login.
2. Admin membuka dashboard.
3. Admin melihat dan mengelola role pengguna.
4. Admin menetapkan Manager ke venue.
5. Admin dapat menghapus penugasan Manager.

## 13. Pengujian dan Validasi

Pengujian dilakukan secara bertahap untuk memastikan fungsi aplikasi berjalan sesuai kebutuhan.

### 13.1 Pengujian yang Telah Dilakukan

- Pemeriksaan kode menggunakan `flutter analyze` dan hasilnya tidak menunjukkan masalah.
- Pengujian otomatis menggunakan `flutter test` telah berhasil dijalankan.
- Pengujian navigasi GPS dasar pada perangkat Android berhasil membuka Google Maps dengan petunjuk arah menuju venue.
- Pengujian dialog bukti pembayaran pada Manager melalui Chrome berhasil setelah perbaikan batas ukuran dialog dan gambar.
- Pengujian fungsi Customer, Manager, dan Admin telah dilakukan selama proses pengembangan.

### 13.2 Pengujian yang Masih Perlu Dilengkapi

- Pengujian integrasi notifikasi secara end-to-end menggunakan dua perangkat Android.
- Pengujian menyeluruh pembatasan akses untuk setiap role.
- Pengujian skenario negatif dan validasi input pada seluruh alur utama.
- Pengujian izin dan kondisi layanan lokasi.
- Pengujian penerimaan akhir seluruh fitur aplikasi pada perangkat Android.

Pengujian lanjutan dilakukan sebelum penetapan rilis final.

## 14. Penutup

Arsitektur TennisBook dirancang menggunakan pemisahan Screen, Provider, dan Repository agar pengembangan aplikasi lebih terstruktur. Supabase digunakan sebagai backend utama, sedangkan Firebase Cloud Messaging mendukung push notification dan integrasi lokasi membantu pengguna menemukan venue.

Dengan pemisahan tanggung jawab tersebut, aplikasi diharapkan lebih mudah dikembangkan, diuji, dan dipelihara.

**Status pengembangan:** TennisBook masih dalam tahap pengembangan dan penyelesaian. Beberapa pengujian integrasi dan penerimaan akhir masih perlu dilengkapi. Dokumen arsitektur ini menjadi acuan pengembangan, bukan pernyataan bahwa aplikasi telah mencapai rilis final.