# kosfinder

A new Flutter project for KosFinder application.

## Cara Menjalankan

Aplikasi ini menggunakan Supabase sebagai backend dan autentikasi. Kredensial `SUPABASE_URL` dan `SUPABASE_ANON_KEY` **tidak ditulis di dalam kode sumber**, melainkan dibaca melalui opsi `--dart-define` saat aplikasi dijalankan atau di-build.

### 1. Menjalankan Aplikasi (Mode Debug)

Gunakan perintah `flutter run` dengan menyertakan nilai URL dan Anon Key Supabase Anda.

#### Contoh dengan nilai palsu (placeholder):

**Bash / macOS / Linux:**
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://contohprojectid.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-palsu-eyJhYmMxMjM...
```

**Windows PowerShell:**
```powershell
flutter run `
  --dart-define="SUPABASE_URL=https://contohprojectid.supabase.co" `
  --dart-define="SUPABASE_ANON_KEY=contoh-anon-key-palsu-eyJhYmMxMjM..."
```

**Windows Command Prompt (CMD):**
```cmd
flutter run --dart-define=SUPABASE_URL=https://contohprojectid.supabase.co --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-palsu-eyJhYmMxMjM...
```

### 2. Membangun Berkas APK (Release Build)

Untuk membangun file instalasi APK Android:

```bash
flutter build apk \
  --dart-define=SUPABASE_URL=https://contohprojectid.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-palsu-eyJhYmMxMjM...
```

> **Catatan:** Ganti nilai `https://contohprojectid.supabase.co` dan `contoh-anon-key-palsu-eyJhYmMxMjM...` dengan URL serta Anon Key asli dari dasbor proyek Supabase Anda sebelum menjalankan perintah di atas.

---

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
