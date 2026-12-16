
import 'package:flutter/material.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';

class CourtProvider extends ChangeNotifier {
  final CourtRepository _repository = CourtRepository();

  List<Court> _courts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Court> get courts => _courts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCourts(String venueId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courts = await _repository.getCourtsByVenue(venueId);
    } catch (e) {
      _errorMessage = 'Gagal memuat data lapangan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCourtsForManagement(String venueId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courts = await _repository.getCourtsForManagement(venueId);
    } catch (e) {
      _errorMessage = 'Gagal memuat data pengelolaan lapangan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCourt({
    required String venueId,
    required String name,
    required String description,
    required double pricePerHour,
  }) async {
    try {
      await _repository.createCourt(
        venueId: venueId,
        name: name,
        description: description,
        pricePerHour: pricePerHour,
      );

      await fetchCourtsForManagement(venueId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan lapangan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCourt({
    required String courtId,
    required String venueId,
    required String name,
    required String description,
    required double pricePerHour,
  }) async {
    try {
      await _repository.updateCourt(
        courtId: courtId,
        name: name,
        description: description,
        pricePerHour: pricePerHour,
      );

      await fetchCourtsForManagement(venueId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui lapangan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivateCourt({
    required String courtId,
    required String venueId,
  }) async {
    try {
      await _repository.deactivateCourt(courtId);
      await fetchCourtsForManagement(venueId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menonaktifkan lapangan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> activateCourt({
    required String courtId,
    required String venueId,
  }) async {
    try {
      await _repository.activateCourt(courtId);
      await fetchCourtsForManagement(venueId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengaktifkan kembali lapangan: $e';
      notifyListeners();
      return false;
    }
  }
}
