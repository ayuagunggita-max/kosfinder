import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos_model.dart';

void main() {
  group('Kos Model Tests (Task T01)', () {
    // Schema sesuai dengan supabase/migrations/001_init.sql
    final officialSchemaJson = {
      'id': 'kos-123',
      'owner_id': 'user-456',
      'name': 'Kos Melati Indah',
      'location': 'Singaraja, Buleleng',
      'price': 750000,
      'total_rooms': 10,
      'available_rooms': 3,
      'facilities': ['Wi-Fi', 'Kamar Mandi Dalam', 'AC'],
      'contact_phone': '081234567890',
      'description': 'Kos nyaman dan tenang dekat kampus.',
      'created_at': '2026-11-28T00:00:00.000Z',
    };

    test(
        'fromJson parses 001_init.sql schema JSON correctly (US01-AC1, US04-AC1)',
        () {
      final kos = Kos.fromJson(officialSchemaJson);

      expect(kos.id, 'kos-123');
      expect(kos.ownerId, 'user-456');
      expect(kos.nama, 'Kos Melati Indah');
      expect(kos.name, 'Kos Melati Indah');
      expect(kos.lokasi, 'Singaraja, Buleleng');
      expect(kos.location, 'Singaraja, Buleleng');
      expect(kos.harga, 750000);
      expect(kos.price, 750000);
      expect(kos.totalKamar, 10);
      expect(kos.totalRooms, 10);
      expect(kos.kamarTersedia, 3);
      expect(kos.availableRooms, 3);
      expect(kos.fasilitas, ['Wi-Fi', 'Kamar Mandi Dalam', 'AC']);
      expect(kos.facilities, ['Wi-Fi', 'Kamar Mandi Dalam', 'AC']);
      expect(kos.noHp, '081234567890');
      expect(kos.contactPhone, '081234567890');
      expect(kos.deskripsi, 'Kos nyaman dan tenang dekat kampus.');
      expect(kos.description, 'Kos nyaman dan tenang dekat kampus.');
      expect(kos.createdAt, DateTime.parse('2026-11-28T00:00:00.000Z'));
      expect(kos.isPenuh, isFalse);
      expect(kos.badgeText, '3 Kamar Tersedia');
    });

    test('isPenuh returns true and badgeText is "Penuh" when available_rooms == 0',
        () {
      final jsonPenuh = Map<String, dynamic>.from(officialSchemaJson)
        ..['available_rooms'] = 0;

      final kos = Kos.fromJson(jsonPenuh);

      expect(kos.kamarTersedia, 0);
      expect(kos.availableRooms, 0);
      expect(kos.isPenuh, isTrue);
      expect(kos.badgeText, 'Penuh');
    });

    test('isPenuh returns true if available_rooms is negative', () {
      final jsonNegatif = Map<String, dynamic>.from(officialSchemaJson)
        ..['available_rooms'] = -1;

      final kos = Kos.fromJson(jsonNegatif);

      expect(kos.isPenuh, isTrue);
      expect(kos.badgeText, 'Penuh');
    });

    test('fromJson supports Indonesian localized fallback keys', () {
      final localJson = {
        'id': 'kos-999',
        'owner_id': 'user-111',
        'nama': 'Kos Aster',
        'lokasi': 'Kampus Tengah',
        'harga': 500000,
        'total_kamar': 5,
        'kamar_tersedia': 2,
        'fasilitas': ['Wi-Fi'],
        'no_hp': '089876543210',
        'deskripsi': 'Dekat warung.',
      };

      final kos = Kos.fromJson(localJson);
      expect(kos.nama, 'Kos Aster');
      expect(kos.name, 'Kos Aster');
      expect(kos.lokasi, 'Kampus Tengah');
      expect(kos.harga, 500000);
      expect(kos.kamarTersedia, 2);
      expect(kos.noHp, '089876543210');
      expect(kos.deskripsi, 'Dekat warung.');
    });

    test('fromJson handles null, missing, and numeric types safely', () {
      final minimalJson = <String, dynamic>{
        'name': 'Kos Minimal',
        'price': 600000.0,
        'total_rooms': '4',
        'available_rooms': null,
      };

      final kos = Kos.fromJson(minimalJson);

      expect(kos.id, '');
      expect(kos.ownerId, '');
      expect(kos.name, 'Kos Minimal');
      expect(kos.location, '');
      expect(kos.price, 600000);
      expect(kos.availableRooms, 0);
      expect(kos.facilities, isEmpty);
      expect(kos.contactPhone, '');
      expect(kos.description, '');
      expect(kos.createdAt, isNull);
      expect(kos.isPenuh, isTrue);
    });

    test('toJson serializes Kos model using official database schema keys', () {
      final kos = Kos.fromJson(officialSchemaJson);
      final jsonOutput = kos.toJson();

      expect(jsonOutput['id'], 'kos-123');
      expect(jsonOutput['owner_id'], 'user-456');
      expect(jsonOutput['name'], 'Kos Melati Indah');
      expect(jsonOutput['location'], 'Singaraja, Buleleng');
      expect(jsonOutput['price'], 750000);
      expect(jsonOutput['total_rooms'], 10);
      expect(jsonOutput['available_rooms'], 3);
      expect(jsonOutput['facilities'], ['Wi-Fi', 'Kamar Mandi Dalam', 'AC']);
      expect(jsonOutput['contact_phone'], '081234567890');
      expect(jsonOutput['description'], 'Kos nyaman dan tenang dekat kampus.');
      expect(jsonOutput['created_at'], '2026-11-28T00:00:00.000Z');
    });

    test('hasFacility checks presence of amenities correctly', () {
      final kos = Kos.fromJson(officialSchemaJson);

      expect(kos.hasFacility('Wi-Fi'), isTrue);
      expect(kos.hasFacility('AC'), isTrue);
      expect(kos.hasFacility('Lemari'), isFalse);
    });

    test('copyWith updates specified fields only', () {
      final kos = Kos.fromJson(officialSchemaJson);
      final updated = kos.copyWith(
        kamarTersedia: 0,
        harga: 800000,
      );

      expect(updated.id, kos.id);
      expect(updated.name, kos.name);
      expect(updated.availableRooms, 0);
      expect(updated.price, 800000);
      expect(updated.isPenuh, isTrue);
    });

    test('standardFacilities contains 5 PRD facilities', () {
      expect(Kos.standardFacilities, [
        'Wi-Fi',
        'Kamar Mandi Dalam',
        'AC',
        'Kasur',
        'Lemari',
      ]);
    });
  });
}
