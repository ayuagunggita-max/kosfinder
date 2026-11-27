import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/views/home/kos_list_screen.dart';

void main() {
  group('KosListScreen Widget Tests', () {
    testWidgets('menampilkan daftar kos ketika data tersedia (US01-AC1)',
            (tester) async {
          final provider = KosProvider(
            repository: KosRepository(
              customFetcher: () async => [
                {
                  'id': 'kos-1',
                  'owner_id': 'owner-1',
                  'name': 'Kos Anggrek',
                  'location': 'Jimbaran',
                  'price': 500000,
                  'total_rooms': 10,
                  'available_rooms': 4,
                  'facilities': ['Wi-Fi'],
                  'contact_phone': '081234567890',
                },
              ],
            ),
          );

          await tester.pumpWidget(
            MaterialApp(home: KosListScreen(provider: provider)),
          );
          await tester.pumpAndSettle();

          expect(find.text('Kos Anggrek'), findsOneWidget);
          expect(find.text('Jimbaran'), findsOneWidget);
        });

    testWidgets('menampilkan pesan kosong ketika tidak ada data kos (US01-AC2)',
            (tester) async {
          final provider = KosProvider(
            repository: KosRepository(customFetcher: () async => []),
          );

          await tester.pumpWidget(
            MaterialApp(home: KosListScreen(provider: provider)),
          );
          await tester.pumpAndSettle();

          expect(find.text('Belum ada data kos yang tersedia'), findsOneWidget);
        });

    testWidgets(
        'menampilkan pesan error dan tombol Coba Lagi saat gagal memuat (US01-AC3)',
            (tester) async {
          final provider = KosProvider(
            repository: KosRepository(
              customFetcher: () async => throw Exception('Network error'),
            ),
          );

          await tester.pumpWidget(
            MaterialApp(home: KosListScreen(provider: provider)),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Gagal memuat data kos. Periksa koneksi internet Anda.'),
            findsOneWidget,
          );
          expect(find.text('Coba Lagi'), findsOneWidget);
        });

    testWidgets(
        'menampilkan tombol filter dan membuka modal FilterBottomSheet (US03-AC1, US03-AC2)',
            (tester) async {
          final provider = KosProvider(
            repository: KosRepository(
              customFetcher: () async => [
                {
                  'id': 'kos-1',
                  'owner_id': 'owner-1',
                  'name': 'Kos Anggrek',
                  'location': 'Jimbaran',
                  'price': 500000,
                  'total_rooms': 10,
                  'available_rooms': 4,
                  'facilities': ['Wi-Fi'],
                  'contact_phone': '081234567890',
                },
                {
                  'id': 'kos-2',
                  'owner_id': 'owner-2',
                  'name': 'Kos Sultan',
                  'location': 'Jimbaran',
                  'price': 2500000,
                  'total_rooms': 5,
                  'available_rooms': 2,
                  'facilities': ['Wi-Fi', 'AC'],
                  'contact_phone': '081299998888',
                },
              ],
            ),
          );

          await tester.pumpWidget(
            MaterialApp(home: KosListScreen(provider: provider)),
          );
          await tester.pumpAndSettle();

          expect(find.text('Kos Anggrek'), findsOneWidget);
          expect(find.text('Kos Sultan'), findsOneWidget);

          await tester.tap(find.byIcon(Icons.tune));
          await tester.pumpAndSettle();

          expect(find.text('Filter Pencarian Kos'), findsOneWidget);

          await tester.enterText(find.byType(TextField).last, '1000000');
          await tester.tap(find.text('Terapkan'));
          await tester.pumpAndSettle();

          expect(find.text('Kos Anggrek'), findsOneWidget);
          expect(find.text('Kos Sultan'), findsNothing);
        });
  });
}