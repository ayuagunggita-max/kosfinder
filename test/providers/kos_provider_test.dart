import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

void main() {
  group('KosProvider Unit Tests (Task T02)', () {
    test('Initial state of provider is correct', () {
      final provider = KosProvider(
        repository: KosRepository(customFetcher: () async => []),
      );

      expect(provider.kosList, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.hasError, isFalse);
      expect(provider.isEmpty, isTrue);
    });

    test('fetchKosList updates state correctly on success (US01-AC1)',
        () async {
      final repository = KosRepository(
        customFetcher: () async => [
          {
            'id': 'kos-1',
            'owner_id': 'owner-1',
            'name': 'Kos Anggrek',
            'location': 'Buleleng',
            'price': 500000,
            'total_rooms': 10,
            'available_rooms': 4,
            'facilities': ['Wi-Fi'],
            'contact_phone': '081234567890',
          }
        ],
      );
      final provider = KosProvider(repository: repository);

      final future = provider.fetchKosList();
      expect(provider.isLoading, isTrue);

      await future;

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Anggrek');
      expect(provider.isEmpty, isFalse);
    });

    test('fetchKosList handles empty data properly (US01-AC2)', () async {
      final repository = KosRepository(customFetcher: () async => []);
      final provider = KosProvider(repository: repository);

      await provider.fetchKosList();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.isEmpty, isTrue);
    });

    test('fetchKosList handles network error and enables retry (US01-AC3)',
        () async {
      bool shouldFail = true;
      final repository = KosRepository(
        customFetcher: () async {
          if (shouldFail) {
            throw Exception('Timeout');
          }
          return [
            {
              'id': 'kos-1',
              'owner_id': 'owner-1',
              'name': 'Kos Anggrek',
              'location': 'Buleleng',
              'price': 500000,
              'total_rooms': 10,
              'available_rooms': 4,
              'facilities': ['Wi-Fi'],
              'contact_phone': '081234567890',
            }
          ];
        },
      );
      final provider = KosProvider(repository: repository);

      // Simulasi kegagalan koneksi
      await provider.fetchKosList();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(
        provider.errorMessage,
        'Gagal memuat data kos. Periksa koneksi internet Anda.',
      );
      expect(provider.kosList, isEmpty);

      // Simulasi retry berhasil
      shouldFail = false;
      await provider.retry();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.kosList.length, 1);
    });
  });
}
