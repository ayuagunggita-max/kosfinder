import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/views/home/kos_list_screen.dart';
import 'package:kosfinder/views/widgets/kos_card.dart';

void main() {
  group('KosListScreen Widget Tests (Task T03)', () {
    final mockKosList = [
      {
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'name': 'Kos Cempaka Putih',
        'location': 'Singaraja Utara',
        'price': 650000,
        'total_rooms': 6,
        'available_rooms': 3,
        'facilities': ['Wi-Fi', 'AC'],
        'contact_phone': '081234567890',
        'description': 'Kamar bersih dan nyaman.',
        'created_at': '2026-11-28T02:00:00.000Z',
      },
      {
        'id': 'kos-2',
        'owner_id': 'owner-2',
        'name': 'Kos Melati Raya',
        'location': 'Singaraja Selatan',
        'price': 900000,
        'total_rooms': 4,
        'available_rooms': 0,
        'facilities': ['Wi-Fi', 'Kamar Mandi Dalam', 'AC'],
        'contact_phone': '089999999999',
        'description': 'Kamar mandi dalam.',
        'created_at': '2026-11-28T01:00:00.000Z',
      },
    ];

    testWidgets(
        'US01-AC1: Menampilkan daftar kartu kos dan badge ketersediaan / Penuh',
        (tester) async {
      final repository = KosRepository(
        customFetcher: () async => mockKosList,
      );
      final provider = KosProvider(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          home: KosListScreen(provider: provider),
        ),
      );

      // Tunggu hingga post frame callback dan fetch data selesai
      await tester.pumpAndSettle();

      // Verifikasi kartu kos ditampilkan
      expect(find.byType(KosCard), findsNWidgets(2));
      expect(find.text('Kos Cempaka Putih'), findsOneWidget);
      expect(find.text('Singaraja Utara'), findsOneWidget);
      expect(find.text('Rp 650.000 / bulan'), findsOneWidget);
      expect(find.text('3 Tersedia'), findsOneWidget);

      // Verifikasi kos dengan kamar 0 menampilkan badge Penuh
      expect(find.text('Kos Melati Raya'), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
    });

    testWidgets(
        'US01-AC2: Menampilkan pesan "Belum ada data kos yang tersedia" saat data kosong',
        (tester) async {
      final repository = KosRepository(
        customFetcher: () async => [],
      );
      final provider = KosProvider(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          home: KosListScreen(provider: provider),
        ),
      );

      await tester.pumpAndSettle();

      // Verifikasi tidak ada KosCard yang dirender
      expect(find.byType(KosCard), findsNothing);

      // Verifikasi pesan empty state dan ilustrasi ikon
      expect(find.text('Belum ada data kos yang tersedia'), findsOneWidget);
      expect(find.byIcon(Icons.home_work_outlined), findsOneWidget);
    });

    testWidgets(
        'US01-AC3: Menampilkan pesan error dan tombol Coba Lagi saat gagal koneksi',
        (tester) async {
      bool shouldFail = true;
      final repository = KosRepository(
        customFetcher: () async {
          if (shouldFail) {
            throw Exception('Timeout koneksi');
          }
          return mockKosList;
        },
      );
      final provider = KosProvider(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          home: KosListScreen(provider: provider),
        ),
      );

      await tester.pumpAndSettle();

      // Verifikasi pesan kesalahan ramah pengguna dan tombol Coba Lagi
      expect(
        find.text('Gagal memuat data kos. Periksa koneksi internet Anda.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      // Simulasi menekan tombol Coba Lagi setelah koneksi pulih
      shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      // Verifikasi data berhasil dimuat setelah retry
      expect(find.byType(KosCard), findsNWidgets(2));
      expect(find.text('Kos Cempaka Putih'), findsOneWidget);
    });

    test('KosCard.formatRupiah memformat nominal dengan titik ribuan', () {
      expect(KosCard.formatRupiah(500000), 'Rp 500.000');
      expect(KosCard.formatRupiah(1250000), 'Rp 1.250.000');
      expect(KosCard.formatRupiah(0), 'Rp 0');
    });
  });
}
