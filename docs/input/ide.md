# Ide Proyek TennisBook

## 1. Gambaran Umum
TennisBook adalah aplikasi pemesanan lapangan tenis berbasis mobile yang dikembangkan menggunakan Flutter. Aplikasi ini membantu pengguna menemukan venue tenis, melihat informasi lapangan, memeriksa jadwal, dan mengajukan pemesanan melalui satu platform.

## 2. Latar Belakang Masalah
Informasi mengenai lokasi, harga, fasilitas, dan jadwal lapangan tenis masih dapat tersebar di berbagai sumber. Calon penyewa juga mengalami kesulitan mengetahui ketersediaan jadwal secara langsung. Di sisi pengelola, pencatatan pemesanan dan pengaturan jadwal dapat menjadi kurang praktis apabila dilakukan secara manual.

## 3. Solusi yang Ditawarkan
TennisBook menyediakan platform terpusat untuk:
- Menampilkan informasi berbagai venue dan lapangan tenis.
- Menyediakan informasi harga, fasilitas, dan jadwal.
- Memungkinkan pelanggan mengajukan pemesanan.
- Membantu pengelola mengatur jadwal dan memproses pemesanan.
- Membantu admin mengelola pengguna dan memantau venue.

## 4. Target Pengguna
1. **Pelanggan:** mencari lapangan, melihat jadwal, dan mengajukan pemesanan.
2. **Pengelola:** mengelola venue, lapangan, jadwal, pemesanan, dan verifikasi pembayaran.
3. **Admin:** mengelola akun, hak akses, dan data venue.

## 5. Ruang Lingkup
- Mendukung banyak venue dan beberapa lapangan pada setiap venue.
- Pelanggan dapat melihat informasi venue tanpa login.
- Login diperlukan untuk mengajukan pemesanan.
- Pemesanan diproses melalui persetujuan pengelola.
- Pembayaran dilakukan secara manual di luar aplikasi.
- Pengelola memperbarui status pembayaran setelah melakukan verifikasi.

## 6. Lokasi Uji Coba
Lokasi awal pengujian adalah Lapangan Tenis Undiksha Kampus Utama. Kampus Jinengdalem juga menjadi lokasi pengembangan dan pengujian berikutnya.

Data harga, jam operasional, jumlah lapangan, dan jadwal aktual perlu dikonfirmasi kepada pihak pengelola sebelum digunakan sebagai data operasional aplikasi.

## 7. Teknologi yang Direncanakan
- Flutter dan Dart untuk pengembangan aplikasi.
- Supabase untuk autentikasi dan database.
- Provider untuk pengelolaan state.
- Repository Pattern sebagai penghubung aplikasi dengan backend.

## 8. Batasan Proyek
Versi awal tidak mencakup pembayaran online, fitur chat, ulasan atau rating, turnamen, dan fitur komunitas.