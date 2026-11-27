/// Model representasi data properti Kos pada KosFinder.
///
/// Merujuk pada spesifikasi US01-AC1 dan US04-AC1 pada docs/PRD.md
/// serta skema database Supabase (001_init.sql).
class Kos {
  final String id;
  final String ownerId;
  final String nama;
  final String lokasi;
  final int harga;
  final int totalKamar;
  final int kamarTersedia;
  final List<String> fasilitas;
  final String noHp;
  final String deskripsi;
  final DateTime? createdAt;

  /// Daftar 5 fasilitas standar sesuai spesifikasi PRD.
  static const List<String> standardFacilities = [
    'Wi-Fi',
    'Kamar Mandi Dalam',
    'AC',
    'Kasur',
    'Lemari',
  ];

  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.lokasi,
    required this.harga,
    required this.totalKamar,
    required this.kamarTersedia,
    this.fasilitas = const [],
    required this.noHp,
    this.deskripsi = '',
    this.createdAt,
  });

  // Getter alias sesuai penamaan kolom skema database (001_init.sql)
  String get name => nama;
  String get location => lokasi;
  int get price => harga;
  int get totalRooms => totalKamar;
  int get availableRooms => kamarTersedia;
  List<String> get facilities => fasilitas;
  String get contactPhone => noHp;
  String get description => deskripsi;

  /// Status kamar kos penuh jika kamar_tersedia <= 0 (US01-AC1).
  bool get isPenuh => kamarTersedia <= 0;

  /// Teks badge ketersediaan kamar untuk tampilan kartu kos.
  String get badgeText => isPenuh ? 'Penuh' : '$kamarTersedia Kamar Tersedia';

  /// Alias getter untuk nomor telepon/HP pemilik kos (US04-AC1).
  String get nomorHp => noHp;

  /// Mengecek apakah kos memiliki fasilitas tertentu.
  bool hasFacility(String facility) => fasilitas.contains(facility);

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
    }
    return 0;
  }

  /// Parser objek [Kos] dari data Map/JSON hasil query Supabase.
  ///
  /// Mendukung 100% nama kolom dari `001_init.sql`:
  /// `name`, `location`, `price`, `total_rooms`, `available_rooms`,
  /// `facilities`, `contact_phone`, `description` beserta fallback penamaan lokal.
  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawFacilities = json['facilities'] ?? json['fasilitas'];
    List<String> parsedFacilities = [];
    if (rawFacilities is List) {
      parsedFacilities = rawFacilities.map((e) => e.toString()).toList();
    }

    final rawCreatedAt = json['created_at'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt != null) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt.toString());
    }

    return Kos(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      nama: json['name']?.toString() ?? json['nama']?.toString() ?? '',
      lokasi: json['location']?.toString() ?? json['lokasi']?.toString() ?? '',
      harga: _parseInt(json['price'] ?? json['harga']),
      totalKamar: _parseInt(json['total_rooms'] ?? json['total_kamar']),
      kamarTersedia:
          _parseInt(json['available_rooms'] ?? json['kamar_tersedia']),
      fasilitas: parsedFacilities,
      noHp: json['contact_phone']?.toString() ??
          json['no_hp']?.toString() ??
          json['nomor_hp']?.toString() ??
          '',
      deskripsi: json['description']?.toString() ??
          json['deskripsi']?.toString() ??
          '',
      createdAt: parsedCreatedAt,
    );
  }

  /// Serializer objek [Kos] ke format Map/JSON untuk dikirim ke Supabase.
  /// Menggunakan nama kolom resmi sesuai tabel database Supabase.
  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'owner_id': ownerId,
      'name': nama,
      'location': lokasi,
      'price': harga,
      'total_rooms': totalKamar,
      'available_rooms': kamarTersedia,
      'facilities': fasilitas,
      'contact_phone': noHp,
      'description': deskripsi,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  /// Membuat salinan objek [Kos] dengan pembaruan pada beberapa field.
  Kos copyWith({
    String? id,
    String? ownerId,
    String? nama,
    String? lokasi,
    int? harga,
    int? totalKamar,
    int? kamarTersedia,
    List<String>? fasilitas,
    String? noHp,
    String? deskripsi,
    DateTime? createdAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      nama: nama ?? this.nama,
      lokasi: lokasi ?? this.lokasi,
      harga: harga ?? this.harga,
      totalKamar: totalKamar ?? this.totalKamar,
      kamarTersedia: kamarTersedia ?? this.kamarTersedia,
      fasilitas: fasilitas ?? this.fasilitas,
      noHp: noHp ?? this.noHp,
      deskripsi: deskripsi ?? this.deskripsi,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Kos) return false;
    if (id.isNotEmpty && other.id.isNotEmpty) {
      return id == other.id;
    }
    return ownerId == other.ownerId &&
        nama == other.nama &&
        lokasi == other.lokasi &&
        harga == other.harga &&
        totalKamar == other.totalKamar &&
        kamarTersedia == other.kamarTersedia &&
        noHp == other.noHp &&
        deskripsi == other.deskripsi;
  }

  @override
  int get hashCode {
    if (id.isNotEmpty) return id.hashCode;
    return Object.hash(
      ownerId,
      nama,
      lokasi,
      harga,
      totalKamar,
      kamarTersedia,
      noHp,
      deskripsi,
    );
  }

  @override
  String toString() {
    return 'Kos(id: $id, nama: $nama, lokasi: $lokasi, harga: $harga, '
        'kamarTersedia: $kamarTersedia/$totalKamar, isPenuh: $isPenuh)';
  }
}
