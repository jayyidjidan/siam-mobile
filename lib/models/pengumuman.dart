import 'package:cloud_firestore/cloud_firestore.dart';

class Pengumuman {
  final String id;
  final String judul;
  final String isi;
  final DateTime tanggal;
  final String? dibuatOleh;

  Pengumuman({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
    this.dibuatOleh,
  });

  factory Pengumuman.fromDoc(String id, Map<String, dynamic> data) {
    return Pengumuman(
      id: id,
      judul: data['judul'] ?? '',
      isi: data['isi'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      dibuatOleh: data['dibuatOleh'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'isi': isi,
      'tanggal': Timestamp.fromDate(tanggal),
      'dibuatOleh': dibuatOleh,
    };
  }
}
