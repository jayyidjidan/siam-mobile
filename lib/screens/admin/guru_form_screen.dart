import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/guru.dart';
import '../../providers/guru_provider.dart';

class GuruFormScreen extends StatefulWidget {
  final Guru? guru;
  const GuruFormScreen({super.key, this.guru});

  @override
  State<GuruFormScreen> createState() => _GuruFormScreenState();
}

class _GuruFormScreenState extends State<GuruFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nipC = TextEditingController();
  final _namaC = TextEditingController();
  final _mapelC = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.guru != null) {
      _nipC.text = widget.guru!.nip;
      _namaC.text = widget.guru!.nama;
      _mapelC.text = widget.guru!.mataPelajaran;
    }
  }

  @override
  void dispose() {
    _nipC.dispose();
    _namaC.dispose();
    _mapelC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<GuruProvider>();
    final guru = Guru(
      id: widget.guru?.id ?? '',
      nip: _nipC.text.trim(),
      nama: _namaC.text.trim(),
      mataPelajaran: _mapelC.text.trim(),
    );

    if (widget.guru == null) {
      await prov.addGuru(guru);
    } else {
      await prov.updateGuru(guru);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.guru == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus data guru ini?'),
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
      final prov = context.read<GuruProvider>();
      await prov.deleteGuru(widget.guru!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.guru != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Guru' : 'Tambah Guru'),
        actions: [
          if (isEdit)
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nipC,
                decoration: const InputDecoration(
                  labelText: 'NIP',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama Guru',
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
