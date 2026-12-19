# TASKS — TENNISBOOK

Daftar task pengembangan aplikasi TennisBook berdasarkan PRD dan ARCHITECTURE. Pengerjaan dilakukan secara bertahap menggunakan pendekatan AI-Assisted Development.

## Keterangan Status

- [ ] Belum dikerjakan.
- [~] Sedang dikerjakan atau sudah memiliki implementasi awal dan masih memerlukan penyempurnaan/verifikasi.
- [x] Selesai dan seluruh kriteria task telah diverifikasi.

**Status proyek:** Dalam tahap pengembangan dan penyelesaian. Aplikasi belum dinyatakan sebagai versi final atau siap rilis.

## Pembagian Penanggung Jawab

| Anggota | NIM | Tanggung Jawab |
|---|---|---|
| Jamilatul Amalia (Mila) | 2415051107 | Modul Admin |
| Sesilia Constantiana Tea (Tanti) | 2415051112 | Backend dan integrasi |
| Putu Tasya Putri Ayuni (Tasya) | 2415051031 | Modul Manager |
| Putri Ari Laksmi (Putri) | 2415051091 | Modul Customer |

---

## T01 — Inisialisasi Proyek
**Penanggung jawab:** Tanti

- [x] Membuat proyek Flutter.
- [x] Menyiapkan dependensi utama.
- [x] Menjalankan aplikasi pada lingkungan pengembangan.
- [x] Menyiapkan repository lokal Git.

## T02 — Struktur Folder dan Konfigurasi
**Penanggung jawab:** Tanti

- [x] Membuat struktur folder utama.
- [x] Memisahkan Screen, Provider, Repository, dan Model.
- [x] Menyiapkan konfigurasi aplikasi.
- [x] Memeriksa kembali konsistensi struktur dan konfigurasi.

## T03 — Integrasi Supabase
**Penanggung jawab:** Tanti

- [x] Menghubungkan aplikasi dengan Supabase.
- [x] Menyiapkan konfigurasi koneksi.
- [x] Membuat migration database.
- [x] Melakukan pemeriksaan akhir terhadap keamanan dan integrasi backend.

## T04 — Autentikasi dan Profil Pengguna
**Penanggung jawab:** Tanti

- [x] Membuat fitur registrasi dan login.
- [x] Menghubungkan autentikasi dengan Supabase.
- [x] Menyiapkan role Customer, Manager, dan Admin.
- [x] Membuat pengelolaan profil pengguna.
- [x] Melakukan pengujian ulang seluruh alur autentikasi dan hak akses.

## T05 — Halaman Utama dan Navigasi
**Penanggung jawab:** Putri

- [x] Membuat halaman utama Customer.
- [x] Menyiapkan navigasi antarhalaman.
- [x] Menghubungkan halaman dengan data aplikasi.
- [~] Memeriksa konsistensi navigasi dan tampilan.

## T06 — Daftar dan Pencarian Venue
**Penanggung jawab:** Putri

- [x] Membuat tampilan daftar venue.
- [x] Mengambil data venue dari Supabase.
- [~] Memeriksa fungsi pencarian dan penyaringan data.
- [~] Memeriksa loading, empty, dan error state.

## T07 — Detail Venue dan Lapangan
**Penanggung jawab:** Putri

- [x] Membuat halaman detail venue.
- [x] Menampilkan informasi lapangan.
- [x] Menampilkan informasi harga.
- [~] Memeriksa kelengkapan data dan tampilan detail.

## T08 — Jadwal Lapangan
**Penanggung jawab:** Putri

- [x] Membuat tampilan jadwal lapangan.
- [x] Menghubungkan jadwal dengan database.
- [x] Menyediakan pilihan durasi pemesanan.
- [~] Memeriksa kembali ketersediaan jadwal dan validasi waktu.

## T09 — Pengajuan Pemesanan
**Penanggung jawab:** Putri

- [x] Membuat formulir booking.
- [x] Menghubungkan pengajuan booking dengan backend.
- [x] Menyimpan data pemesanan.
- [~] Memeriksa validasi formulir dan alur pengajuan booking.

## T10 — Pencegahan Jadwal Bentrok
**Penanggung jawab:** Tanti

- [x] Menyiapkan validasi jadwal pada database.
- [x] Membuat constraint pencegahan pemesanan bertumpang tindih.
- [x] Melakukan pengujian skenario pemesanan bersamaan dan perubahan status booking.

## T11 — Riwayat dan Detail Pemesanan
**Penanggung jawab:** Putri

- [x] Membuat halaman riwayat booking.
- [x] Membuat halaman detail booking.
- [x] Menampilkan status pemesanan.
- [x] Menyediakan fitur pembatalan booking.
- [~] Memeriksa kembali seluruh alur riwayat dan pembatalan.

## T12 — Dashboard Manager
**Penanggung jawab:** Tasya

- [x] Membuat dashboard Manager.
- [x] Menghubungkan dashboard dengan data backend.
- [x] Menampilkan informasi pengelolaan venue.
- [~] Memeriksa data dan hak akses Manager.

## T13 — Pengelolaan Venue dan Lapangan
**Penanggung jawab:** Tasya

- [x] Membuat fitur pengelolaan lapangan.
- [x] Menghubungkan pengelolaan lapangan dengan Supabase.
- [x] Menyesuaikan akses berdasarkan penugasan Manager.
- [~] Memeriksa validasi dan konsistensi data lapangan.

## T14 — Pengelolaan Jadwal dan Booking Manager
**Penanggung jawab:** Tasya

