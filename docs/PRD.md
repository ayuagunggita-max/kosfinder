# Product Requirements Document (PRD) - KosFinder
**Versi:** 0.1.0 (MVP)  
**Target Platform:** Android (Flutter + Provider + Supabase)

---

## 1. Masalah dan Tujuan yang Bisa Diukur

### 1.1 Masalah
* Informasi ketersediaan dan fasilitas kos tersebar di berbagai media sosial dan grup chat tanpa format terpusat.
* Pencari kos menghabiskan waktu lama untuk membandingkan harga, fasilitas, dan ketersediaan kamar.
* Pemilik kos kesulitan memperbarui status ketersediaan kamar secara cepat dan terpusat saat kamar terisi atau kosong.

### 1.2 Tujuan yang Bisa Diukur (Measurable Goals)
* **Efisiensi Pencarian:** Pencari kos dapat menemukan dan memfilter kos sesuai kriteria (harga & fasilitas) dalam waktu < 60 detik.
* **Kecepatan Respons Data:** Waktu pemuatan daftar kos < 2 detik pada koneksi internet seluler standar (bebas beban aset gambar).
* **Kemudahan Pembaruan Kamar:** Pemilik kos dapat mengubah status ketersediaan kamar dalam < 30 detik setelah login.
* **Stabilitas Sistem:** 100% skenario kegagalan jaringan dan data kosong tertangani secara elegan tanpa crash aplikasi.

---

## 2. Pengguna

1. **Pencari Kos (Publik / Tamu):**
   * Mahasiswa atau masyarakat umum yang mencari kos di sekitar area tertentu.
   * Menggunakan aplikasi tanpa perlu mendaftar atau login.
2. **Pemilik Kos:**
   * Pengelola atau pemilik satu atau lebih properti kos.
   * Wajib memiliki akun dan login untuk mendaftarkan dan mengelola kos miliknya.

---

## 3. Scope Versi 1 (v0.1.0)

### 3.1 Yang Masuk (In-Scope)
* **Akses Publik (Pencari Kos):**
  * Melihat katalog kos publik dalam bentuk kartu dengan ikon informatif (tanpa gambar/foto), diurutkan berdasarkan waktu pembuatan terbaru (*created_at* terbaru).
  * Indikator status kamar: badge **"Penuh"** jika kamar tersedia = 0, atau menampilkan jumlah kamar tersedia.
  * Pencarian lokasi berbasis teks bebas tidak sensitif huruf besar/kecil (*case-insensitive*).
  * Penyaringan (filter) berdasarkan harga sewa maksimum dan pilihan fasilitas (checkbox: Wi-Fi, Kamar Mandi Dalam, AC, Kasur, Lemari).
  * Melihat halaman detail kos lengkap, termasuk fasilitas, alamat/lokasi, harga, ketersediaan kamar, deskripsi, dan teks nomor kontak pemilik.
* **Fitur Pemilik Kos:**
  * Registrasi, Login, dan Logout menggunakan Email & Password standar via Supabase Auth.
  * Dukungan *multi-property* (satu akun dapat mengelola lebih dari satu kos).
  * Menambah properti kos baru (nama kos, lokasi, harga bulanan > 0, total kamar, kamar tersedia, fasilitas, nomor HP [8–15 digit angka/tanda +], deskripsi).
  * Mengubah data kos miliknya sendiri (termasuk update ketersediaan kamar dengan aturan `0 <= kamar_tersedia <= total_kamar`).
  * Menghapus kos miliknya sendiri secara permanen (*hard delete*) dengan dialog konfirmasi.

### 3.2 Yang TIDAK Masuk (Out-of-Scope)
* Kategori tipe gender kos (Putra, Putri, Campur).
* Fitur reset password / lupa password via email.
* Pembayaran sewa secara online/payment gateway.
* Fitur pesan/chat di dalam aplikasi (*in-app chat*).
* Sistem ulasan, rating, dan komentar.
* Rekomendasi pintar berbasis AI.
* Verifikasi identitas / KTP pemilik kos.
* Upload foto dari galeri/kamera maupun input tautan gambar eksternal.
* Integrasi peta interaktif (Google Maps API / GPS).
* Tombol otomatis deep-link WhatsApp (`wa.me`) atau pemanggil telepon otomatis.

