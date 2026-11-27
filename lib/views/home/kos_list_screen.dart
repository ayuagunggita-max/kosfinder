import 'package:flutter/material.dart';
import '../../providers/kos_provider.dart';
import '../about/about_screen.dart';
import '../detail/kos_detail_screen.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/kos_card.dart';
import '../widgets/search_bar_widget.dart';

/// Halaman utama katalog kos publik.
///
/// Memenuhi kriteria US01-AC1, US01-AC2, US01-AC3, US02-AC1, US02-AC2,
/// US03-AC1, dan US03-AC2.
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchKosList();
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FilterBottomSheet(
        initialMaxPrice: _provider.maxPrice,
        initialFacilities: _provider.selectedFacilities,
        onApply: (maxPrice, facilities) {
          _provider.applyFilters(
            maxPrice: maxPrice,
            facilities: facilities,
          );
        },
        onReset: () {
          _provider.resetFilters();
        },
      ),
    );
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
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SearchBarWidget(
                      initialQuery: _provider.searchQuery,
                      onSearchChanged: (query) {
                        _provider.searchKosByLokasi(query);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 16, top: 4),
                    child: Badge(
                      isLabelVisible: _provider.hasActiveFilters,
                      child: IconButton.filledTonal(
                        icon: const Icon(Icons.tune),
                        tooltip: 'Filter Kos',
                        onPressed: _openFilterSheet,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: _buildBodyContent(context, theme),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, ThemeData theme) {
    // 1. Kondisi Loading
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

    // 3. Kondisi Data Kosong atau Pencarian/Filter Tidak Ditemukan
    if (_provider.isEmpty) {
      final isSearchingOrFiltering =
          _provider.searchQuery.isNotEmpty || _provider.hasActiveFilters;
      final emptyMessage = _provider.searchQuery.isNotEmpty &&
          !_provider.hasActiveFilters
          ? 'Tidak ditemukan kos di area tersebut'
          : isSearchingOrFiltering
          ? 'Tidak ada kos yang sesuai kriteria pencarian atau filter'
          : 'Belum ada data kos yang tersedia';

      return RefreshIndicator(
        onRefresh: () => _provider.fetchKosList(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSearchingOrFiltering
                            ? Icons.search_off_rounded
                            : Icons.home_work_outlined,
                        size: 72,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        emptyMessage,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (_provider.hasActiveFilters) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => _provider.resetFilters(),
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Reset Filter'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 4. Kondisi Normal Menampilkan Daftar Kartu Kos
    return RefreshIndicator(
      onRefresh: () => _provider.fetchKosList(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 4),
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
  }
}