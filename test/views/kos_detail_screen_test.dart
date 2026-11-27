import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/views/detail/kos_detail_screen.dart';
import 'package:kosfinder/views/widgets/kos_card.dart';

/// Widget test untuk halaman detail kos (Task T04).
///
/// Memvalidasi kriteria US04-AC1 (tampilan detail lengkap) dan
/// US04-AC2 (penanganan kegagalan koneksi saat buka detail).
void main() {
  // Data kos contoh dengan semua fasilitas standar.
  final kosLengkap = Kos(
    id: 'kos-detail-1',
    ownerId: 'owner-1',
    nama: 'Kos Anggrek Indah',
    lokasi: 'Jl. Anggrek No. 5, Singaraja',
    harga: 750000,
    totalKamar: 8,
    kamarTersedia: 3,
    fasilitas: ['Wi-Fi', 'AC', 'Kasur', 'Lemari'],
    noHp: '081234567890',
    deskripsi: 'Kos strategis dekat kampus, bersih dan aman.',
    createdAt: DateTime.parse('2026-11-01T00:00:00.000Z'),
  );

  // Data kos dengan kamar tersedia = 0 (Penuh).
  final kosPenuh = Kos(
    id: 'kos-detail-2',
    ownerId: 'owner-2',
    nama: 'Kos Mawar Sejahtera',
    lokasi: 'Jl. Mawar No. 12, Singaraja Selatan',
    harga: 500000,
    totalKamar: 4,
    kamarTersedia: 0,
    fasilitas: const [],
    noHp: '089988776655',
    deskripsi: '',
    createdAt: DateTime.parse('2026-10-15T00:00:00.000Z'),
  );

  group('KosDetailScreen Widget Tests (Task T04)', () {
    // ───────────────────────────────────────────────────────────────────────
    // US04-AC1: Tampilan detail lengkap saat koneksi normal
    // ───────────────────────────────────────────────────────────────────────

    testWidgets(
      'US04-AC1: Menampilkan nama kos pada AppBar',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        // Tidak trigger fetch (detailFetcher = null, Supabase tidak terkonfigurasi)
        await tester.pump();

        // Nama kos tampil di AppBar
        expect(find.text('Kos Anggrek Indah'), findsWidgets);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan alamat/lokasi kos',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(
          find.text('Jl. Anggrek No. 5, Singaraja'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan harga sewa bulanan dalam format Rupiah',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        // Format: "Rp 750.000 / bulan"
        expect(
          find.text(
            '${KosCard.formatRupiah(kosLengkap.harga)} / bulan',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan badge ketersediaan kamar (kamar tersedia > 0)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        // Badge: "3 Kamar Tersedia"
        expect(
          find.text('${kosLengkap.kamarTersedia} Kamar Tersedia'),
          findsOneWidget,
        );
        expect(find.text('Penuh'), findsNothing);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan badge "Penuh" saat kamar tersedia = 0',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosPenuh),
          ),
        );
        await tester.pump();

        expect(find.text('Penuh'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan total kamar dan sisa kamar',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('${kosLengkap.totalKamar} kamar'), findsOneWidget);
        // "3 kamar" untuk kamar tersedia
        expect(
          find.text('${kosLengkap.kamarTersedia} kamar'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan label "0 (Penuh)" pada kamar tersedia saat penuh',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosPenuh),
          ),
        );
        await tester.pump();

        expect(find.text('0 (Penuh)'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan daftar fasilitas yang dimiliki kos',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('Wi-Fi'), findsOneWidget);
        expect(find.text('AC'), findsOneWidget);
        expect(find.text('Kasur'), findsOneWidget);
        expect(find.text('Lemari'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan pesan kosong fasilitas jika tidak ada fasilitas',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosPenuh),
          ),
        );
        await tester.pump();

        expect(
          find.text('Tidak ada informasi fasilitas khusus.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan deskripsi kos',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(
          find.text('Kos strategis dekat kampus, bersih dan aman.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan placeholder deskripsi saat deskripsi kosong',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosPenuh),
          ),
        );
        await tester.pump();

        expect(
          find.text('Tidak ada deskripsi tambahan untuk kos ini.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan nomor telepon/WhatsApp pemilik sebagai teks biasa',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('081234567890'), findsOneWidget);
        // Verifikasi tidak ada tombol deep-link (tombol phone/WA otomatis)
        expect(find.byIcon(Icons.open_in_new), findsNothing);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan label seksi "Alamat & Lokasi"',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('Alamat & Lokasi'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan label seksi "Fasilitas"',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('Fasilitas'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan label seksi "Deskripsi"',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('Deskripsi'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan label seksi "Kontak Pemilik"',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.text('Kontak Pemilik'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC1: Menampilkan tombol Muat Ulang di AppBar',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kosLengkap),
          ),
        );
        await tester.pump();

        expect(find.byIcon(Icons.refresh), findsOneWidget);
      },
    );

    // ───────────────────────────────────────────────────────────────────────
    // US04-AC2: Penanganan kegagalan koneksi saat buka detail
    // ───────────────────────────────────────────────────────────────────────

    testWidgets(
      'US04-AC2: Menampilkan pesan error dan tombol "Muat Ulang" saat fetcher gagal',
      (tester) async {
        // Simulasikan fetcher yang selalu gagal (koneksi terputus)
        Future<Kos> fetcher(_) async {
          throw Exception('Koneksi terputus');
        }

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(
              kos: kosLengkap,
              detailFetcher: fetcher,
            ),
          ),
        );

        // Tunggu fetch gagal dan state di-rebuild
        await tester.pumpAndSettle();

        expect(
          find.text('Gagal memuat detail kos. Periksa koneksi internet Anda.'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
        expect(find.text('Muat Ulang'), findsOneWidget);
      },
    );

    testWidgets(
      'US04-AC2: Menekan "Muat Ulang" memanggil ulang fetcher dan memuat data',
      (tester) async {
        int callCount = 0;
        // Gagal di percobaan pertama, berhasil di percobaan kedua
        Future<Kos> fetcher(_) async {
          callCount++;
          if (callCount == 1) {
            throw Exception('Timeout');
          }
          return kosLengkap;
        }

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(
              kos: kosLengkap,
              detailFetcher: fetcher,
            ),
          ),
        );

        // Tunggu fetch pertama gagal
        await tester.pumpAndSettle();

        // Verifikasi error ditampilkan
        expect(find.text('Muat Ulang'), findsOneWidget);

        // Tekan tombol Muat Ulang
        await tester.tap(find.text('Muat Ulang'));
        await tester.pumpAndSettle();

        // Verifikasi error hilang dan konten detail muncul kembali
        expect(find.text('Muat Ulang'), findsNothing);
        expect(find.text('Jl. Anggrek No. 5, Singaraja'), findsOneWidget);
        expect(callCount, equals(2));
      },
    );

    testWidgets(
      'US04-AC2: Menampilkan loading indicator saat fetcher sedang berjalan',
      (tester) async {
        // Fetcher yang tidak pernah selesai (menggantung)
        Future<Kos> fetcher(_) async {
          await Future<void>.delayed(const Duration(seconds: 60));
          return kosLengkap;
        }

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(
              kos: kosLengkap,
              detailFetcher: fetcher,
            ),
          ),
        );

        // Trigger post-frame callback, tapi jangan tunggu fetch selesai
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Bersihkan timer yang tertunda
        await tester.pump(const Duration(seconds: 60));
      },
    );
  });
}
