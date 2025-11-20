import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/siswa.dart';
import '../../providers/siswa_provider.dart';

class SiswaFormScreen extends StatefulWidget {
  final Siswa? siswa;
  const SiswaFormScreen({super.key, this.siswa});

  @override
  State<SiswaFormScreen> createState() => _SiswaFormScreenState();
}

class _SiswaFormScreenState extends State<SiswaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nisC = TextEditingController();
  final _namaC = TextEditingController();
  final _kelasC = TextEditingController();
  final _jurusanC = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.siswa != null) {
      _nisC.text = widget.siswa!.nis;
      _namaC.text = widget.siswa!.nama;
      _kelasC.text = widget.siswa!.kelas;
      _jurusanC.text = widget.siswa!.jurusan;
    }
  }

  @override
  void dispose() {
    _nisC.dispose();
    _namaC.dispose();
    _kelasC.dispose();
    _jurusanC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<SiswaProvider>();
    final siswa = Siswa(
      id: widget.siswa?.id ?? '',
      nis: _nisC.text.trim(),
      nama: _namaC.text.trim(),
      kelas: _kelasC.text.trim(),
      jurusan: _jurusanC.text.trim(),
    );

    if (widget.siswa == null) {
      await prov.addSiswa(siswa);
    } else {
      await prov.updateSiswa(siswa);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.siswa == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus data siswa ini?'),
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
      final prov = context.read<SiswaProvider>();
      await prov.deleteSiswa(widget.siswa!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.siswa != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa'),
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
                controller: _nisC,
                decoration: const InputDecoration(
                  labelText: 'NIS',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama',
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
              TextFormField(
                controller: _jurusanC,
                decoration: const InputDecoration(
                  labelText: 'Jurusan',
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
