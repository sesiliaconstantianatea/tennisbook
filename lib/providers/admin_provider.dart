
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../models/venue.dart';
import '../repositories/admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepository _repository = AdminRepository();

  List<UserProfile> _users = [];
  List<Venue> _venues = [];
  List<Map<String, dynamic>> _assignments = [];

  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;

  List<UserProfile> get users => _users;
  List<Venue> get venues => _venues;
  List<Map<String, dynamic>> get assignments => _assignments;

  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;

  List<UserProfile> get managers =>
      _users.where((user) => user.role == 'manager').toList();

  Future<void> fetchAdminData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getUsers(),
        _repository.getAllVenues(),
        _repository.getVenueManagerAssignments(),
      ]);

      _users = results[0] as List<UserProfile>;
      _venues = results[1] as List<Venue>;
      _assignments =
          results[2] as List<Map<String, dynamic>>;
    } catch (e) {
      _errorMessage = 'Gagal memuat data Admin.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserRole({
    required String userId,
    required String role,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateUserRole(
        userId: userId,
        role: role,
      );

      await fetchAdminData();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah role pengguna.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<bool> assignVenueManager({
    required String venueId,
    required String managerId,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.assignVenueManager(
        venueId: venueId,
        managerId: managerId,
      );

      await fetchAdminData();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menetapkan Manager ke venue.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<bool> removeVenueManager({
    required String venueId,
    required String managerId,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.removeVenueManager(
        venueId: venueId,
        managerId: managerId,
      );

      await fetchAdminData();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus penugasan Manager.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }
}
