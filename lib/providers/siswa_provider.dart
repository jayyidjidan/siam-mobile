import 'package:flutter/material.dart';
import '../models/siswa.dart';
import '../services/firestore_service.dart';

class SiswaProvider extends ChangeNotifier {
  final FirestoreService _db;
  List<Siswa> _list = [];
  bool _isLoading = false;

  List<Siswa> get list => _list;
  bool get isLoading => _isLoading;

  SiswaProvider(this._db) {
    _listenSiswa();
  }

  void _listenSiswa() {
    _isLoading = true;
    notifyListeners();

    _db.streamSiswa().listen((data) {
      _list = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addSiswa(Siswa siswa) async {
    await _db.addSiswa(siswa);
  }

  Future<void> updateSiswa(Siswa siswa) async {
    await _db.updateSiswa(siswa);
  }

  Future<void> deleteSiswa(String id) async {
    await _db.deleteSiswa(id);
  }
}