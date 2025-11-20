import 'package:flutter/material.dart';
import '../models/guru.dart';
import '../services/firestore_service.dart';

class GuruProvider extends ChangeNotifier {
  final FirestoreService _db;
  List<Guru> _list = [];
  bool _isLoading = false;

  List<Guru> get list => _list;
  bool get isLoading => _isLoading;

  GuruProvider(this._db) {
    _listenGuru();
  }

  void _listenGuru() {
    _isLoading = true;
    notifyListeners();

    _db.streamGuru().listen((data) {
      _list = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addGuru(Guru guru) async {
    await _db.addGuru(guru);
  }

  Future<void> updateGuru(Guru guru) async {
    await _db.updateGuru(guru);
  }

  Future<void> deleteGuru(String id) async {
    await _db.deleteGuru(id);
  }
}
