import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/siswa_provider.dart';
import '../../models/siswa.dart';
import 'input_nilai_form_screen.dart';

class DaftarSiswaNilaiScreen extends StatelessWidget {
  final String mapel;
  final String kelas;

  const DaftarSiswaNilaiScreen({
    super.key,
    required this.mapel,
    required this.kelas,
  });

  @override
  Widget build(BuildContext context) {
    final siswaProv = context.watch<SiswaProvider>();

    // Filter siswa by kelas
    final siswaInKelas = siswaProv.list
        .where((siswa) => siswa.kelas == kelas)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Siswa $kelas - $mapel'),
      ),
      body: siswaProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : siswaInKelas.isEmpty
              ? const Center(child: Text('Tidak ada siswa di kelas ini'))
              : ListView.builder(
                  itemCount: siswaInKelas.length,
                  itemBuilder: (context, index) {
                    final Siswa s = siswaInKelas[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(s.nama[0]),
                        ),
                        title: Text(s.nama),
                        subtitle: Text('NIS: ${s.nis}'),
                        trailing: const Icon(Icons.assignment, color: Colors.green),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InputNilaiFormScreen(
                                siswa: s,
                                mapel: mapel,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}