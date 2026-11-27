import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/views/owner/kos_form_screen.dart';

void main() {
  group('KosFormScreen Tests (Task T12)', () {
    testWidgets('menambahkan kos baru dengan input valid', (tester) async {
      tester.view.physicalSize = const Size(412, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      Kos? createdKos;
      final provider = OwnerKosProvider(
        repository: KosRepository(
          customCreator: (kos) async {
            createdKos = kos.copyWith(id: 'kos-new-1');
            return createdKos!;
          },
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: KosFormScreen(
            ownerId: 'owner-1',
            ownerKosProvider: provider,
          ),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Kos'),
        'Kos Mawar Biru',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi / Area'),
        'Jimbaran',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Harga Sewa per Bulan (Rp)'),
        '900000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Total Kamar'),
        '12',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kamar Tersedia'),
        '5',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nomor HP / WhatsApp'),
        '081234567890',
      );

      await tester.tap(find.widgetWithText(FilterChip, 'Wi-Fi'));
      await tester.pump();

      final submitBtn = find.text('Simpan Data Kos');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(createdKos, isNotNull);
      expect(createdKos!.nama, 'Kos Mawar Biru');
      expect(createdKos!.harga, 900000);
      expect(createdKos!.fasilitas, contains('Wi-Fi'));
      expect(provider.ownerKosList.length, 1);
    });

    testWidgets('memvalidasi kamar tersedia tidak boleh melebihi total kamar',
            (tester) async {
          tester.view.physicalSize = const Size(412, 1200);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          final provider = OwnerKosProvider(repository: KosRepository());

          await tester.pumpWidget(
            MaterialApp(
              home: KosFormScreen(
                ownerId: 'owner-1',
                ownerKosProvider: provider,
              ),
            ),
          );

          await tester.enterText(
            find.widgetWithText(TextFormField, 'Nama Kos'),
            'Kos Uji Validasi',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Lokasi / Area'),
            'Kuta',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Harga Sewa per Bulan (Rp)'),
            '700000',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Total Kamar'),
            '5',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Kamar Tersedia'),
            '8',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Nomor HP / WhatsApp'),
            '081234567890',
          );

          final submitBtn = find.text('Simpan Data Kos');
          await tester.ensureVisible(submitBtn);
          await tester.tap(submitBtn);
          await tester.pump();

          expect(find.text('Melebihi total kamar'), findsOneWidget);
        });

    testWidgets('mengedit data kos yang sudah ada (Mode Edit)', (tester) async {
      tester.view.physicalSize = const Size(412, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      Kos? updatedKos;
      const existing = Kos(
        id: 'kos-edit-1',
        ownerId: 'owner-1',
        nama: 'Kos Lama',
        lokasi: 'Jimbaran',
        harga: 600000,
        totalKamar: 10,
        kamarTersedia: 4,
        fasilitas: ['Wi-Fi'],
        noHp: '08123456789',
      );

      final provider = OwnerKosProvider(
        repository: KosRepository(
          customFetcher: () async => [existing.toJson()],
          customUpdater: (kos) async {
            updatedKos = kos;
            return kos;
          },
        ),
      );
      await provider.fetchOwnerKos('owner-1');

      await tester.pumpWidget(
        MaterialApp(
          home: KosFormScreen(
            ownerId: 'owner-1',
            ownerKosProvider: provider,
            existingKos: existing,
          ),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Kos'),
        'Kos Baru Renovasi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kamar Tersedia'),
        '0',
      );

      final saveBtn = find.text('Simpan Perubahan');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(updatedKos, isNotNull);
      expect(updatedKos!.nama, 'Kos Baru Renovasi');
      expect(updatedKos!.kamarTersedia, 0);
      expect(updatedKos!.isPenuh, isTrue);
      expect(provider.ownerKosList.first.nama, 'Kos Baru Renovasi');
    });
  });
}