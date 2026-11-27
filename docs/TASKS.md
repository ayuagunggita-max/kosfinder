# Daftar Rincian Task (TASKS.md) - KosFinder

Dokumen ini memuat daftar rincian task pengerjaan proyek **KosFinder** berdasarkan `docs/PRD.md` dan standar arsitektur clean architecture berlapis (Model, Repository, Provider, UI) pada Flutter dan Supabase. Task disusun secara berurutan dalam 5 *Vertical Slice*, di mana setiap slice menghasilkan versi aplikasi yang dapat dikompilasi dan dijalankan (*runnable*).

---

## Ringkasan Vertical Slice

1. **Slice 1:** Daftar dan Detail Kos (Katalog publik, penanganan data/koneksi, detail kos, dan halaman About)
2. **Slice 2:** Pencarian dan Filter (Pencarian berbasis lokasi case-insensitive, filter harga maksimal & fasilitas)
3. **Slice 3:** Login Pemilik (Autentikasi Supabase: registrasi, login, logout, dan proteksi sesi)
4. **Slice 4:** Tambah, Ubah, Hapus Kos Milik Sendiri (Manajemen properti kos oleh pemilik terautentikasi)
5. **Slice 5 (Bonus):** Ketersediaan Kamar (Pembaruan cepat ketersediaan kamar < 30 detik dan indikator badge otomatis)

---

## Slice 1: Daftar dan Detail Kos

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T01 | Membuat model Kos dan parser JSON dari Supabase | US01-AC1, US04-AC1 | `lib/models/kos_model.dart`, `lib/core/supabase_client.dart` | Jalankan unit test `flutter test test/models/kos_model_test.dart` untuk validasi parsing JSON | Pending |
| T02 | Mengimplementasikan repository dan provider untuk mengambil daftar kos dari Supabase | US01-AC1, US01-AC2, US01-AC3 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart` | Jalankan unit test `flutter test test/repositories/kos_repository_test.dart` untuk mock fetch data | Pending |
| T03 | Membangun UI katalog kos publik dengan kartu kos, badge ketersediaan/Penuh, empty state, dan retry error | US01-AC1, US01-AC2, US01-AC3 | `lib/views/home/kos_list_screen.dart`, `lib/views/widgets/kos_card.dart`, `lib/main.dart` | Jalankan widget test `flutter test test/views/kos_list_screen_test.dart` dan `flutter run` untuk cek list | Pending |
| T04 | Membangun UI halaman detail kos lengkap (fasilitas, alamat, kontak teks, deskripsi) dan penanganan error | US04-AC1, US04-AC2 | `lib/views/detail/kos_detail_screen.dart`, `lib/views/home/kos_list_screen.dart` | Jalankan widget test `flutter test test/views/kos_detail_screen_test.dart` dan klik kartu di UI | Pending |
| T05 | Membangun halaman About yang menampilkan identitas pengembang (NIM: 2415051010, Nama: I Gusti Ayu Agung Gita Udiani) | Dokumen AGENTS.md Bagian 7 | `lib/views/about/about_screen.dart`, `lib/views/home/kos_list_screen.dart` | Buka menu navigasi About pada aplikasi dan verifikasi teks NIM dan Nama pengembang | Pending |

---

## Slice 2: Pencarian dan Filter

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T06 | Menambahkan logika pencarian teks lokasi case-insensitive pada repository dan provider | US02-AC1, US02-AC2 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart` | Jalankan unit test query pencarian lokasi pada `flutter test test/providers/kos_provider_test.dart` | Pending |
| T07 | Menambahkan widget kolom pencarian di katalog kos beserta penanganan pesan "Tidak ditemukan kos di area tersebut" | US02-AC1, US02-AC2 | `lib/views/home/kos_list_screen.dart`, `lib/views/widgets/search_bar_widget.dart` | Ketik nama lokasi cocok dan tidak cocok di search bar lalu periksa hasil tampilan katalog | Pending |
| T08 | Mengimplementasikan logika penyaringan berdasarkan batas harga sewa maksimal dan checklist 5 fasilitas | US03-AC1, US03-AC2 | `lib/providers/kos_provider.dart` | Jalankan unit test filter harga dan fasilitas pada `flutter test test/providers/kos_provider_test.dart` | Pending |
| T09 | Membangun modal bottom sheet filter harga dan fasilitas beserta tombol reset dan pesan filter kosong | US03-AC1, US03-AC2 | `lib/views/widgets/filter_bottom_sheet.dart`, `lib/views/home/kos_list_screen.dart` | Buka modal filter, atur slider harga dan centang fasilitas, terapkan, lalu uji tombol reset filter | Pending |

