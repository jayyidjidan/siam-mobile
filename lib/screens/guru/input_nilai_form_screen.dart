import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/siswa.dart';
import '../../models/nilai.dart';
import '../../providers/nilai_provider.dart';
import '../../utils/calculation_utils.dart';

class InputNilaiFormScreen extends StatefulWidget {
  final Siswa siswa;
  final String mapel;

  const InputNilaiFormScreen({
    super.key,
    required this.siswa,
    required this.mapel,
  });

  @override
  State<InputNilaiFormScreen> createState() => _InputNilaiFormScreenState();
}

class _InputNilaiFormScreenState extends State<InputNilaiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tugasC = TextEditingController();
  final _utsC = TextEditingController();
  final _uasC = TextEditingController();

  double _nilaiAkhir = 0.0;
  String _predikat = '';
  Nilai? _nilaiSebelumnya;

  @override
  void initState() {
    super.initState();
    _loadNilaiSebelumnya();
  }

  Future<void> _loadNilaiSebelumnya() async {
    final nilaiProv = context.read<NilaiProvider>();
    final nilai = await nilaiProv.getNilaiBySiswaAndMapel(
      widget.siswa.id,
      widget.mapel,
    );

    if (nilai != null) {
      setState(() {
        _nilaiSebelumnya = nilai;
        _tugasC.text = nilai.tugas.toString();
        _utsC.text = nilai.uts.toString();
        _uasC.text = nilai.uas.toString();
        _nilaiAkhir = nilai.nilaiAkhir;
        _predikat = nilai.predikat;
      });
    }
  }

  @override
  void dispose() {
    _tugasC.dispose();
    _utsC.dispose();
    _uasC.dispose();
    super.dispose();
  }

  void _hitungNilai() {
    final tugas = double.tryParse(_tugasC.text) ?? 0;
    final uts = double.tryParse(_utsC.text) ?? 0;
    final uas = double.tryParse(_uasC.text) ?? 0;

    setState(() {
      _nilaiAkhir = CalculationUtils.hitungNilaiAkhir(tugas, uts, uas);
      _predikat = CalculationUtils.konversiPredikat(_nilaiAkhir);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Hitung nilai jika belum dihitung
    if (_nilaiAkhir == 0.0) {
      _hitungNilai();
    }

    final nilaiProv = context.read<NilaiProvider>();
    final nilai = Nilai(
      id: _nilaiSebelumnya?.id ?? '',
      siswaId: widget.siswa.id,
      mapel: widget.mapel,
      tugas: double.tryParse(_tugasC.text) ?? 0,
      uts: double.tryParse(_utsC.text) ?? 0,
      uas: double.tryParse(_uasC.text) ?? 0,
      nilaiAkhir: _nilaiAkhir,
      predikat: _predikat,
    );

    await nilaiProv.saveNilai(nilai);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nilai berhasil disimpan')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Nilai')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Input Nilai untuk:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('Nama: ${widget.siswa.nama}'),
                      Text('NIS: ${widget.siswa.nis}'),
                      Text('Kelas: ${widget.siswa.kelas}'),
                      Text('Mapel: ${widget.mapel}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tugasC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nilai Tugas',
                  border: OutlineInputBorder(),
                  suffixText: '(30%)',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final value = double.tryParse(v);
                  if (value == null || value < 0 || value > 100) {
                    return 'Nilai harus 0-100';
                  }
                  return null;
                },
                onChanged: (value) => _hitungNilai(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _utsC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nilai UTS',
                  border: OutlineInputBorder(),
                  suffixText: '(30%)',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final value = double.tryParse(v);
                  if (value == null || value < 0 || value > 100) {
                    return 'Nilai harus 0-100';
                  }
                  return null;
                },
                onChanged: (value) => _hitungNilai(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _uasC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nilai UAS',
                  border: OutlineInputBorder(),
                  suffixText: '(40%)',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final value = double.tryParse(v);
                  if (value == null || value < 0 || value > 100) {
                    return 'Nilai harus 0-100';
                  }
                  return null;
                },
                onChanged: (value) => _hitungNilai(),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Hasil Perhitungan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('Nilai Akhir'),
                              Text(
                                _nilaiAkhir.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Predikat'),
                              Text(
                                _predikat,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _getPredikatColor(_predikat),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan Nilai'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPredikatColor(String predikat) {
    switch (predikat) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.blue;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
