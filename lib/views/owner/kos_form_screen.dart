import 'package:flutter/material.dart';
import '../../models/kos_model.dart';
import '../../providers/owner_kos_provider.dart';

/// Formulir Tambah & Edit Data Kos untuk Pemilik Kos (Task T12).
class KosFormScreen extends StatefulWidget {
  final String ownerId;
  final OwnerKosProvider ownerKosProvider;
  final Kos? existingKos;

  const KosFormScreen({
    super.key,
    required this.ownerId,
    required this.ownerKosProvider,
    this.existingKos,
  });

  bool get isEditMode => existingKos != null;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaCtrl;
  late final TextEditingController _lokasiCtrl;
  late final TextEditingController _hargaCtrl;
  late final TextEditingController _totalKamarCtrl;
  late final TextEditingController _kamarTersediaCtrl;
  late final TextEditingController _noHpCtrl;
  late final TextEditingController _deskripsiCtrl;
  late final Set<String> _selectedFacilities;

  @override
  void initState() {
    super.initState();
    final kos = widget.existingKos;
    _namaCtrl = TextEditingController(text: kos?.nama ?? '');
    _lokasiCtrl = TextEditingController(text: kos?.lokasi ?? '');
    _hargaCtrl = TextEditingController(
      text: kos != null ? kos.harga.toString() : '',
    );
    _totalKamarCtrl = TextEditingController(
      text: kos != null ? kos.totalKamar.toString() : '',
    );
    _kamarTersediaCtrl = TextEditingController(
      text: kos != null ? kos.kamarTersedia.toString() : '',
    );
    _noHpCtrl = TextEditingController(text: kos?.noHp ?? '');
    _deskripsiCtrl = TextEditingController(text: kos?.deskripsi ?? '');
    _selectedFacilities = Set<String>.from(kos?.fasilitas ?? []);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _lokasiCtrl.dispose();
    _hargaCtrl.dispose();
    _totalKamarCtrl.dispose();
    _kamarTersediaCtrl.dispose();
    _noHpCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final harga = int.parse(_hargaCtrl.text.trim());
    final totalKamar = int.parse(_totalKamarCtrl.text.trim());
    final kamarTersedia = int.parse(_kamarTersediaCtrl.text.trim());

    final payload = Kos(
      id: widget.existingKos?.id ?? '',
      ownerId: widget.ownerId,
      nama: _namaCtrl.text.trim(),
      lokasi: _lokasiCtrl.text.trim(),
      harga: harga,
      totalKamar: totalKamar,
      kamarTersedia: kamarTersedia,
      fasilitas: _selectedFacilities.toList(),
      noHp: _noHpCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
    );

    final success = widget.isEditMode
        ? await widget.ownerKosProvider.editKos(payload)
        : await widget.ownerKosProvider.addKos(payload);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditMode
                ? 'Data kos berhasil diperbarui!'
                : 'Kos baru berhasil ditambahkan!',
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.ownerKosProvider.errorMessage ?? 'Gagal menyimpan data kos.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Data Kos' : 'Tambah Kos Baru'),
        backgroundColor: theme.colorScheme.inversePrimary,
      ),
      body: ListenableBuilder(
        listenable: widget.ownerKosProvider,
        builder: (context, _) {
          final isSubmitting = widget.ownerKosProvider.isSubmitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kos',
                      hintText: 'Contoh: Kos Melati Indah',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Nama kos wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _lokasiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi / Area',
                      hintText: 'Contoh: Jimbaran, Kuta Selatan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Lokasi wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hargaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Sewa per Bulan (Rp)',
                      hintText: 'Contoh: 850000',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      final parsed = int.tryParse(val?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Masukkan harga sewa yang valid (> 0)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _totalKamarCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Total Kamar',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            final parsed = int.tryParse(val?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Minimal 1 kamar';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _kamarTersediaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Kamar Tersedia',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            final tersedia = int.tryParse(val?.trim() ?? '');
                            final total =
                            int.tryParse(_totalKamarCtrl.text.trim());
                            if (tersedia == null || tersedia < 0) {
                              return 'Tidak valid';
                            }
                            if (total != null && tersedia > total) {
                              return 'Melebihi total kamar';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _noHpCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP / WhatsApp',
                      hintText: 'Contoh: 081234567890',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Nomor kontak wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Fasilitas Kos',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Kos.standardFacilities.map((facility) {
                      final selected = _selectedFacilities.contains(facility);
                      return FilterChip(
                        label: Text(facility),
                        selected: selected,
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _selectedFacilities.add(facility);
                            } else {
                              _selectedFacilities.remove(facility);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deskripsiCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Tambahan (Opsional)',
                      hintText: 'Keterangan akses jalan, jam malam, parkir, dll.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submitForm,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Text(
                        widget.isEditMode
                            ? 'Simpan Perubahan'
                            : 'Simpan Data Kos',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}