class Nilai {
  final String id;
  final String siswaId;
  final String mapel;
  final double tugas;
  final double uts;
  final double uas;
  final double nilaiAkhir;
  final String predikat;
  final String semester;

  Nilai({
    required this.id,
    required this.siswaId,
    required this.mapel,
    required this.tugas,
    required this.uts,
    required this.uas,
    required this.nilaiAkhir,
    required this.predikat,
    this.semester = 'Ganjil 2024/2025',
  });

  factory Nilai.fromDoc(String id, Map<String, dynamic> data) {
    return Nilai(
      id: id,
      siswaId: data['siswaId'] ?? '',
      mapel: data['mapel'] ?? '',
      tugas: data['tugas'] ?? 0,
      uts: data['uts'] ?? 0,
      uas: data['uas'] ?? 0,
      nilaiAkhir: data['nilaiAkhir'] ?? 0,
      predikat: data['predikat'] ?? '',
      semester: data['semester'] ?? 'Ganjil 2024/2025',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'siswaId': siswaId,
      'mapel': mapel,
      'tugas': tugas,
      'uts': uts,
      'uas': uas,
      'nilaiAkhir': nilaiAkhir,
      'predikat': predikat,
      'semester': semester,
    };
  }
}