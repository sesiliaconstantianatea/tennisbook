# TennisBook

**TennisBook** merupakan aplikasi mobile berbasis Flutter yang dikembangkan untuk membantu pengguna menemukan venue dan lapangan tenis, melihat jadwal ketersediaan, serta melakukan pemesanan lapangan secara online.

Aplikasi ini dikembangkan sebagai proyek UAS mata kuliah Pemrograman Mobile dengan pendekatan AI-Assisted Development.

> **Status proyek:** Dalam tahap pengembangan dan penyelesaian. Belum merupakan rilis final.

## Tim Pengembang

| Nama | NIM | Tanggung Jawab |
|---|---|---|
| Jamilatul Amalia | 2415051107 | Modul Admin |
| Sesilia Constantiana Tea | 2415051112 | Backend dan Integrasi |
| Putu Tasya Putri Ayuni | 2415051031 | Modul Manager |
| Putri Ari Laksmi | 2415051091 | Modul Customer |

## Fitur Aplikasi

### Customer
- Melihat daftar dan detail venue tenis.
- Melihat lapangan dan jadwal ketersediaan.
- Melakukan pemesanan lapangan.
- Melihat riwayat dan detail booking.
- Mengunggah bukti pembayaran.
- Membatalkan pemesanan sesuai ketentuan.
- Membuka navigasi menuju venue melalui Google Maps.

### Manager
- Melihat dashboard pengelolaan.
- Mengelola lapangan.
- Mengelola jadwal.
- Menyetujui atau menolak booking.
- Memeriksa dan memverifikasi pembayaran.

### Admin
- Mengelola role pengguna.
- Menetapkan Manager ke venue.
- Menghapus penugasan Manager.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman |
| Provider | State management |
| Supabase | Backend dan database |
| PostgreSQL | Penyimpanan data |
| Supabase Auth | Autentikasi pengguna |
| Supabase Storage | Penyimpanan bukti pembayaran dan gambar |
| Firebase Cloud Messaging | Push notification |
| Geolocator | Integrasi lokasi |
| URL Launcher | Membuka navigasi Google Maps |

## Arsitektur Aplikasi

Aplikasi menggunakan pola arsitektur:

**Screen → Provider → Repository → Supabase**

- **Screen:** Menampilkan antarmuka dan menerima interaksi pengguna.
- **Provider:** Mengelola state dan proses aplikasi.
- **Repository:** Mengatur komunikasi dan pengambilan data.
- **Supabase:** Menyediakan autentikasi, database, storage, dan layanan backend.

## Struktur Proyek dan Dokumentasi

```text
tennisbook/
├── docs/
│   ├── input/
│   │   └── ide.md
│   ├── ai-log/
│   │   ├── 2415051107.md
│   │   ├── 2415051112.md
│   │   ├── 2415051031.md
│   │   └── 2415051091.md
│   ├── PRD.md
│   ├── ARCHITECTURE.md
│   └── TASKS.md
├── lib/
│   ├── core/
│   ├── models/
│   ├── providers/
│   ├── repositories/
│   ├── screens/
│   ├── services/
│   └── widgets/
├── supabase/
│   ├── functions/
│   └── migrations/
├── test/
├── AGENTS.md
├── README.md
└── pubspec.yaml
```

## Menjalankan Proyek

Pastikan Flutter dan Dart sudah terpasang.

1. Clone repository setelah source code tersedia di GitHub.
2. Masuk ke direktori proyek.
3. Instal dependensi:

```bash
flutter pub get
```

4. Jalankan aplikasi dengan konfigurasi Supabase yang sesuai:

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Ganti nilai konfigurasi dengan milik proyek. Jangan memasukkan secret key atau service role key ke source code maupun repository publik.

## Pengujian

Pemeriksaan kode dan pengujian dapat dilakukan menggunakan:

```bash
flutter analyze
flutter test
```

Pengujian pada perangkat Android juga dilakukan untuk memeriksa fungsi aplikasi secara langsung. Pengujian integrasi dan penerimaan akhir masih perlu diselesaikan.

## Dokumentasi Pengembangan

- `docs/input/ide.md` — catatan ide awal proyek.
- `docs/PRD.md` — kebutuhan dan tujuan aplikasi.
- `docs/ARCHITECTURE.md` — rancangan arsitektur dan teknologi.
- `docs/TASKS.md` — daftar pekerjaan dan progres pengembangan.
- `docs/ai-log/` — catatan penggunaan AI setiap anggota tim.

## Platform

Saat ini aplikasi dikembangkan untuk **Android** menggunakan Flutter.

## Catatan

TennisBook masih dalam tahap pengembangan. Pengujian integrasi, penyempurnaan fitur, dokumentasi, dan persiapan rilis final dilakukan secara bertahap.