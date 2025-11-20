import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pengumuman_provider.dart';
import '../../models/pengumuman.dart';
import 'pengumuman_form_screen.dart';

class PengumumanListScreen extends StatelessWidget {
  const PengumumanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PengumumanProvider>();

    // DEBUGGING: Print state changes
    print('🔄 PengumumanListScreen rebuilt - isLoading: ${prov.isLoading}, item count: ${prov.list.length}');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengumuman'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              print('➕ Navigate to PengumumanFormScreen');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PengumumanFormScreen()),
              );
            },
          ),
          // TOMBOL REFRESH UNTUK DEBUGGING
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              print('🔄 Manual refresh triggered');
              // Force provider to reinitialize stream
              final provider = context.read<PengumumanProvider>();
              provider.notifyListeners();
            },
          ),
        ],
      ),
      body: _buildBody(prov),
    );
  }

  Widget _buildBody(PengumumanProvider prov) {
    if (prov.isLoading) {
      print('⏳ Showing loading indicator');
      return const Center(child: CircularProgressIndicator());
    }

    if (prov.list.isEmpty) {
      print('📭 Showing empty state - no pengumuman found');
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.announcement_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Belum ada pengumuman',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    print('📋 Rendering list with ${prov.list.length} pengumuman');
    
    // DEBUG: Print each item
    for (var i = 0; i < prov.list.length; i++) {
      final p = prov.list[i];
      print('   📢 Item $i: "${p.judul}" - ${p.tanggal}');
    }

    return ListView.builder(
      itemCount: prov.list.length,
      itemBuilder: (context, index) {
        final Pengumuman p = prov.list[index];
        
        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          child: ListTile(
            leading: const Icon(
              Icons.announcement,
              color: Colors.orange,
            ),
            title: Text(
              p.judul,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  p.isi.length > 100
                      ? '${p.isi.substring(0, 100)}...'
                      : p.isi,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_formatDate(p.tanggal)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              print('🎯 Tapped on pengumuman: "${p.judul}"');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PengumumanFormScreen(pengumuman: p),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}