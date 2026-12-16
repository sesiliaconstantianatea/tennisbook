# AGENTS.md — TennisBook

## 1. Identitas Proyek

TennisBook adalah aplikasi pemesanan lapangan tenis berbasis Flutter untuk Android. Aplikasi mendukung banyak venue dan beberapa lapangan pada setiap venue.

Aplikasi memiliki tiga jenis pengguna:
- Customer
- Manager
- Admin

Teknologi utama:
- Flutter dan Dart
- Provider untuk state management
- Supabase untuk backend, database, autentikasi, dan penyimpanan berkas
- Firebase Cloud Messaging (FCM) untuk push notification
- Google Maps untuk navigasi lokasi venue
- Git dan GitHub untuk version control dan kolaborasi

## 2. Identitas dan Pembagian Tanggung Jawab Tim

| Nama | NIM | Tanggung Jawab |
|---|---|---|
| Jamilatul Amalia | 2415051107 | Modul Admin |
| Sesilia Constantiana Tea | 2415051112 | Backend dan Integrasi |
| Putu Tasya Putri Ayuni | 2415051031 | Modul Manager |
| Putri Ari Laksmi | 2415051091 | Modul Customer |

Pembagian tanggung jawab:

- **Sesilia Constantiana Tea:** konfigurasi proyek, autentikasi, Supabase, database, keamanan backend, Firebase, FCM, Edge Function, dan integrasi inti.
- **Putri Ari Laksmi:** fitur Customer, meliputi venue, lapangan, jadwal, booking, riwayat, profil, pembayaran, dan navigasi.
- **Putu Tasya Putri Ayuni:** fitur Manager, meliputi dashboard, pengelolaan lapangan, jadwal, booking, dan verifikasi pembayaran.
- **Jamilatul Amalia:** fitur Admin, meliputi dashboard, pengelolaan role, dan penugasan Manager ke venue.

Pembagian ini digunakan sebagai acuan dokumentasi. Riwayat kontribusi harus tetap sesuai dengan pekerjaan yang benar-benar dilakukan setiap anggota.

## 3. Pedoman Pengembangan

- Ikuti kebutuhan dan batasan dalam `docs/PRD.md`.
- Ikuti arsitektur dalam `docs/ARCHITECTURE.md`.
- Ikuti daftar pekerjaan dalam `docs/TASKS.md`.
- Kerjakan task sesuai ID dan penanggung jawabnya.
- Kerjakan satu task dalam satu waktu.
- Jangan menambahkan fitur di luar ruang lingkup tanpa persetujuan mahasiswa.
- Gunakan kode yang mudah dipahami dan dipelihara.
- Jangan mengubah file yang tidak berkaitan dengan task aktif.
- Periksa implementasi yang sudah tersedia sebelum membuat perubahan baru.
- Jangan menghapus fungsi yang sudah berjalan tanpa alasan dan persetujuan.

## 4. Arsitektur Aplikasi

Gunakan pola:

**Screen → Provider → Repository → Supabase**

Ketentuan:
- Screen bertanggung jawab menampilkan antarmuka dan menerima interaksi pengguna.
- Provider mengelola state dan proses aplikasi.
- Repository menangani komunikasi dengan sumber data.
- Supabase digunakan untuk autentikasi, database, dan penyimpanan berkas.
- Firebase Cloud Messaging digunakan untuk push notification.
- Supabase Edge Functions digunakan untuk proses backend yang diperlukan dalam integrasi notifikasi.
- Google Maps digunakan untuk membantu navigasi menuju lokasi venue.

Jangan menempatkan proses akses database langsung di dalam Screen jika proses tersebut seharusnya ditangani Repository.

## 5. Aturan Keamanan

- Jangan menuliskan API key rahasia, password, access token, service role key, atau private key ke dalam kode maupun dokumentasi.
- Gunakan konfigurasi lingkungan atau mekanisme konfigurasi yang aman untuk data sensitif.
- Jangan mengunggah file service account Firebase atau file kredensial rahasia ke GitHub.
- Terapkan validasi input.
- Terapkan pembatasan akses berdasarkan peran pengguna.
- Pastikan Customer hanya dapat mengakses data pemesanannya sendiri.
- Pastikan Manager hanya dapat mengelola venue yang menjadi tanggung jawabnya.
- Pastikan akses Admin sesuai kewenangannya.
- Gunakan Row Level Security (RLS) untuk melindungi data di Supabase.
- Periksa perubahan kebijakan keamanan sebelum diterapkan.

