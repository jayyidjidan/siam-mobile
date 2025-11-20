import 'package:flutter/material.dart';
import '../models/nilai.dart';
import '../services/firestore_service.dart';

class NilaiProvider extends ChangeNotifier {
  final FirestoreService _db;
  List<Nilai> _list = [];
  bool _isLoading = false;

  List<Nilai> get list => _list;
  bool get isLoading => _isLoading;

  NilaiProvider(this._db);

  Future<void> loadNilaiBySiswa(String siswaId) async {
    _isLoading = true;
    notifyListeners();

    _db.streamNilaiBySiswa(siswaId).listen((data) {
      _list = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> saveNilai(Nilai nilai) async {
    await _db.saveNilai(nilai);
  }

  Future<Nilai?> getNilaiBySiswaAndMapel(String siswaId, String mapel) async {
    return await _db.getNilaiBySiswaAndMapel(siswaId, mapel);
  }
}
