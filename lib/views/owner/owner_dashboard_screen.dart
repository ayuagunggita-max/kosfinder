import 'package:flutter/material.dart';
import '../../models/kos_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_kos_provider.dart';
import 'kos_form_screen.dart';

/// Halaman Dashboard Pemilik Kos untuk mengelola daftar kos milik sendiri (Task T11 & T12).
class OwnerDashboardScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final OwnerKosProvider? ownerKosProvider;
  final VoidCallback? onDataChanged;
  final Future<void> Function(Kos? existingKos)? onOpenKosForm;

  const OwnerDashboardScreen({
    super.key,
    required this.authProvider,
    this.ownerKosProvider,
    this.onDataChanged,
    this.onOpenKosForm,
  });

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  late final OwnerKosProvider _ownerKosProvider;

  @override
  void initState() {
    super.initState();
    _ownerKosProvider = widget.ownerKosProvider ?? OwnerKosProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOwnerKos();
    });
  }

  Future<void> _loadOwnerKos() async {
    final ownerId = widget.authProvider.currentUser?.id;
    if (ownerId != null && ownerId.isNotEmpty) {
      await _ownerKosProvider.fetchOwnerKos(ownerId);
    }
  }

  String _formatRupiah(int harga) {
    final str = harga.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp ${buffer.toString()} / bulan';
  }

  Future<void> _confirmDelete(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Kos'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${kos.nama}"? '
              'Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await _ownerKosProvider.deleteKos(kos.id);
    if (!mounted) return;

    if (success) {
      widget.onDataChanged?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${kos.nama} berhasil dihapus.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _ownerKosProvider.errorMessage ?? 'Gagal menghapus kos.',
          ),
        ),
      );
    }
  }

  Future<void> _handleOpenForm(Kos? kos) async {
    final handler = widget.onOpenKosForm;
    if (handler != null) {
      await handler(kos);
      await _loadOwnerKos();
      widget.onDataChanged?.call();
      return;
    }

    final ownerId = widget.authProvider.currentUser?.id;
    if (ownerId == null || ownerId.isEmpty) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => KosFormScreen(
          ownerId: ownerId,
          ownerKosProvider: _ownerKosProvider,
          existingKos: kos,
        ),
      ),
    );

    if (saved == true && mounted) {
      widget.onDataChanged?.call();
    }
  }

  Future<void> _handleLogout() async {
    await widget.authProvider.logout();
    if (!mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userEmail = widget.authProvider.currentUser?.email ?? 'Pemilik Kos';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pemilik Kos'),
        backgroundColor: theme.colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar Akun',
            onPressed: _handleLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _handleOpenForm(null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(110),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: const Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Properti Kos Anda',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        userEmail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _ownerKosProvider,
              builder: (context, _) {
                if (_ownerKosProvider.isLoading &&
                    _ownerKosProvider.ownerKosList.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_ownerKosProvider.hasError &&
                    _ownerKosProvider.ownerKosList.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 56,
                            color: Colors.red.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _ownerKosProvider.errorMessage ??
                                'Gagal memuat daftar kos Anda.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadOwnerKos,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (_ownerKosProvider.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_home_work_outlined,
                            size: 72,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Anda belum memiliki daftar kos.\nTekan "+ Tambah Kos" untuk mulai mempublikasikan kos Anda.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadOwnerKos,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: _ownerKosProvider.ownerKosList.length,
                    itemBuilder: (context, index) {
                      final kos = _ownerKosProvider.ownerKosList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          kos.nama,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 16,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                kos.lokasi,
                                                style:
                                                theme.textTheme.bodySmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kos.isPenuh
                                          ? Colors.red.shade50
                                          : Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      kos.badgeText,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: kos.isPenuh
                                            ? Colors.red.shade700
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _formatRupiah(kos.harga),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _handleOpenForm(kos),
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 18),
                                    label: const Text('Edit'),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red.shade700,
                                    ),
                                    onPressed: () => _confirmDelete(kos),
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18),
                                    label: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}