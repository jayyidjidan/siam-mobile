import 'package:flutter/material.dart';
import '../models/jadwal.dart';
import '../services/firestore_service.dart';

class JadwalProvider extends ChangeNotifier {
  final FirestoreService _db;
  List<Jadwal> _list = [];
  bool _isLoading = false;

  List<Jadwal> get list => _list;
  bool get isLoading => _isLoading;

  JadwalProvider(this._db) {
    _listenJadwal();
  }

  void _listenJadwal() {
    _isLoading = true;
    notifyListeners();

    _db.streamJadwal().listen((data) {
      _list = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addJadwal(Jadwal jadwal) async {
    await _db.addJadwal(jadwal);
  }

  Future<void> updateJadwal(Jadwal jadwal) async {
    await _db.updateJadwal(jadwal);
  }

  Future<void> deleteJadwal(String id) async {
    await _db.deleteJadwal(id);
  }
}
