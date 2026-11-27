import 'package:flutter/material.dart';

/// Halaman About yang menampilkan identitas pengembang aplikasi KosFinder.
///
/// Memenuhi persyaratan AGENTS.md Bagian 7:
/// NIM: 2415051010, Nama: I Gusti Ayu Agung Gita Udiani.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String _nim = '2415051010';
  static const String _nama = 'I Gusti Ayu Agung Gita Udiani';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
        backgroundColor: theme.colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),

            // Ikon aplikasi
            CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.home_work_rounded,
                size: 52,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),

            // Nama aplikasi
            Text(
              'KosFinder',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Versi 0.1.0 (MVP)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aplikasi pencarian dan pengelolaan kamar kos\nyang efisien, ringan, dan transparan.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            const Divider(),
            const SizedBox(height: 24),

            // Kartu identitas pengembang
            Text(
              'Pengembang',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),

            Card(
              elevation: 0,
              color: theme.colorScheme.primaryContainer.withAlpha(80),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    // NIM
                    _buildInfoRow(
                      theme,
                      icon: Icons.badge_outlined,
                      label: 'NIM',
                      value: _nim,
                    ),
                    const SizedBox(height: 14),

                    // Nama
                    _buildInfoRow(
                      theme,
                      icon: Icons.person_outline,
                      label: 'Nama',
                      value: _nama,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            const Divider(),
            const SizedBox(height: 20),

            // Tech stack info
            Text(
              'Teknologi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                _TechChip(label: 'Flutter'),
                _TechChip(label: 'Provider'),
                _TechChip(label: 'Supabase'),
                _TechChip(label: 'Dart'),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Chip kecil untuk menampilkan nama teknologi yang digunakan.
class _TechChip extends StatelessWidget {
  final String label;

  const _TechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
