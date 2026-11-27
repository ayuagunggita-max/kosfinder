import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

void main() {
  group('KosRepository Unit Tests (Task T02)', () {
    final sampleMockData = [
      {
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'name': 'Kos Sakura',
        'location': 'Singaraja Barat',
        'price': 600000,
        'total_rooms': 8,
        'available_rooms': 2,
        'facilities': ['Wi-Fi', 'AC'],
        'contact_phone': '081111111111',
        'description': 'Dekat minimarket.',
        'created_at': '2026-11-28T02:00:00.000Z',
      },
      {
        'id': 'kos-2',
        'owner_id': 'owner-2',
        'name': 'Kos Mawar',
        'location': 'Singaraja Timur',
        'price': 800000,
        'total_rooms': 5,
        'available_rooms': 0,
        'facilities': ['Wi-Fi', 'Kamar Mandi Dalam', 'AC', 'Kasur', 'Lemari'],
        'contact_phone': '082222222222',
        'description': 'Kamar mandi dalam luas.',
        'created_at': '2026-11-28T01:00:00.000Z',
      },
    ];

    test('getKosList returns list of Kos successfully from mock data (US01-AC1)',
        () async {
      final repository = KosRepository(
        customFetcher: () async => sampleMockData,
      );

      final result = await repository.getKosList();

      expect(result, isA<List<Kos>>());
      expect(result.length, 2);
      expect(result.first.name, 'Kos Sakura');
      expect(result.first.availableRooms, 2);
      expect(result.first.isPenuh, isFalse);

      expect(result[1].name, 'Kos Mawar');
      expect(result[1].availableRooms, 0);
      expect(result[1].isPenuh, isTrue);
      expect(result[1].badgeText, 'Penuh');
    });

    test('getKosList returns empty list when database has no records (US01-AC2)',
        () async {
      final repository = KosRepository(
        customFetcher: () async => [],
      );

      final result = await repository.getKosList();

      expect(result, isEmpty);
    });

    test(
        'getKosList throws exception with friendly message on connection error (US01-AC3)',
        () async {
      final repository = KosRepository(
        customFetcher: () async => throw Exception('Network timeout'),
      );

      expect(
        () async => await repository.getKosList(),
        throwsA(
          predicate(
            (e) =>
                e is Exception &&
                e
                    .toString()
                    .contains('Gagal memuat data kos. Periksa koneksi internet Anda.'),
          ),
        ),
      );
    });
  });
}
