import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/guru_provider.dart';
import '../../models/guru.dart';
import 'guru_form_screen.dart';

class GuruListScreen extends StatelessWidget {
  const GuruListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<GuruProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuruFormScreen()),
              );
            },
          ),
        ],
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.list.isEmpty
          ? const Center(child: Text('Belum ada data guru'))
          : ListView.builder(
              itemCount: prov.list.length,
              itemBuilder: (context, index) {
                final Guru g = prov.list[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(g.nama[0])),
                    title: Text(g.nama),
                    subtitle: Text(g.mataPelajaran),
                    trailing: Text(g.nip),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GuruFormScreen(guru: g),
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
