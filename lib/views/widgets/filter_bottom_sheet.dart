import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Daftar fasilitas standar sesuai PRD.
const List<String> kDefaultFacilities = [
  'Wi-Fi',
  'AC',
  'Kamar Mandi Dalam',
  'Parkir Motor',
  'Kasur',
];

/// Modal bottom sheet untuk filter harga maksimal & fasilitas (US03-AC1, US03-AC2).
class FilterBottomSheet extends StatefulWidget {
  final int? initialMaxPrice;
  final List<String> initialFacilities;
  final void Function(int? maxPrice, List<String> facilities) onApply;
  final VoidCallback onReset;

  const FilterBottomSheet({
    super.key,
    this.initialMaxPrice,
    this.initialFacilities = const [],
    required this.onApply,
    required this.onReset,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late final TextEditingController _maxPriceController;
  late final Set<String> _selectedFacilities;

  @override
  void initState() {
    super.initState();
    _maxPriceController = TextEditingController(
      text: widget.initialMaxPrice?.toString() ?? '',
    );
    _selectedFacilities = Set<String>.from(widget.initialFacilities);
  }

  @override
  void dispose() {
    _maxPriceController.dispose();
    super.dispose();
  }

  void _handleApply() {
    final rawPrice = _maxPriceController.text.trim();
    final parsedPrice = rawPrice.isEmpty ? null : int.tryParse(rawPrice);
    widget.onApply(parsedPrice, _selectedFacilities.toList());
    Navigator.pop(context);
  }

  void _handleReset() {
    _maxPriceController.clear();
    _selectedFacilities.clear();
    widget.onReset();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Pencarian Kos',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Harga Sewa Maksimal (per bulan)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _maxPriceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: 'Contoh: 1000000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Fasilitas',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kDefaultFacilities.map((facility) {
                final isSelected = _selectedFacilities.contains(facility);
                return FilterChip(
                  label: Text(facility),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedFacilities.add(facility);
                      } else {
                        _selectedFacilities.remove(facility);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _handleReset,
                    child: const Text('Reset Filter'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _handleApply,
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}