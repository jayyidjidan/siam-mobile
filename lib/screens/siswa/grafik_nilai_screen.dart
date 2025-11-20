import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/siswa_provider.dart';
import '../../providers/nilai_provider.dart';
import '../../models/nilai.dart';
import '../../models/siswa.dart';

class GrafikNilaiScreen extends StatefulWidget {
  const GrafikNilaiScreen({super.key});

  @override
  State<GrafikNilaiScreen> createState() => _GrafikNilaiScreenState();
}

class _GrafikNilaiScreenState extends State<GrafikNilaiScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final auth = context.read<AuthProvider>();
    final nilaiProv = context.read<NilaiProvider>();
    
    if (auth.user?.refId != null) {
      nilaiProv.loadNilaiBySiswa(auth.user!.refId!);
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
        title: const Text('Grafik Nilai'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: siswaProv.isLoading || nilaiProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : siswaSekarang == null || siswaSekarang.id.isEmpty
              ? const Center(child: Text('Data siswa tidak ditemukan'))
              : nilaiProv.list.isEmpty
                  ? const Center(child: Text('Belum ada nilai'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Info Siswa
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Grafik Nilai Akademik',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColor,
                                    ),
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
                          const SizedBox(height: 24),
                          
                          // Grafik Bar Chart
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    'Nilai per Mata Pelajaran',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Total ${nilaiProv.list.length} mata pelajaran',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 300,
                                    child: BarChart(
                                      BarChartData(
                                        alignment: BarChartAlignment.spaceAround,
                                        maxY: 100,
                                        barTouchData: BarTouchData(
                                          enabled: true,
                                          touchTooltipData: BarTouchTooltipData(
                                            getTooltipColor: (_) => Colors.blueGrey,
                                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                              final mapel = nilaiProv.list[groupIndex].mapel;
                                              final nilai = rod.toY;
                                              final predikat = nilaiProv.list[groupIndex].predikat;
                                              return BarTooltipItem(
                                                '$mapel\nNilai: ${nilai.toStringAsFixed(1)}\nPredikat: $predikat',
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        titlesData: FlTitlesData(
                                          show: true,
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              getTitlesWidget: (value, meta) {
                                                final index = value.toInt();
                                                if (index >= 0 && index < nilaiProv.list.length) {
                                                  return Padding(
                                                    padding: const EdgeInsets.only(top: 8.0),
                                                    child: RotatedBox(
                                                      quarterTurns: 1,
                                                      child: Text(
                                                        _abbreviateMapel(nilaiProv.list[index].mapel),
                                                        textAlign: TextAlign.center,
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }
                                                return const Text('');
                                              },
                                              reservedSize: 40,
                                            ),
                                          ),
                                          leftTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 40,
                                              getTitlesWidget: (value, meta) {
                                                return Text(
                                                  value.toInt().toString(),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                );
                                              },
                                              interval: 20,
                                            ),
                                          ),
                                          topTitles: AxisTitles(
                                            sideTitles: SideTitles(showTitles: false),
                                          ),
                                          rightTitles: AxisTitles(
                                            sideTitles: SideTitles(showTitles: false),
                                          ),
                                        ),
                                        borderData: FlBorderData(
                                          show: true,
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        gridData: FlGridData(
                                          show: true,
                                          drawVerticalLine: false,
                                          horizontalInterval: 20,
                                          getDrawingHorizontalLine: (value) {
                                            return FlLine(
                                              color: Colors.grey[200]!,
                                              strokeWidth: 1,
                                            );
                                          },
                                        ),
                                        barGroups: nilaiProv.list.asMap().entries.map((entry) {
                                          final index = entry.key;
                                          final nilai = entry.value;
                                          return BarChartGroupData(
                                            x: index,
                                            barRods: [
                                              BarChartRodData(
                                                toY: nilai.nilaiAkhir,
                                                color: _getColorByPredikat(nilai.predikat),
                                                width: 20,
                                                borderRadius: const BorderRadius.all(Radius.circular(4)),
                                              ),
                                            ],
                                            showingTooltipIndicators: [0],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Pie Chart Predikat
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    'Distribusi Predikat',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Persentase berdasarkan jumlah mata pelajaran',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 300,
                                    child: PieChart(
                                      PieChartData(
                                        sections: _buildPieChartSections(nilaiProv.list),
                                        centerSpaceRadius: 50,
                                        sectionsSpace: 4,
                                        startDegreeOffset: -90,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Legenda
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Keterangan Predikat:',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildLegendItem('A (≥85)', Colors.green),
                                  _buildLegendItem('B (75-84)', Colors.blue),
                                  _buildLegendItem('C (65-74)', Colors.orange),
                                  _buildLegendItem('D (<65)', Colors.red),
                                  const SizedBox(height: 8),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Statistik:',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildStatItem('Rata-rata Nilai', _calculateAverage(nilaiProv.list).toStringAsFixed(1)),
                                  _buildStatItem('Jumlah Mapel', nilaiProv.list.length.toString()),
                                  _buildStatItem('Predikat Terbaik', _getBestPredikat(nilaiProv.list)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }

  String _abbreviateMapel(String mapel) {
    if (mapel.length <= 6) return mapel;
    
    final abbreviations = {
      'Matematika': 'Math',
      'Bahasa Indonesia': 'B. Indo',
      'Bahasa Inggris': 'B. Ing',
      'Ilmu Pengetahuan Alam': 'IPA',
      'Ilmu Pengetahuan Sosial': 'IPS',
      'Pendidikan Kewarganegaraan': 'PKN',
      'Pendidikan Jasmani': 'PJOK',
      'Seni Budaya': 'Seni',
      'Fisika': 'Fisika',
      'Kimia': 'Kimia',
      'Biologi': 'Bio',
      'Sejarah': 'Sej',
      'Geografi': 'Geo',
      'Ekonomi': 'Eko',
    };
    
    return abbreviations[mapel] ?? mapel.substring(0, 6);
  }

  List<PieChartSectionData> _buildPieChartSections(List<Nilai> nilaiList) {
    final predikatCount = {'A': 0, 'B': 0, 'C': 0, 'D': 0};
    
    for (var nilai in nilaiList) {
      predikatCount[nilai.predikat] = (predikatCount[nilai.predikat] ?? 0) + 1;
    }
    
    final total = nilaiList.length;
    if (total == 0) return [];

    final sections = <PieChartSectionData>[];
    
    predikatCount.forEach((predikat, count) {
      if (count > 0) {
        final percentage = (count / total) * 100;
        
        sections.add(
          PieChartSectionData(
            color: _getColorByPredikat(predikat),
            value: count.toDouble(),
            title: '${percentage.toStringAsFixed(0)}%',
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    });
    
    return sections;
  }

  Color _getColorByPredikat(String predikat) {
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

  Widget _buildLegendItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
    final bestNilai = nilaiList.reduce((a, b) => 
      predikatOrder[a.predikat]! > predikatOrder[b.predikat]! ? a : b
    );
    
    return bestNilai.predikat;
  }
}
