
import 'package:flutter/material.dart';

import '../models/venue.dart';
import '../repositories/venue_repository.dart';

class VenueProvider extends ChangeNotifier {
  final VenueRepository _repository;

  VenueProvider({VenueRepository? repository})
      : _repository = repository ?? VenueRepository();

  List<Venue> _venues = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Venue> get venues => _venues;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchVenues() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _venues = await _repository.getVenues();
    } catch (e) {
      _errorMessage = 'Gagal memuat data venue.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
