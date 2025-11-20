import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pengumuman_provider.dart';
import '../../models/pengumuman.dart';

class PengumumanDetailScreen extends StatelessWidget {
  final String pengumumanId;

  const PengumumanDetailScreen({
    super.key,
    required this.pengumumanId,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Pengumuman?>(
      future: Provider.of<PengumumanProvider>(context, listen: false)
          .getPengumumanById(pengumumanId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Pengumuman'),
            ),
            body: const Center(child: Text('Pengumuman tidak ditemukan')),
          );
        }

        final pengumuman = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengumuman'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pengumuman.judul,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(pengumuman.tanggal),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      pengumuman.isi,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (pengumuman.dibuatOleh != null)
                  Text(
                    'Dibuat oleh: ${pengumuman.dibuatOleh}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}