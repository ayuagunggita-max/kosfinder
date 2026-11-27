import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

final _searchMockData = [
  {
    'id': 'kos-1',
    'owner_id': 'owner-1',
    'name': 'Kos Anggrek',
    'location': 'Banyuning',
    'price': 500000,
    'total_rooms': 10,
    'available_rooms': 4,
    'facilities': ['Wi-Fi'],
    'contact_phone': '081234567890',
  },
  {
    'id': 'kos-2',
    'owner_id': 'owner-2',
    'name': 'Kos Melati',
    'location': 'Singaraja Barat',
    'price': 700000,
    'total_rooms': 6,
    'available_rooms': 2,
    'facilities': ['Wi-Fi', 'AC'],
    'contact_phone': '089876543210',
  },
  {
    'id': 'kos-3',
    'owner_id': 'owner-3',
    'name': 'Kos Mawar',
    'location': 'Banyuning Utara',
    'price': 600000,
    'total_rooms': 8,
    'available_rooms': 0,
    'facilities': ['Kasur', 'Lemari'],
    'contact_phone': '085555555555',
  },
];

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

          await provider.fetchKosList();

          expect(provider.isLoading, isFalse);
          expect(provider.hasError, isTrue);
          expect(
            provider.errorMessage,
            'Gagal memuat data kos. Periksa koneksi internet Anda.',
          );
          expect(provider.kosList, isEmpty);

          shouldFail = false;
          await provider.retry();

          expect(provider.isLoading, isFalse);
          expect(provider.hasError, isFalse);
          expect(provider.errorMessage, isNull);
          expect(provider.kosList.length, 1);
        });
  });

  group('KosProvider Search Tests (Task T06)', () {
    KosProvider buildSearchProvider() {
      return KosProvider(
        repository: KosRepository(customFetcher: () async => _searchMockData),
      );
    }

    test('searchQuery default adalah string kosong', () {
      final provider = buildSearchProvider();
      expect(provider.searchQuery, '');
    });

    test(
        'searchKosByLokasi dengan huruf kecil menemukan kos di lokasi tersebut '
            '(US02-AC1)', () async {
      final provider = buildSearchProvider();

      await provider.searchKosByLokasi('banyuning');

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.searchQuery, 'banyuning');
      expect(provider.kosList.length, 2);
      expect(
        provider.kosList.every(
              (kos) => kos.lokasi.toLowerCase().contains('banyuning'),
        ),
        isTrue,
      );
    });

    test(
        'searchKosByLokasi dengan huruf besar menemukan kos yang sama '
            '(US02-AC1 case-insensitive)', () async {
      final provider = buildSearchProvider();

      await provider.searchKosByLokasi('BANYUNING');

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.kosList.length, 2);
    });

    test(
        'searchKosByLokasi dengan lokasi tidak cocok mengembalikan list kosong '
            '(US02-AC2)', () async {
      final provider = buildSearchProvider();

      await provider.searchKosByLokasi('Kuta');

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.isEmpty, isTrue);
      expect(provider.searchQuery, 'Kuta');
    });

    test(
        'searchKosByLokasi dengan query kosong mengembalikan seluruh daftar kos',
            () async {
          final provider = buildSearchProvider();

          await provider.searchKosByLokasi('');

          expect(provider.kosList.length, _searchMockData.length);
          expect(provider.searchQuery, '');
        });

    test(
        'searchKosByLokasi dengan query spasi saja dianggap kosong dan '
            'mengembalikan seluruh daftar kos', () async {
      final provider = buildSearchProvider();

      await provider.searchKosByLokasi('   ');

      expect(provider.kosList.length, _searchMockData.length);
      expect(provider.searchQuery, '');
    });

    test(
        'searchKosByLokasi menangani kegagalan jaringan dengan pesan error '
            'yang ramah pengguna', () async {
      final provider = KosProvider(
        repository: KosRepository(
          customFetcher: () async => throw Exception('Network error'),
        ),
      );

      await provider.searchKosByLokasi('banyuning');

      expect(provider.hasError, isTrue);
      expect(
        provider.errorMessage,
        'Gagal memuat data kos. Periksa koneksi internet Anda.',
      );
    });

    test(
        'searchKosByLokasi dengan huruf campuran (mixed case) menemukan kos '
            'yang tepat (US02-AC1)', () async {
      final provider = buildSearchProvider();

      await provider.searchKosByLokasi('SiNgArAjA');

      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Melati');
    });
  });

  group('KosProvider Filter Tests (Task T08)', () {
    KosProvider buildFilterProvider() {
      return KosProvider(
        repository: KosRepository(customFetcher: () async => _searchMockData),
      );
    }

    test(
        'applyFilters dengan maxPrice memfilter kos sesuai batas harga (US03-AC1)',
            () async {
          final provider = buildFilterProvider();

          await provider.applyFilters(maxPrice: 600000);

          expect(provider.hasActiveFilters, isTrue);
          expect(provider.maxPrice, 600000);
          expect(provider.kosList.length, 2);
          expect(provider.kosList.every((k) => k.harga <= 600000), isTrue);
        });

    test(
        'applyFilters dengan fasilitas memfilter kos yang memiliki semua fasilitas terpilih (US03-AC1)',
            () async {
          final provider = buildFilterProvider();

          await provider.applyFilters(facilities: ['Wi-Fi', 'AC']);

          expect(provider.hasActiveFilters, isTrue);
          expect(provider.kosList.length, 1);
          expect(provider.kosList.first.name, 'Kos Melati');
        });

    test('applyFilters dengan kombinasi maxPrice, fasilitas, dan searchQuery',
            () async {
          final provider = buildFilterProvider();

          await provider.searchKosByLokasi('Banyuning');
          await provider.applyFilters(maxPrice: 550000, facilities: ['Wi-Fi']);

          expect(provider.kosList.length, 1);
          expect(provider.kosList.first.name, 'Kos Anggrek');
        });

    test(
        'resetFilters menghapus semua filter aktif dan mengembalikan daftar semula (US03-AC2)',
            () async {
          final provider = buildFilterProvider();

          await provider.applyFilters(maxPrice: 500000, facilities: ['Wi-Fi']);
          expect(provider.kosList.length, 1);

          await provider.resetFilters();

          expect(provider.hasActiveFilters, isFalse);
          expect(provider.maxPrice, isNull);
          expect(provider.selectedFacilities, isEmpty);
          expect(provider.kosList.length, _searchMockData.length);
        });
  });
}