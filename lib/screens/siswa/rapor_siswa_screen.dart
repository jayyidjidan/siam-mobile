import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/siswa_provider.dart';
import '../../providers/nilai_provider.dart';
import '../../models/nilai.dart';
import '../../models/siswa.dart';
import '../../services/pdf_service.dart';

class RaporSiswaScreen extends StatefulWidget {
  const RaporSiswaScreen({super.key});

  @override
  State<RaporSiswaScreen> createState() => _RaporSiswaScreenState();
}

class _RaporSiswaScreenState extends State<RaporSiswaScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final auth = context.read<AuthProvider>();
    final nilaiProv = context.read<NilaiProvider>();

    if (auth.user?.refId != null) {
      nilaiProv.loadNilaiBySiswa(auth.user!.refId!);
    }
  }

  Future<void> _exportToPDF() async {
    final auth = context.read<AuthProvider>();
    final siswaProv = context.read<SiswaProvider>();
    final nilaiProv = context.read<NilaiProvider>();

    if (auth.user?.refId == null) return;

    final siswa = siswaProv.list.firstWhere(
      (s) => s.id == auth.user!.refId,
      orElse: () => Siswa(id: '', nis: '', nama: '', kelas: '', jurusan: ''),
    );

    if (siswa.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data siswa tidak ditemukan')),
      );
      return;
    }

    if (nilaiProv.list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada nilai untuk diekspor')),
      );
      return;
    }

    try {
      await PdfService.generateRaporPDF(
        siswa: siswa,
        nilaiList: nilaiProv.list,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final siswaProv = context.watch<SiswaProvider>();
    final nilaiProv = context.watch<NilaiProvider>();

    // Cari data siswa berdasarkan refId dari user login
    Siswa? siswaSekarang;
    if (auth.user?.refId != null) {
      siswaSekarang = siswaProv.list.firstWhere(
        (siswa) => siswa.id == auth.user!.refId,
        orElse: () => Siswa(id: '', nis: '', nama: '', kelas: '', jurusan: ''),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapor Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exportToPDF,
            tooltip: 'Ekspor ke PDF',
          ),
        ],
      ),
      body: siswaProv.isLoading || nilaiProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : siswaSekarang == null || siswaSekarang.id.isEmpty
          ? const Center(child: Text('Data siswa tidak ditemukan'))
          : nilaiProv.list.isEmpty
          ? const Center(child: Text('Belum ada nilai'))
          : Column(
              children: [
                // Header Info Siswa
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RAPOR SISWA',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Nama: ${siswaSekarang.nama}'),
                                  Text('NIS: ${siswaSekarang.nis}'),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Kelas: ${siswaSekarang.kelas}'),
                                  Text('Jurusan: ${siswaSekarang.jurusan}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Tabel Nilai
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.resolveWith(
                          (states) =>
                              Theme.of(context).primaryColor.withOpacity(0.1),
                        ),
                        columns: const [
                          DataColumn(label: Text('Mata Pelajaran')),
                          DataColumn(label: Text('Tugas'), numeric: true),
                          DataColumn(label: Text('UTS'), numeric: true),
                          DataColumn(label: Text('UAS'), numeric: true),
                          DataColumn(label: Text('Nilai Akhir'), numeric: true),
                          DataColumn(label: Text('Predikat')),
                        ],
                        rows: nilaiProv.list.map((nilai) {
                          return DataRow(
                            cells: [
                              DataCell(Text(nilai.mapel)),
                              DataCell(Text(nilai.tugas.toStringAsFixed(1))),
                              DataCell(Text(nilai.uts.toStringAsFixed(1))),
                              DataCell(Text(nilai.uas.toStringAsFixed(1))),
                              DataCell(
                                Text(
                                  nilai.nilaiAkhir.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(
                                Chip(
                                  label: Text(
                                    nilai.predikat,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: _getPredikatColor(
                                    nilai.predikat,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                // Rata-rata
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          'Rata-rata',
                          _calculateAverage(nilaiProv.list).toStringAsFixed(1),
                          Colors.blue,
                        ),
                        _buildStatItem(
                          'Jumlah Mapel',
                          nilaiProv.list.length.toString(),
                          Colors.green,
                        ),
                        _buildStatItem(
                          'Predikat Terbaik',
                          _getBestPredikat(nilaiProv.list),
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  double _calculateAverage(List<Nilai> nilaiList) {
    if (nilaiList.isEmpty) return 0.0;
    final total = nilaiList.map((n) => n.nilaiAkhir).reduce((a, b) => a + b);
    return total / nilaiList.length;
  }

  String _getBestPredikat(List<Nilai> nilaiList) {
    if (nilaiList.isEmpty) return '-';

    final predikatOrder = {'A': 4, 'B': 3, 'C': 2, 'D': 1};
    final bestNilai = nilaiList.reduce(
      (a, b) => predikatOrder[a.predikat]! > predikatOrder[b.predikat]! ? a : b,
    );

    return bestNilai.predikat;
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
