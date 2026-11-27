import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/views/owner/owner_dashboard_screen.dart';

void main() {
  group('OwnerDashboardScreen & OwnerKosProvider Tests (Task T11)', () {
    testWidgets('hanya menampilkan daftar kos milik pemilik yang login',
            (tester) async {
          final authProvider = AuthProvider(
            repository: AuthRepository(
              customCurrentUser: () =>
              const OwnerUser(id: 'owner-1', email: 'owner1@kosfinder.id'),
            ),
          );

          final ownerKosProvider = OwnerKosProvider(
            repository: KosRepository(
              customFetcher: () async => [
                {
                  'id': 'kos-1',
                  'owner_id': 'owner-1',
                  'name': 'Kos Milik Sendiri',
                  'location': 'Jimbaran',
                  'price': 800000,
                  'total_rooms': 10,
                  'available_rooms': 3,
                  'facilities': ['Wi-Fi', 'AC'],
                  'contact_phone': '08123456789',
                },
                {
                  'id': 'kos-2',
                  'owner_id': 'owner-lain',
                  'name': 'Kos Orang Lain',
                  'location': 'Kuta',
                  'price': 1200000,
                  'total_rooms': 5,
                  'available_rooms': 1,
                  'facilities': ['Wi-Fi'],
                  'contact_phone': '08987654321',
                },
              ],
            ),
          );

          await tester.pumpWidget(
            MaterialApp(
              home: OwnerDashboardScreen(
                authProvider: authProvider,
                ownerKosProvider: ownerKosProvider,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('owner1@kosfinder.id'), findsOneWidget);
          expect(find.text('Kos Milik Sendiri'), findsOneWidget);
          expect(find.text('Kos Orang Lain'), findsNothing);
        });

    testWidgets('menghapus kos setelah konfirmasi dialog', (tester) async {
      String? deletedId;
      final authProvider = AuthProvider(
        repository: AuthRepository(
          customCurrentUser: () =>
          const OwnerUser(id: 'owner-1', email: 'owner1@kosfinder.id'),
        ),
      );

      final ownerKosProvider = OwnerKosProvider(
        repository: KosRepository(
          customFetcher: () async => [
            {
              'id': 'kos-99',
              'owner_id': 'owner-1',
              'name': 'Kos Akan Dihapus',
              'location': 'Denpasar',
              'price': 750000,
              'total_rooms': 8,
              'available_rooms': 2,
              'facilities': ['Wi-Fi'],
              'contact_phone': '08111222333',
            },
          ],
          customDeleter: (id) async {
            deletedId = id;
          },
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: OwnerDashboardScreen(
            authProvider: authProvider,
            ownerKosProvider: ownerKosProvider,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kos Akan Dihapus'), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Data Kos'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(deletedId, 'kos-99');
      expect(find.text('Kos Akan Dihapus'), findsNothing);
    });
  });
}