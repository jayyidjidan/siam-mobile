import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/siswa_provider.dart';
import '../../models/siswa.dart';
import 'siswa_form_screen.dart';

class SiswaListScreen extends StatelessWidget {
  const SiswaListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<SiswaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SiswaFormScreen()),
              );
            },
          ),
        ],
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.list.isEmpty
          ? const Center(child: Text('Belum ada data siswa'))
          : ListView.builder(
              itemCount: prov.list.length,
              itemBuilder: (context, index) {
                final Siswa s = prov.list[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(s.nama[0])),
                    title: Text(s.nama),
                    subtitle: Text('${s.kelas} - ${s.jurusan}'),
                    trailing: Text(s.nis),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SiswaFormScreen(siswa: s),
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