## 6. Aturan Database dan Pemesanan

- Aplikasi mendukung banyak venue dan beberapa lapangan per venue.
- Satu Manager dapat mengelola lebih dari satu venue sesuai penugasannya.
- Harga dapat berbeda untuk setiap lapangan.
- Sistem harus mencegah pemesanan pada lapangan dan waktu yang bertabrakan.
- Validasi ketersediaan jadwal harus dilakukan pada sisi backend, bukan hanya antarmuka aplikasi.
- Perubahan status booking dan pembayaran harus tersimpan dengan benar.
- Perubahan database harus dikelola melalui SQL migration jika sesuai dengan struktur proyek.
- Jangan mengubah struktur database tanpa memeriksa dampaknya terhadap fitur yang sudah berjalan.

## 7. Aturan Notifikasi dan Integrasi

- Gunakan Firebase Cloud Messaging untuk layanan push notification.
- Kelola token perangkat dengan benar.
- Jangan menyimpan kredensial Firebase yang bersifat rahasia di repository.
- Pastikan proses pengiriman notifikasi melalui backend menggunakan konfigurasi yang aman.
- Tangani kegagalan pengiriman notifikasi tanpa menyebabkan fitur utama aplikasi berhenti.
- Uji integrasi notifikasi sesuai skenario yang tersedia.

## 8. Standar Pengujian

- Jalankan `flutter analyze` setelah perubahan kode.
- Jalankan pengujian yang berkaitan dengan task aktif.
- Jalankan `flutter test` untuk pemeriksaan keseluruhan ketika diperlukan.
- Uji fitur utama pada perangkat Android.
- Pastikan kondisi loading, berhasil, data kosong, dan error ditangani dengan baik.
- Periksa kembali fitur terkait setelah melakukan perubahan integrasi.
- Jangan menyatakan pengujian berhasil jika belum benar-benar dijalankan.

## 9. Aturan Git dan GitHub

- Gunakan repository GitHub kelompok sebagai tempat penyimpanan source code.
- Gunakan branch terpisah untuk pekerjaan setiap anggota atau task sesuai kesepakatan tim.
- Gunakan nama branch yang jelas dan berkaitan dengan task.
- Setiap commit harus mencerminkan perubahan yang benar-benar dilakukan.
- Gunakan identitas GitHub anggota yang benar-benar membuat perubahan.
- Jangan memalsukan penulis, tanggal, atau isi riwayat commit.
- Gunakan pesan commit yang menjelaskan perubahan dan ID task.
- Gunakan Pull Request untuk meninjau dan menggabungkan perubahan apabila diperlukan.
- Periksa konflik dan hasil pengujian sebelum perubahan digabungkan ke branch utama.

## 10. Aturan AI-log

Setiap task, pengembangan fitur, atau perbaikan bug yang dibantu AI harus dicatat dalam:

`docs/ai-log/<NIM_atau_Nama>.md`

Contoh:
- `docs/ai-log/2415051107.md`
- `docs/ai-log/2415051112.md`
- `docs/ai-log/2415051031.md`
- `docs/ai-log/2415051091.md`

Setiap catatan memuat:

1. Tanggal pengerjaan dan ID task.
2. Prompt asli yang diberikan kepada AI.
3. Ringkasan tindakan AI maksimal empat baris beserta file yang diubah.
4. Verifikasi mahasiswa setelah memahami dan menguji hasil.

Ketentuan:
- Jangan mengarang prompt, tanggal, tindakan, atau hasil pengujian.
- Jika prompt asli tidak tersedia dan hanya dapat direkonstruksi, beri label sebagai prompt yang dirangkum atau direkonstruksi.
- Mahasiswa wajib memeriksa dan memahami kode sebelum menggunakannya.
- Verifikasi mahasiswa harus diisi berdasarkan pemeriksaan dan pengujian yang benar-benar dilakukan.
- Jangan mencatat API key, token, password, atau informasi rahasia lainnya.

## 11. Prinsip Kerja

AI bertindak sebagai asisten pengembangan, bukan pengganti pemahaman mahasiswa.

Setiap anggota bertanggung jawab memahami fitur yang dikerjakan, mampu menjelaskan alur kode dari Screen hingga Repository dan database atau layanan terkait, serta mampu melakukan perubahan sederhana tanpa bantuan AI.

Setiap perubahan harus dapat diperiksa, diuji, dan dipertanggungjawabkan oleh anggota yang mengerjakannya.