---

## 4. Non-Functional Requirements (NFR)

| Kategori | ID | Pernyataan Kebutuhan (Dapat Diuji) |
| :--- | :--- | :--- |
| **Keamanan** | NFR-SEC-01 | Password akun pemilik dienkripsi dan dikelola secara aman oleh Supabase Auth; tidak pernah disimpan dalam bentuk *plaintext*. |
| | NFR-SEC-02 | Kebijakan Row Level Security (RLS) di database memastikan operasi UPDATE dan DELETE hanya diizinkan jika `owner_id == auth.uid()`. Upaya modifikasi kos milik orang lain ditolak dengan error 403. |
| | NFR-SEC-03 | API publik hanya memiliki akses *read-only* terhadap data kos tanpa mengekspos data kredensial pemilik. |
| **Keandalan** | NFR-REL-01 | Setiap kegagalan jaringan (timeout, offline) menampilkan pesan kesalahan yang ramah pengguna serta tombol *Retry*, tanpa membuat aplikasi *force close*. |
| | NFR-REL-02 | Operasi penghapusan data bersifat permanen (*hard delete*) dan wajib memicu dialog konfirmasi untuk mencegah hilangnya data secara tidak sengaja. |
| **Kemudahan Pakai** | NFR-USE-01 | Pencari kos langsung diarahkan ke katalog kos tanpa hambatan form login atau navigasi berbelit. |
| | NFR-USE-02 | Formulir tambah/edit kos menyediakan validasi *real-time* untuk input wajib: nama tidak boleh kosong, `harga > 0`, `0 <= kamar_tersedia <= total_kamar`, dan nomor HP valid (8–15 digit angka/tanda `+`). |
| **Performa** | NFR-PERF-01 | Tampilan awal katalog kos dirender dalam waktu < 2 detik pada koneksi 4G/Wi-Fi stabil. |
| | NFR-PERF-02 | Respons filter lokal dan pencarian teks dieksekusi dalam waktu < 500 ms. |
| **Privasi** | NFR-PRIV-01 | Nomor telepon pemilik kos yang ditampilkan hanya data yang secara sadar diinput pada form kos untuk keperluan kontak publik. |
| | NFR-PRIV-02 | Aplikasi tidak meminta izin perangkat sensitif (lokasi GPS, kontak perangkat, penyimpanan, kamera). |

---

## 5. User Stories

* **US01:** Sebagai **pencari kos**, saya ingin **melihat daftar seluruh kos yang tersedia diurutkan dari yang terbaru**, agar **saya dapat mengetahui pilihan kos terkini yang ada**.
* **US02:** Sebagai **pencari kos**, saya ingin **mencari kos berdasarkan teks lokasi/daerah**, agar **saya dapat menemukan kos di sekitar area yang saya tuju**.
* **US03:** Sebagai **pencari kos**, saya ingin **menyaring kos berdasarkan harga maksimal dan fasilitas**, agar **saya hanya melihat kos yang sesuai dengan anggaran dan kebutuhan saya**.
* **US04:** Sebagai **pencari kos**, saya ingin **melihat detail lengkap suatu kos**, agar **saya mengetahui informasi fasilitas terperinci dan nomor kontak pemilik kos**.
* **US05:** Sebagai **pemilik kos**, saya ingin **mendaftarkan akun, masuk, dan keluar (logout) menggunakan email/password**, agar **saya dapat mengelola kos saya dengan aman**.
* **US06:** Sebagai **pemilik kos**, saya ingin **menambahkan data kos baru**, agar **kos saya dapat dipublikasikan dan dilihat oleh pencari kos**.
* **US07:** Sebagai **pemilik kos**, saya ingin **mengubah informasi dan jumlah kamar kos milik saya**, agar **informasi kos selalu mutakhir**.
* **US08:** Sebagai **pemilik kos**, saya ingin **menghapus kos milik saya**, agar **kos yang sudah tidak beroperasi tidak lagi muncul di aplikasi**.

