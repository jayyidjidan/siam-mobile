import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/siswa.dart';
import '../models/guru.dart';
import '../models/jadwal.dart';
import '../models/nilai.dart';
import '../models/pengumuman.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===== SISWA =====
  Stream<List<Siswa>> streamSiswa() {
    print('🎯 [SISWA] Setting up stream...');
    return _db.collection('siswa').snapshots().map((snap) {
      final data = snap.docs.map((doc) {
        print('📄 [SISWA] Processing doc: ${doc.id} - ${doc.data()['nama']}');
        return Siswa.fromDoc(doc.id, doc.data());
      }).toList();
      print('✅ [SISWA] Stream emitting ${data.length} items');
      return data;
    }).handleError((error) {
      print('❌ [SISWA] Stream error: $error');
      throw error;
    });
  }

  Future<void> addSiswa(Siswa siswa) async {
    print('➕ [SISWA] Adding: ${siswa.nama} (NIS: ${siswa.nis})');
    try {
      final result = await _db.collection('siswa').add(siswa.toMap());
      print('✅ [SISWA] Added successfully with ID: ${result.id}');
    } catch (e) {
      print('❌ [SISWA] Add error: $e');
      rethrow;
    }
  }

  Future<void> updateSiswa(Siswa siswa) async {
    print('✏️ [SISWA] Updating: ${siswa.nama} (ID: ${siswa.id})');
    try {
      await _db.collection('siswa').doc(siswa.id).update(siswa.toMap());
      print('✅ [SISWA] Updated successfully');
    } catch (e) {
      print('❌ [SISWA] Update error: $e');
      rethrow;
    }
  }

  Future<void> deleteSiswa(String id) async {
    print('🗑️ [SISWA] Deleting ID: $id');
    try {
      await _db.collection('siswa').doc(id).delete();
      print('✅ [SISWA] Deleted successfully');
    } catch (e) {
      print('❌ [SISWA] Delete error: $e');
      rethrow;
    }
  }

  // ===== GURU =====
  Stream<List<Guru>> streamGuru() {
    print('🎯 [GURU] Setting up stream...');
    return _db.collection('guru').snapshots().map((snap) {
      final data = snap.docs.map((doc) {
        print('📄 [GURU] Processing doc: ${doc.id} - ${doc.data()['nama']}');
        return Guru.fromDoc(doc.id, doc.data());
      }).toList();
      print('✅ [GURU] Stream emitting ${data.length} items');
      return data;
    }).handleError((error) {
      print('❌ [GURU] Stream error: $error');
      throw error;
    });
  }

  Future<void> addGuru(Guru guru) async {
    print('➕ [GURU] Adding: ${guru.nama} (NIP: ${guru.nip})');
    try {
      final result = await _db.collection('guru').add(guru.toMap());
      print('✅ [GURU] Added successfully with ID: ${result.id}');
    } catch (e) {
      print('❌ [GURU] Add error: $e');
      rethrow;
    }
  }

  Future<void> updateGuru(Guru guru) async {
    print('✏️ [GURU] Updating: ${guru.nama} (ID: ${guru.id})');
    try {
      await _db.collection('guru').doc(guru.id).update(guru.toMap());
      print('✅ [GURU] Updated successfully');
    } catch (e) {
      print('❌ [GURU] Update error: $e');
      rethrow;
    }
  }

  Future<void> deleteGuru(String id) async {
    print('🗑️ [GURU] Deleting ID: $id');
    try {
      await _db.collection('guru').doc(id).delete();
      print('✅ [GURU] Deleted successfully');
    } catch (e) {
      print('❌ [GURU] Delete error: $e');
      rethrow;
    }
  }

  // ===== JADWAL =====
  Stream<List<Jadwal>> streamJadwal() {
    print('🎯 [JADWAL] Setting up stream...');
    return _db.collection('jadwal').snapshots().map((snap) {
      final data = snap.docs.map((doc) {
        final docData = doc.data();
        print(
            '📄 [JADWAL] Processing: ${docData['mata_pelajaran']} - ${docData['hari']}');
        return Jadwal.fromDoc(doc.id, docData);
      }).toList();
      print('✅ [JADWAL] Stream emitting ${data.length} items');
      return data;
    }).handleError((error) {
      print('❌ [JADWAL] Stream error: $error');
      throw error;
    });
  }

  Stream<List<Jadwal>> streamJadwalByKelas(String kelas) {
    print('🎯 [JADWAL] Setting up stream for kelas: $kelas');
    return _db
        .collection('jadwal')
        .where('kelas', isEqualTo: kelas)
        .snapshots()
        .map((snap) {
      final data = snap.docs.map((doc) {
        final docData = doc.data();
        print('📄 [JADWAL] Processing: ${docData['mata_pelajaran']}');
        return Jadwal.fromDoc(doc.id, docData);
      }).toList();
      print('✅ [JADWAL] Stream emitting ${data.length} items for kelas $kelas');
      return data;
    }).handleError((error) {
      print('❌ [JADWAL] Stream error for kelas $kelas: $error');
      throw error;
    });
  }

  Future<void> addJadwal(Jadwal jadwal) async {
    print('➕ [JADWAL] Adding: ${jadwal.mataPelajaran} - ${jadwal.hari}');
    try {
      final result = await _db.collection('jadwal').add(jadwal.toMap());
      print('✅ [JADWAL] Added successfully with ID: ${result.id}');
    } catch (e) {
      print('❌ [JADWAL] Add error: $e');
      rethrow;
    }
  }

  Future<void> updateJadwal(Jadwal jadwal) async {
    print('✏️ [JADWAL] Updating: ${jadwal.mataPelajaran} (ID: ${jadwal.id})');
    try {
      await _db.collection('jadwal').doc(jadwal.id).update(jadwal.toMap());
      print('✅ [JADWAL] Updated successfully');
    } catch (e) {
      print('❌ [JADWAL] Update error: $e');
      rethrow;
    }
  }

  Future<void> deleteJadwal(String id) async {
    print('🗑️ [JADWAL] Deleting ID: $id');
    try {
      await _db.collection('jadwal').doc(id).delete();
      print('✅ [JADWAL] Deleted successfully');
    } catch (e) {
      print('❌ [JADWAL] Delete error: $e');
      rethrow;
    }
  }

  // ===== NILAI =====
  Stream<List<Nilai>> streamNilaiBySiswa(String siswaId) {
    print('🎯 [NILAI] Setting up stream for siswa: $siswaId');
    return _db
        .collection('nilai')
        .where('siswaId', isEqualTo: siswaId)
        .snapshots()
        .map((snap) {
      final data = snap.docs.map((doc) {
        final docData = doc.data();
        print(
            '📄 [NILAI] Processing: ${docData['mapel']} - ${docData['nilaiAkhir']}');
        return Nilai.fromDoc(doc.id, docData);
      }).toList();
      print(
          '✅ [NILAI] Stream emitting ${data.length} items for siswa $siswaId');
      return data;
    }).handleError((error) {
      print('❌ [NILAI] Stream error for siswa $siswaId: $error');
      throw error;
    });
  }

  Stream<List<Nilai>> streamNilaiByMapel(String mapel) {
    print('🎯 [NILAI] Setting up stream for mapel: $mapel');
    return _db
        .collection('nilai')
        .where('mapel', isEqualTo: mapel)
        .snapshots()
        .map((snap) {
      final data = snap.docs.map((doc) {
        final docData = doc.data();
        print(
            '📄 [NILAI] Processing: ${docData['siswaId']} - ${docData['nilaiAkhir']}');
        return Nilai.fromDoc(doc.id, docData);
      }).toList();
      print('✅ [NILAI] Stream emitting ${data.length} items for mapel $mapel');
      return data;
    }).handleError((error) {
      print('❌ [NILAI] Stream error for mapel $mapel: $error');
      throw error;
    });
  }

  Future<Nilai?> getNilaiBySiswaAndMapel(String siswaId, String mapel) async {
    print('🔍 [NILAI] Querying for siswa: $siswaId, mapel: $mapel');
    try {
      final query = await _db
          .collection('nilai')
          .where('siswaId', isEqualTo: siswaId)
          .where('mapel', isEqualTo: mapel)
          .get();

      if (query.docs.isEmpty) {
        print('📭 [NILAI] No data found for siswa $siswaId and mapel $mapel');
        return null;
      }

      print('✅ [NILAI] Found data: ${query.docs.first.data()}');
      return Nilai.fromDoc(query.docs.first.id, query.docs.first.data());
    } catch (e) {
      print('❌ [NILAI] Query error: $e');
      rethrow;
    }
  }

  Future<void> saveNilai(Nilai nilai) async {
    final action = nilai.id.isEmpty ? 'Adding' : 'Updating';
    print(
        '💾 [NILAI] $action nilai for siswa: ${nilai.siswaId}, mapel: ${nilai.mapel}');

    try {
      if (nilai.id.isEmpty) {
        final result = await _db.collection('nilai').add(nilai.toMap());
        print('✅ [NILAI] Added successfully with ID: ${result.id}');
      } else {
        await _db.collection('nilai').doc(nilai.id).set(nilai.toMap());
        print('✅ [NILAI] Updated successfully');
      }
    } catch (e) {
      print('❌ [NILAI] Save error: $e');
      rethrow;
    }
  }

  // ===== PENGUMUMAN =====
  Stream<List<Pengumuman>> streamPengumuman() {
    print('🎯 [PENGUMUMAN] Setting up stream...');
    return _db
        .collection('pengumuman')
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map((snap) {
      final data = snap.docs.map((doc) {
        final docData = doc.data();
        print(
            '📄 [PENGUMUMAN] Processing: "${docData['judul']}" - ${docData['tanggal']}');
        return Pengumuman.fromDoc(doc.id, docData);
      }).toList();
      print('✅ [PENGUMUMAN] Stream emitting ${data.length} items');
      return data;
    }).handleError((error) {
      print('❌ [PENGUMUMAN] Stream error: $error');
      throw error;
    });
  }

  Future<void> addPengumuman(Pengumuman pengumuman) async {
    print('➕ [PENGUMUMAN] Adding: "${pengumuman.judul}"');
    try {
      final result = await _db.collection('pengumuman').add(pengumuman.toMap());
      print('✅ [PENGUMUMAN] Added successfully with ID: ${result.id}');
    } catch (e) {
      print('❌ [PENGUMUMAN] Add error: $e');
      rethrow;
    }
  }

  Future<void> updatePengumuman(Pengumuman pengumuman) async {
    print(
        '✏️ [PENGUMUMAN] Updating: "${pengumuman.judul}" (ID: ${pengumuman.id})');
    try {
      await _db
          .collection('pengumuman')
          .doc(pengumuman.id)
          .update(pengumuman.toMap());
      print('✅ [PENGUMUMAN] Updated successfully');
    } catch (e) {
      print('❌ [PENGUMUMAN] Update error: $e');
      rethrow;
    }
  }

  Future<void> deletePengumuman(String id) async {
    print('🗑️ [PENGUMUMAN] Deleting ID: $id');
    try {
      await _db.collection('pengumuman').doc(id).delete();
      print('✅ [PENGUMUMAN] Deleted successfully');
    } catch (e) {
      print('❌ [PENGUMUMAN] Delete error: $e');
      rethrow;
    }
  }

  Future<Pengumuman?> getPengumumanById(String id) async {
    print('🔍 [PENGUMUMAN] Getting by ID: $id');
    try {
      final doc = await _db.collection('pengumuman').doc(id).get();
      if (!doc.exists) {
        print('📭 [PENGUMUMAN] Document not found for ID: $id');
        return null;
      }
      print('✅ [PENGUMUMAN] Found document: ${doc.data()?['judul']}');
      return Pengumuman.fromDoc(doc.id, doc.data()!);
    } catch (e) {
      print('❌ [PENGUMUMAN] Get by ID error: $e');
      rethrow;
    }
  }
}
