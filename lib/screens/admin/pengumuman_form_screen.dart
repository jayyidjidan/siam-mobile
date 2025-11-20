import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/pengumuman.dart';
import '../../providers/pengumuman_provider.dart';

class PengumumanFormScreen extends StatefulWidget {
  final Pengumuman? pengumuman;
  const PengumumanFormScreen({super.key, this.pengumuman});

  @override
  State<PengumumanFormScreen> createState() => _PengumumanFormScreenState();
}

class _PengumumanFormScreenState extends State<PengumumanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.pengumuman != null) {
      _judulC.text = widget.pengumuman!.judul;
      _isiC.text = widget.pengumuman!.isi;
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _isiC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<PengumumanProvider>();
    final pengumuman = Pengumuman(
      id: widget.pengumuman?.id ?? '',
      judul: _judulC.text.trim(),
      isi: _isiC.text.trim(),
      tanggal: widget.pengumuman?.tanggal ?? DateTime.now(),
      dibuatOleh: 'admin', // Dalam implementasi real, ambil dari user login
    );

    if (widget.pengumuman == null) {
      await prov.addPengumuman(pengumuman);
    } else {
      await prov.updatePengumuman(pengumuman);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.pengumuman == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus pengumuman ini?'),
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
      final prov = context.read<PengumumanProvider>();
      await prov.deletePengumuman(widget.pengumuman!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pengumuman != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Pengumuman' : 'Tambah Pengumuman'),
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
              TextFormField(
                controller: _judulC,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengumuman',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _isiC,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Isi Pengumuman',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              if (isEdit)
                Text(
                  'Dibuat: ${widget.pengumuman!.tanggal.day}/${widget.pengumuman!.tanggal.month}/${widget.pengumuman!.tanggal.year}',
                  style: const TextStyle(color: Colors.grey),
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