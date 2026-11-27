import 'package:flutter/material.dart';
import '../../core/supabase_client.dart';
import '../../models/kos_model.dart';
import '../widgets/kos_card.dart';

/// Halaman detail informasi lengkap properti kos.
///
/// Memenuhi kriteria US04-AC1 (tampilan detail lengkap) dan
/// US04-AC2 (penanganan kegagalan koneksi dengan opsi muat ulang).
class KosDetailScreen extends StatefulWidget {
  final Kos kos;
  final Future<Kos> Function(String id)? detailFetcher;

  const KosDetailScreen({
    super.key,
    required this.kos,
    this.detailFetcher,
  });

  @override
  State<KosDetailScreen> createState() => _KosDetailScreenState();
}

class _KosDetailScreenState extends State<KosDetailScreen> {
  late Kos _currentKos;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentKos = widget.kos;

    // Jika custom fetcher diberikan atau Supabase aktif, coba ambil data terbaru
    if (widget.detailFetcher != null || SupabaseConfig.isConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchLatestData();
      });
    }
  }

  /// Mengambil data kos terbaru dari Supabase atau custom fetcher (US04-AC2).
  Future<void> _fetchLatestData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.detailFetcher != null) {
        final updated = await widget.detailFetcher!(widget.kos.id);
        if (mounted) {
          setState(() {
            _currentKos = updated;
            _isLoading = false;
          });
        }
        return;
      }

      if (SupabaseConfig.isConfigured) {
        final response = await SupabaseConfig.client
            .from(SupabaseConfig.kosTable)
            .select()
            .eq('id', widget.kos.id)
            .single();

        if (mounted) {
          setState(() {
            _currentKos = Kos.fromJson(response);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Gagal memuat detail kos. Periksa koneksi internet Anda.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentKos.name),
        backgroundColor: theme.colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _fetchLatestData,
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    // 1. Kondisi Loading
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // 2. Kondisi Gagal Memuat Data Terbaru (US04-AC2)
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 64,
                color: Colors.red.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _fetchLatestData,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Tampilan Detail Kos Lengkap (US04-AC1)
    final isPenuh = _currentKos.isPenuh;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nama Kos dan Badge Ketersediaan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _currentKos.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isPenuh
                      ? Colors.red.shade100
                      : Colors.green.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isPenuh
                        ? Colors.red.shade400
                        : Colors.green.shade400,
                  ),
                ),
                child: Text(
                  isPenuh
                      ? 'Penuh'
                      : '${_currentKos.availableRooms} Kamar Tersedia',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isPenuh
                        ? Colors.red.shade900
                        : Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Harga Sewa Bulanan
          Card(
            color: theme.colorScheme.primaryContainer.withAlpha(80),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.payments_outlined,
                    size: 28,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Harga Sewa',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        '${KosCard.formatRupiah(_currentKos.price)} / bulan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Alamat dan Lokasi Lengkap
          _buildSectionHeader(theme, Icons.location_on_outlined, 'Alamat & Lokasi'),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _currentKos.location,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade800,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Informasi Kamar (Total dan Sisa)
          _buildSectionHeader(theme, Icons.meeting_room_outlined, 'Informasi Kamar'),
          const SizedBox(height: 6),
          Card(
            elevation: 0,
            color: Colors.grey.shade100,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildRoomInfo(
                    theme,
                    'Total Kamar',
                    '${_currentKos.totalRooms} kamar',
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: Colors.grey.shade300,
                  ),
                  _buildRoomInfo(
                    theme,
                    'Kamar Tersedia',
                    isPenuh
                        ? '0 (Penuh)'
                        : '${_currentKos.availableRooms} kamar',
                    color: isPenuh ? Colors.red.shade700 : Colors.green.shade700,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Daftar Fasilitas Tercentang
          _buildSectionHeader(theme, Icons.checklist_outlined, 'Fasilitas'),
          const SizedBox(height: 8),
          _buildFacilitiesList(theme),
          const SizedBox(height: 16),

          // Deskripsi Kos
          _buildSectionHeader(theme, Icons.description_outlined, 'Deskripsi'),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _currentKos.description.isNotEmpty
                  ? _currentKos.description
                  : 'Tidak ada deskripsi tambahan untuk kos ini.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade800,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Kontak Pemilik Kos (Teks Biasa)
          _buildSectionHeader(theme, Icons.contact_phone_outlined, 'Kontak Pemilik'),
          const SizedBox(height: 6),
          Card(
            elevation: 0,
            color: Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.phone_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nomor Telepon / WhatsApp',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          _currentKos.contactPhone.isNotEmpty
                              ? _currentKos.contactPhone
                              : '-',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, IconData icon, String title) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomInfo(
    ThemeData theme,
    String label,
    String value, {
    Color? color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFacilitiesList(ThemeData theme) {
    if (_currentKos.facilities.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          'Tidak ada informasi fasilitas khusus.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _currentKos.facilities.map((facility) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                size: 16,
                color: Colors.green.shade700,
              ),
              const SizedBox(width: 6),
              Text(
                facility,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade900,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