---

## 6. Acceptance Criteria

### US01: Melihat Daftar Kos
* **US01-AC1 (Data Normal):**
  * **Given** ada data kos di database,
  * **When** pencari kos membuka halaman utama aplikasi,
  * **Then** sistem menampilkan daftar kartu kos diurutkan dari yang terbaru dibuat (*created_at* terbaru), memuat nama kos, lokasi, harga bulanan, dan badge sisa kamar. Jika sisa kamar = 0, kartu menampilkan badge "Penuh".
* **US01-AC2 (Data Kosong):**
  * **Given** belum ada kos yang terdaftar di database,
  * **When** pencari kos membuka halaman utama,
  * **Then** sistem menampilkan ilustrasi/ikon dan pesan "Belum ada data kos yang tersedia".
* **US01-AC3 (Koneksi Gagal):**
  * **Given** perangkat pengguna tidak terhubung ke internet,
  * **When** pencari kos membuka halaman utama atau melakukan *pull-to-refresh*,
  * **Then** sistem menampilkan pesan kesalahan "Gagal memuat data. Periksa koneksi internet Anda" beserta tombol "Coba Lagi".

### US02: Mencari Kos Berdasarkan Lokasi
* **US02-AC1 (Pencarian Case-Insensitive):**
  * **Given** terdapat kos di lokasi "Banyuning",
  * **When** pencari kos memasukkan kata kunci "banyuning" atau "BANYUNING" pada kolom pencarian,
  * **Then** sistem menampilkan daftar kos di lokasi Banyuning.
* **US02-AC2 (Hasil Pencarian Kosong):**
  * **Given** daftar kos tersedia,
  * **When** pencari kos mencari lokasi yang tidak cocok dengan data mana pun (misal: "Kuta"),
  * **Then** sistem menampilkan pesan "Tidak ditemukan kos di area tersebut".

### US03: Menyaring Kos Berdasarkan Harga dan Fasilitas
* **US03-AC1 (Filter Cocok):**
  * **Given** daftar kos dengan variasi harga dan fasilitas,
  * **When** pencari kos menentukan harga maksimal Rp 800.000 dan memilih checklist fasilitas "Wi-Fi" serta "AC",
  * **Then** sistem hanya menampilkan kos dengan harga <= Rp 800.000 yang memiliki fasilitas Wi-Fi dan AC.
* **US03-AC2 (Filter Tidak Menemukan Hasil):**
  * **Given** daftar kos tersedia,
  * **When** pencari kos memasang kriteria filter yang terlalu ketat sehingga tidak ada kos yang memenuhi,
  * **Then** sistem menampilkan pesan "Tidak ada kos yang sesuai dengan filter yang dipilih" dan menyediakan tombol untuk mereset filter.

### US04: Melihat Detail Kos
* **US04-AC1 (Tampilan Detail):**
  * **Given** pencari kos berada di halaman daftar kos,
  * **When** memilih salah satu kartu kos,
  * **Then** sistem menampilkan halaman detail berisi nama, alamat/lokasi lengkap, harga bulanan, jumlah total & sisa kamar, daftar fasilitas tercentang, deskripsi, serta nomor telepon/WhatsApp pemilik dalam bentuk teks biasa.
* **US04-AC2 (Koneksi Gagal Saat Buka Detail):**
  * **Given** koneksi internet terputus sesaat setelah memilih kartu kos,
  * **When** halaman detail mencoba mengambil data terbaru,
  * **Then** sistem menampilkan pesan error koneksi dengan opsi untuk memuat ulang halaman.