---

## Slice 3: Login Pemilik

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T10 | Mengimplementasikan AuthRepository dan AuthProvider untuk autentikasi Supabase (daftar, masuk, keluar, sesi aktif) | US05-AC1, US05-AC2, US05-AC3, US05-AC4 | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart` | Jalankan unit test `flutter test test/repositories/auth_repository_test.dart` untuk alur auth | Pending |
| T11 | Membangun UI halaman login dan registrasi pemilik kos dengan validasi formulir dan penanganan pesan kesalahan | US05-AC1, US05-AC2, US05-AC3 | `lib/views/auth/login_screen.dart`, `lib/views/auth/register_screen.dart`, `lib/views/home/kos_list_screen.dart` | Coba login kredensial salah (pesan error muncul) dan coba daftar/login valid (berhasil masuk) | Pending |
| T12 | Membangun UI dashboard pemilik kos dan tombol aksi logout yang mengembalikan pengguna ke katalog publik | US05-AC1, US05-AC4 | `lib/views/owner/owner_dashboard_screen.dart`, `lib/main.dart` | Tekan tombol logout di dashboard dan verifikasi bahwa sesi berakhir lalu dialihkan ke katalog tamu | Pending |

---

## Slice 4: Tambah, Ubah, Hapus Kos Milik Sendiri

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T13 | Mengimplementasikan fungsi query kos milik pemilik yang login dan menampilkannya pada dashboard pemilik | US06-AC1, US07-AC1, US08-AC1 | `lib/repositories/kos_repository.dart`, `lib/providers/owner_kos_provider.dart`, `lib/views/owner/owner_dashboard_screen.dart` | Login sebagai pemilik dan pastikan hanya kos dengan owner_id sesuai auth.uid() yang tampil | Pending |
| T14 | Membangun UI dan logika formulir tambah kos baru dengan validasi form (nama, harga > 0, kamar, HP valid) | US06-AC1, US06-AC2 | `lib/views/owner/add_edit_kos_screen.dart`, `lib/providers/owner_kos_provider.dart` | Submit form kosong/tidak valid (muncul peringatan) dan submit data lengkap (kos tersimpan) | Pending |
| T15 | Membangun fitur ubah data kos milik sendiri beserta validasi perubahan dan sinkronisasi data ke Supabase | US07-AC1, US07-AC2 | `lib/views/owner/add_edit_kos_screen.dart`, `lib/providers/owner_kos_provider.dart` | Buka menu edit pada salah satu kos pemilik, ubah informasi kos, simpan, dan verifikasi perubahannya | Pending |
| T16 | Mengimplementasikan fitur hapus kos permanen (hard delete) disertai dialog konfirmasi pembatalan dan persetujuan | US08-AC1, US08-AC2 | `lib/views/owner/owner_dashboard_screen.dart`, `lib/providers/owner_kos_provider.dart` | Klik hapus lalu pilih Batal (kos tetap ada); klik hapus lalu pilih Hapus (kos terhapus permanen) | Pending |

---

## Slice 5 (Bonus): Ketersediaan Kamar

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T17 | Membangun dialog aksi cepat pengubah jumlah kamar tersedia (stepper/counter) langsung dari kartu kos pemilik | US07-AC1, NFR-USE-02 | `lib/views/owner/widgets/quick_availability_dialog.dart`, `lib/views/owner/owner_dashboard_screen.dart` | Buka aksi cepat ketersediaan kamar pada dashboard pemilik, sesuaikan jumlah kamar, dan simpan | Pending |
| T18 | Mengimplementasikan tombol cepat satu-klik "Tandai Penuh" (set kamar tersedia = 0) dan sinkronisasi badge katalog | US07-AC1, US01-AC1 | `lib/providers/owner_kos_provider.dart`, `lib/views/owner/owner_dashboard_screen.dart`, `lib/views/widgets/kos_card.dart` | Klik tombol "Tandai Penuh" pada kos pemilik dan pastikan status kos langsung menampilkan badge "Penuh" | Pending |
