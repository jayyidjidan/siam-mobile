class Jadwal {
  final String id;
  final String hari;
  final String jam;
  final String mataPelajaran;
  final String guruId;
  final String kelas;

  Jadwal({
    required this.id,
    required this.hari,
    required this.jam,
    required this.mataPelajaran,
    required this.guruId,
    required this.kelas,
  });

  factory Jadwal.fromDoc(String id, Map<String, dynamic> data) {
    return Jadwal(
      id: id,
      hari: data['hari'] ?? '',
      jam: data['jam'] ?? '',
      mataPelajaran: data['mata_pelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      kelas: data['kelas'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hari': hari,
      'jam': jam,
      'mata_pelajaran': mataPelajaran,
      'guruId': guruId,
      'kelas': kelas,
    };
  }
}