### US05: Registrasi, Login, dan Logout Pemilik Kos
* **US05-AC1 (Registrasi Sukses):**
  * **Given** calon pemilik kos memasukkan email baru dan password valid (min. 6 karakter),
  * **When** menekan tombol "Daftar",
  * **Then** sistem mendaftarkan akun di Supabase Auth, otomatis mengarahkan ke dashboard pemilik, dan menampilkan sesi aktif.
* **US05-AC2 (Login Gagal - Kredensial Salah):**
  * **Given** pemilik kos memasukkan email atau password yang salah,
  * **When** menekan tombol "Masuk",
  * **Then** sistem menampilkan pesan error "Email atau password salah" dan tetap di halaman login.
* **US05-AC3 (Koneksi Gagal Saat Auth):**
  * **Given** tidak ada koneksi internet,
  * **When** pengguna menekan tombol "Masuk" atau "Daftar",
  * **Then** sistem menampilkan pesan "Tidak dapat terhubung ke server. Periksa jaringan Anda".
* **US05-AC4 (Logout Sukses):**
  * **Given** pemilik kos sedang berada dalam sesi login aktif,
  * **When** pemilik kos menekan tombol "Keluar" (Logout),
  * **Then** sistem mengakhiri sesi autentikasi Supabase dan mengarahkan pengguna kembali ke tampilan tamu/katalog publik.

### US06: Menambah Data Kos Baru
* **US06-AC1 (Tambah Kos Sukses):**
  * **Given** pemilik kos telah login dan berada di formulir tambah kos,
  * **When** mengisi seluruh data wajib (nama, lokasi, harga > 0, total kamar, kamar tersedia <= total kamar, fasilitas, nomor HP 8–15 digit angka/+) lalu menekan "Simpan",
  * **Then** data tersimpan di Supabase dengan `owner_id` sesuai akun pemilik dan kos muncul di daftar kos miliknya serta katalog publik.
* **US06-AC2 (Validasi Form Kosong/Tidak Valid):**
  * **Given** formulir tambah kos terbuka,
  * **When** pemilik membiarkan kolom nama kosong, harga <= 0, kamar tersedia > total kamar, atau nomor HP tidak sesuai format (bukan 8–15 digit angka/+) lalu menekan "Simpan",
  * **Then** sistem menandai kolom yang tidak valid dengan pesan peringatan dan menolak pengiriman form.

### US07: Mengubah Data Kos Milik Sendiri
* **US07-AC1 (Ubah Sukses):**
  * **Given** pemilik kos melihat daftar kos miliknya sendiri,
  * **When** mengubah jumlah kamar tersedia menjadi "0" lalu menekan "Perbarui",
  * **Then** data berhasil diperbarui di database dan status kos langsung menampilkan badge "Penuh".
* **US07-AC2 (Otorisasi: Upaya Mengubah Kos Milik Orang Lain):**
  * **Given** akun Pemilik A sedang aktif,
  * **When** terjadi manipulasi *request* atau akses langsung untuk mengubah data kos milik Pemilik B,
  * **Then** database Supabase menolak operasi (RLS Policy Violation / 403 Forbidden) dan data kos Pemilik B tetap tidak berubah.

### US08: Menghapus Data Kos Milik Sendiri
* **US08-AC1 (Konfirmasi dan Hapus Permanen):**
  * **Given** pemilik kos memilih aksi hapus pada salah satu kos miliknya,
  * **When** dialog konfirmasi "Apakah Anda yakin ingin menghapus kos ini secara permanen?" muncul dan pemilik memilih "Hapus",
  * **Then** sistem melakukan *hard delete* data kos dari tabel Supabase dan kos tersebut hilang dari daftar milik pemilik maupun katalog publik.
* **US08-AC2 (Batal Hapus):**
  * **Given** dialog konfirmasi hapus sedang terbuka,
  * **When** pemilik kos menekan tombol "Batal",
  * **Then** dialog tertutup dan data kos tetap ada tanpa perubahan.
