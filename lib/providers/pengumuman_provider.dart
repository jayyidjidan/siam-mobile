import 'package:flutter/material.dart';
import '../models/pengumuman.dart';
import '../services/firestore_service.dart';

class PengumumanProvider extends ChangeNotifier {
  final FirestoreService _db;
  List<Pengumuman> _list = [];
  bool _isLoading = false;

  List<Pengumuman> get list => _list;
  bool get isLoading => _isLoading;

  PengumumanProvider(this._db) {
    _listenPengumuman();
  }

  void _listenPengumuman() {
    _isLoading = true;
    notifyListeners();

    _db.streamPengumuman().listen((data) {
      _list = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addPengumuman(Pengumuman pengumuman) async {
    await _db.addPengumuman(pengumuman);
  }

  Future<void> updatePengumuman(Pengumuman pengumuman) async {
    await _db.updatePengumuman(pengumuman);
  }

  Future<void> deletePengumuman(String id) async {
    await _db.deletePengumuman(id);
  }

  // TAMBAHKAN METHOD INI
  Future<Pengumuman?> getPengumumanById(String id) async {
    try {
      return await _db.getPengumumanById(id);
    } catch (e) {
      print('Error getting pengumuman by id: $e');
      return null;
    }
  }
}
