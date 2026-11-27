import 'package:flutter/material.dart';
import '../../providers/kos_provider.dart';
import '../about/about_screen.dart';
import '../detail/kos_detail_screen.dart';
import '../widgets/kos_card.dart';

/// Halaman utama katalog kos publik.
///
/// Memenuhi kriteria US01-AC1 (daftar normal), US01-AC2 (data kosong),
/// dan US01-AC3 (koneksi gagal dengan tombol coba lagi).
class KosListScreen extends StatefulWidget {
  final KosProvider? provider;

  const KosListScreen({
    super.key,
    this.provider,
  });

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  late final KosProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? KosProvider();
    // Muat data kos pertama kali saat layar dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchKosList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        centerTitle: false,
        backgroundColor: theme.colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _provider,
        builder: (context, _) {
          // 1. Kondisi Loading Awal
          if (_provider.isLoading && _provider.kosList.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // 2. Kondisi Koneksi Gagal / Server Error (US01-AC3)
          if (_provider.hasError && _provider.kosList.isEmpty) {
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
                      _provider.errorMessage ??
                          'Gagal memuat data kos. Periksa koneksi internet Anda.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _provider.retry(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Kondisi Data Kosong (US01-AC2)
          if (_provider.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => _provider.fetchKosList(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.home_work_outlined,
                              size: 72,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada data kos yang tersedia',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // 4. Kondisi Normal Menampilkan Daftar Kartu Kos (US01-AC1)
          return RefreshIndicator(
            onRefresh: () => _provider.fetchKosList(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _provider.kosList.length,
              itemBuilder: (context, index) {
                final kos = _provider.kosList[index];
                return KosCard(
                  kos: kos,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KosDetailScreen(kos: kos),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
