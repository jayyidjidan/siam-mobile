import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/jadwal.dart';
import '../../models/guru.dart';
import '../../providers/jadwal_provider.dart';
import '../../providers/guru_provider.dart';

class JadwalFormScreen extends StatefulWidget {
  final Jadwal? jadwal;
  const JadwalFormScreen({super.key, this.jadwal});

  @override
  State<JadwalFormScreen> createState() => _JadwalFormScreenState();
}

class _JadwalFormScreenState extends State<JadwalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hariC = TextEditingController();
  final _jamC = TextEditingController();
  final _mapelC = TextEditingController();
  final _kelasC = TextEditingController();
  String? _selectedGuruId;

  final List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.jadwal != null) {
      _hariC.text = widget.jadwal!.hari;
      _jamC.text = widget.jadwal!.jam;
      _mapelC.text = widget.jadwal!.mataPelajaran;
      _kelasC.text = widget.jadwal!.kelas;
      _selectedGuruId = widget.jadwal!.guruId;
    }
  }

  @override
  void dispose() {
    _hariC.dispose();
    _jamC.dispose();
    _mapelC.dispose();
    _kelasC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGuruId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih guru pengampu')),
      );
      return;
    }

    final prov = context.read<JadwalProvider>();
    final jadwal = Jadwal(
      id: widget.jadwal?.id ?? '',
      hari: _hariC.text.trim(),
      jam: _jamC.text.trim(),
      mataPelajaran: _mapelC.text.trim(),
      guruId: _selectedGuruId!,
      kelas: _kelasC.text.trim(),
    );

    if (widget.jadwal == null) {
      await prov.addJadwal(jadwal);
    } else {
      await prov.updateJadwal(jadwal);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.jadwal == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prov = context.read<JadwalProvider>();
      await prov.deleteJadwal(widget.jadwal!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.jadwal != null;
    final guruProv = context.watch<GuruProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Jadwal' : 'Tambah Jadwal'),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _hariC.text.isEmpty ? null : _hariC.text,
                decoration: const InputDecoration(
                  labelText: 'Hari',
                  border: OutlineInputBorder(),
                ),
                items: _days.map((String day) {
                  return DropdownMenuItem<String>(
                    value: day,
                    child: Text(day),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _hariC.text = value ?? '';
                  });
                },
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _jamC,
                decoration: const InputDecoration(
                  labelText: 'Jam (contoh: 07.00 - 08.30)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mapelC,
                decoration: const InputDecoration(
                  labelText: 'Mata Pelajaran',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _kelasC,
                decoration: const InputDecoration(
                  labelText: 'Kelas',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGuruId,
                decoration: const InputDecoration(
                  labelText: 'Guru Pengampu',
                  border: OutlineInputBorder(),
                ),
                items: guruProv.list.map((Guru guru) {
                  return DropdownMenuItem<String>(
                    value: guru.id,
                    child: Text('${guru.nama} - ${guru.mataPelajaran}'),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _selectedGuruId = value;
                  });
                },
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}