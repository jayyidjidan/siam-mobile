import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/jadwal_provider.dart';
import 'daftar_siswa_nilai_screen.dart';

class PilihMapelScreen extends StatelessWidget {
  const PilihMapelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jadwalProv = context.watch<JadwalProvider>();

    // Group jadwal by mata pelajaran (untuk simplicity, ambil unique mapel)
    final uniqueMapel = <String, String>{}; // mapel -> kelas
    for (var jadwal in jadwalProv.list) {
      uniqueMapel[jadwal.mataPelajaran] = jadwal.kelas;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Mata Pelajaran'),
      ),
      body: jadwalProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : uniqueMapel.isEmpty
              ? const Center(child: Text('Tidak ada jadwal mengajar'))
              : ListView.builder(
                  itemCount: uniqueMapel.length,
                  itemBuilder: (context, index) {
                    final mapel = uniqueMapel.keys.elementAt(index);
                    final kelas = uniqueMapel[mapel]!;
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.book, color: Colors.blue),
                        title: Text(mapel),
                        subtitle: Text('Kelas: $kelas'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DaftarSiswaNilaiScreen(
                                mapel: mapel,
                                kelas: kelas,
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