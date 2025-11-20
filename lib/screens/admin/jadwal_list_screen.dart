import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/jadwal_provider.dart';
import '../../providers/guru_provider.dart';
import '../../models/jadwal.dart';
import '../../models/guru.dart';
import 'jadwal_form_screen.dart';

class JadwalListScreen extends StatelessWidget {
  const JadwalListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jadwalProv = context.watch<JadwalProvider>();
    final guruProv = context.watch<GuruProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const JadwalFormScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: jadwalProv.isLoading || guruProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : jadwalProv.list.isEmpty
              ? const Center(child: Text('Belum ada data jadwal'))
              : ListView.builder(
                  itemCount: jadwalProv.list.length,
                  itemBuilder: (context, index) {
                    final Jadwal j = jadwalProv.list[index];
                    final guru = guruProv.list
                        .firstWhere((g) => g.id == j.guruId, orElse: () => Guru(id: '', nip: '', nama: 'Tidak Diketahui', mataPelajaran: ''));
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.schedule, color: Colors.blue),
                        title: Text(j.mataPelajaran),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${j.hari}, ${j.jam}'),
                            Text('Kelas: ${j.kelas}'),
                            Text('Guru: ${guru.nama}'),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JadwalFormScreen(jadwal: j),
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