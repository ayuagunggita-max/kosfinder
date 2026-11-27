# Aturan Kerja Agen AI (AGENTS.md) - KosFinder

Dokumen ini memuat panduan, batasan, dan standar operasional bagi setiap Agen AI yang bekerja pada repository proyek **KosFinder**. Semua agen wajib mematuhi seluruh aturan di bawah ini.

---

## 1. Konteks Proyek & Dokumen Acuan

**KosFinder** adalah aplikasi mobile berbasis Flutter untuk pencarian dan pengelolaan kamar kos secara efisien, ringan, dan transparan.

Setiap pekerjaan wajib merujuk pada tiga dokumen acuan utama berikut:
* **`docs/PRD.md`**: Product Requirements Document (kebutuhan produk, spesifikasi fitur in-scope/out-of-scope, user persona, dan batasan fungsional).
* **`docs/ARCHITECTURE.md`**: Arsitektur teknis sistem, struktur direktori kode, standar layer (UI, Provider, Service/Repository), serta skema database.
* **`docs/TASKS.md`**: Daftar rincian task pengerjaan, estimasi, status, serta ID task resmi.

---

## 2. Cara Kerja Agen (Workflow & Constraints)

1. **Satu Task Per Permintaan:**
   * Kerjakan hanya satu task spesifik per permintaan/percakapan.
   * Jangan melompat atau mengerjakan task lain sebelum task saat ini selesai dan disetujui.
2. **Batasan Modifikasi File:**
   * Jangan mengubah file di luar cakupan task yang sedang dikerjakan.
   * Hindari modifikasi styling/formatting global atau refactoring yang tidak diminta.
3. **Rencana Sebelum Perubahan Besar:**
   * Untuk perubahan arsitektural, refactoring signifikan, atau perubahan skema data, buat rencana implementasi secara jelas terlebih dahulu sebelum menyentuh kode.
4. **Prinsip Kesederhanaan (KISS / YAGNI):**
   * Pilih solusi paling sederhana dan fungsional yang menyelesaikan masalah.
   * Hindari abstraksi berlebihan atau over-engineering.
5. **Larangan Penambahan Package:**
   * Jangan menambah package/dependensi baru ke `pubspec.yaml` tanpa persetujuan eksplisit dari pengguna.

---

## 3. Teknologi Utama (Tech Stack)

* **Framework UI:** Flutter (versi SDK stabil)
* **State Management:** Provider
* **Backend, Auth & Database:** Supabase

---

## 4. Keamanan (Security)

1. **Tidak Ada Kredensial di Kode:**
   * Dilarang keras menaruh API key sensitif, password, service role key, atau secret token langsung di dalam file kode sumber (*hardcoded*).
   * Konfigurasi rahasia harus dimuat via file environment (`.env`) yang telah masuk ke `.gitignore`.
2. **Larangan Service Role Key:**
   * Supabase `service_role` key **tidak pernah** boleh disertakan atau dipakai di aplikasi klien.
   * Aplikasi klien hanya boleh menggunakan Supabase URL dan `anon` public key.
3. **Penegakan Hak Akses via Row Level Security (RLS):**
   * Semua pembatasan akses data (siapa yang boleh membaca, menambah, mengubah, atau menghapus) wajib ditegakkan langsung di Supabase melalui kebijakan Row Level Security (RLS), bukan hanya mengandalkan pengecekan logika di sisi klien.

---

## 5. Standar Git & Commit

1. **Satu Task, Satu Commit:**
   * Setiap commit mewakili satu unit task yang tuntas.
2. **Format Pesan Commit:**
   * Pesan commit wajib mencantumkan **ID task** yang bersangkutan dari `docs/TASKS.md`.
   * Contoh format:
     * `feat(TASK-01): implementasi katalog kos publik`
     * `fix(TASK-03): perbaiki validasi ketersediaan kamar`
     * `docs(TASK-00): tambah dokumentasi aturan agen`

---

## 6. Definition of Done (DoD)

Sebuah task dianggap selesai dan siap diserahkan hanya jika:
1. `flutter analyze` bersih (0 error, 0 warning/lint issue).
2. `flutter test` lulus semua test suite tanpa kegagalan.
3. Aplikasi telah dijalankan dan diverifikasi di device / emulator sesuai skenario task.
4. **Laporan Pengujian:** Agen wajib melaporkan secara transparan bagian mana yang sudah diuji dan apa saja yang belum sempat/tidak bisa diuji secara otomatis.

---

## 7. Halaman About (Identitas Pengembang)

Aplikasi wajib menampilkan identitas pengembang berikut pada halaman **About**:
* **NIM:** `2415051010`
* **Nama:** `I Gusti Ayu Agung Gita Udiani`
