import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pengumuman_provider.dart';
import 'pengumuman_detail_screen.dart';

class PengumumanListScreen extends StatelessWidget {
  const PengumumanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PengumumanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengumuman'),
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.list.isEmpty
              ? const Center(child: Text('Belum ada pengumuman'))
              : ListView.builder(
                  itemCount: prov.list.length,
                  itemBuilder: (context, index) {
                    final pengumuman = prov.list[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.announcement, color: Colors.orange),
                        title: Text(
                          pengumuman.judul,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              pengumuman.isi.length > 100 
                                  ? '${pengumuman.isi.substring(0, 100)}...' 
                                  : pengumuman.isi,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatDate(pengumuman.tanggal),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PengumumanDetailScreen(
                                pengumumanId: pengumuman.id,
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}