- [x] Membuat halaman pengelolaan jadwal.
- [x] Membuat fitur persetujuan booking.
- [x] Membuat fitur penolakan booking.
- [~] Memeriksa kembali perubahan status dan pembaruan data.

## T15 — Pembayaran Manual
**Penanggung jawab:** Putri dan Tasya
**Integrasi backend:** Tanti

- [x] Menampilkan informasi pembayaran.
- [x] Menyediakan unggah bukti pembayaran.
- [x] Menghubungkan penyimpanan bukti dengan Supabase Storage.
- [x] Menyediakan tampilan bukti pembayaran untuk Manager.
- [x] Membuat fitur penerimaan dan penolakan pembayaran.
- [x] Melakukan pemeriksaan akhir alur pembayaran dari Customer sampai verifikasi Manager.

## T16 — Dashboard dan Pengelolaan Admin
**Penanggung jawab:** Mila
**Integrasi backend:** Tanti

- [x] Membuat dashboard Admin.
- [x] Membuat pengelolaan role pengguna.
- [x] Membuat penugasan Manager ke venue.
- [x] Membuat penghapusan penugasan Manager.
- [x] Memeriksa kembali keamanan fungsi dan hak akses Admin.

## T17 — GPS dan Navigasi Venue
**Penanggung jawab:** Putri
**Integrasi backend:** Tanti

- [x] Menambahkan koordinat lokasi venue.
- [x] Menghubungkan lokasi venue dengan fitur navigasi.
- [x] Menguji pembukaan Google Maps pada perangkat Android.
- [x] Memeriksa penanganan izin lokasi dan kondisi lokasi yang tidak tersedia.

## T18 — Firebase Cloud Messaging dan Notifikasi
**Penanggung jawab:** Tanti

- [x] Mengintegrasikan Firebase Messaging pada Android.
- [x] Menyiapkan registrasi token perangkat.
- [x] Menyimpan token perangkat pada Supabase.
- [x] Menyiapkan trigger notifikasi perubahan status booking dan pembayaran.
- [x] Menyiapkan Supabase Edge Function untuk pengiriman push notification.
- [x] Melakukan pengujian end-to-end lintas perangkat.

## T19 — Pengujian dan Perbaikan Aplikasi
**Penanggung jawab:** Seluruh anggota sesuai modul masing-masing.

- [x] Menjalankan `flutter analyze`.
- [x] Menjalankan `flutter test`.
- [x] Melakukan pengujian awal pada perangkat Android.
- [x] Menguji kembali seluruh fitur berdasarkan skenario pengguna.
- [x] Memeriksa loading, empty, error, dan validasi input.
- [x] Melakukan pengujian integrasi antarrole.
- [x] Menyelesaikan seluruh pengujian penerimaan aplikasi.

## T20 — Dokumentasi Proyek
**Penanggung jawab:** Tanti dengan kontribusi seluruh anggota.

- [x] Menyusun `docs/PRD.md`.
- [x] Menyusun `AGENTS.md`.
- [x] Menyusun `docs/ARCHITECTURE.md`.
- [x] Menyusun dan memperbarui `docs/TASKS.md`.
- [x] Menyusun `README.md`.
- [x] Membuat draf AI-log untuk setiap anggota berdasarkan pekerjaan yang tercatat.
- [x] Memeriksa kesesuaian dokumentasi dengan implementasi aplikasi.
- [x] Meminta setiap anggota memeriksa dan melengkapi AI-log masing-masing.

## T21 — GitHub dan Kolaborasi Tim
**Penanggung jawab:** Seluruh anggota.

- [x] Membuat repository GitHub.
- [x] Menginisialisasi Git pada proyek lokal.
- [x] Menghubungkan repository lokal dengan remote GitHub.
- [x] Mengunggah source code dan dokumentasi.
- [x] Mencatat kontribusi setiap anggota menggunakan akun GitHub masing-masing.
- [x] Menyusun commit berdasarkan perubahan yang benar-benar dikerjakan.
- [x] Memastikan setiap anggota memahami kontribusi kodenya.

## T22 — Finalisasi dan Rilis
**Penanggung jawab:** Seluruh anggota.

- [x] Menyelesaikan pengujian akhir aplikasi.
- [x] Memastikan konfigurasi produksi aman.
- [x] Membuat APK final.
- [x] Menguji APK final pada perangkat Android.
- [x] Membuat GitHub Release.
- [x] Menyiapkan video demonstrasi aplikasi.
- [x] Menyiapkan dokumen dan bukti pengumpulan UAS.

---

## Catatan Pengembangan

1. Pengembangan dilakukan berdasarkan urutan dan ketergantungan task.
2. Setiap anggota bertanggung jawab terhadap modul yang telah disepakati.
3. Task hanya boleh ditandai selesai setelah kriteria keberhasilannya diverifikasi.
4. Setiap pekerjaan yang menggunakan bantuan AI dicatat dalam `docs/ai-log/<NIM_atau_Nama>.md`.
5. Prompt asli dicatat sesuai percakapan. Jika tidak tersedia, gunakan keterangan prompt dirangkum atau direkonstruksi.
6. Tidak diperbolehkan membuat riwayat commit, tanggal pengerjaan, prompt, atau hasil pengujian palsu.
7. Setiap anggota harus memahami kode dan mampu menjelaskan alur Screen → Provider → Repository → Database.
8. Kredensial, password, access token, dan private key tidak boleh dimasukkan ke repository maupun AI-log.

**Target akhir:** Menghasilkan aplikasi TennisBook yang telah diuji, terdokumentasi, dapat dijalankan pada perangkat Android, dan siap dipresentasikan serta dikumpulkan.
