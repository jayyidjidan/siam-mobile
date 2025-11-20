import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/siswa_provider.dart';
import '../../providers/jadwal_provider.dart';
import '../../providers/guru_provider.dart';
import '../../models/guru.dart';
import '../../models/siswa.dart';
import '../../models/jadwal.dart';

class JadwalSiswaScreen extends StatelessWidget {
  const JadwalSiswaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final siswaProv = context.watch<SiswaProvider>();
    final jadwalProv = context.watch<JadwalProvider>();
    final guruProv = context.watch<GuruProvider>();

    // Cari data siswa berdasarkan refId dari user login
    Siswa? siswaSekarang;
    if (auth.user?.refId != null) {
      siswaSekarang = siswaProv.list.firstWhere(
        (siswa) => siswa.id == auth.user!.refId,
        orElse: () => Siswa(id: '', nis: '', nama: '', kelas: '', jurusan: ''),
      );
    }

    // Filter jadwal berdasarkan kelas siswa
    final jadwalSiswa = jadwalProv.list
        .where((jadwal) => jadwal.kelas == siswaSekarang?.kelas)
        .toList();

    // Group jadwal by hari
    final Map<String, List<Jadwal>> jadwalByHari = {};
    for (var jadwal in jadwalSiswa) {
      if (!jadwalByHari.containsKey(jadwal.hari)) {
        jadwalByHari[jadwal.hari] = [];
      }
      jadwalByHari[jadwal.hari]!.add(jadwal);
    }

    // Urutan hari
    final List<String> hariOrder = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Pelajaran')),
      body: siswaProv.isLoading || jadwalProv.isLoading || guruProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : siswaSekarang == null || siswaSekarang.id.isEmpty
          ? const Center(child: Text('Data siswa tidak ditemukan'))
          : jadwalSiswa.isEmpty
          ? const Center(child: Text('Belum ada jadwal untuk kelas Anda'))
          : ListView(
              children: [
                // Info Siswa
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jadwal Kelas: ${siswaSekarang.kelas}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Nama: ${siswaSekarang.nama}'),
                        Text('NIS: ${siswaSekarang.nis}'),
                      ],
                    ),
                  ),
                ),
                // List Jadwal per Hari
                ...hariOrder
                    .where((hari) => jadwalByHari.containsKey(hari))
                    .map((hari) {
                      return _buildHariSection(
                        context,
                        hari,
                        jadwalByHari[hari]!,
                        guruProv,
                      );
                    }),
              ],
            ),
    );
  }

  Widget _buildHariSection(
    BuildContext context,
    String hari,
    List<Jadwal> jadwalList,
    GuruProvider guruProv,
  ) {
    // Sort jadwal by jam
    jadwalList.sort((a, b) => a.jam.compareTo(b.jam));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Text(
              hari,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          ...jadwalList.map((jadwal) {
            final guru = guruProv.list.firstWhere(
              (g) => g.id == jadwal.guruId,
              orElse: () => Guru(
                id: '',
                nip: '',
                nama: 'Tidak Diketahui',
                mataPelajaran: '',
              ),
            );

            return ListTile(
              leading: const Icon(Icons.schedule, color: Colors.blue),
              title: Text(jadwal.mataPelajaran),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Jam: ${jadwal.jam}'),
                  Text('Guru: ${guru.nama}'),
                ],
              ),
              trailing: Chip(
                label: Text(
                  jadwal.kelas,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: Theme.of(context).primaryColor,
              ),
            );
          }),
        ],
      ),
    );
  }
}
