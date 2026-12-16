
import 'package:flutter/material.dart';

import '../repositories/auth_repository.dart';
import '../services/fcm_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  final FcmService _fcmService = FcmService();

  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    loadUserRole();
  }

  bool isLoading = false;
  String? errorMessage;
  String? notificationErrorMessage;
  String? _currentUserRole;

  bool get isLoggedIn => _repository.isLoggedIn;
  String? get currentUserId => _repository.currentUserId;
  String get currentUserName => _repository.currentUserName;
  String get currentUserEmail => _repository.currentUserEmail;
  String? get currentUserRole => _currentUserRole;

  bool get isManager => _currentUserRole == 'manager';
  bool get isAdmin => _currentUserRole == 'admin';

  Future<void> loadUserRole() async {
    if (!_repository.isLoggedIn) {
      _currentUserRole = null;
      notifyListeners();
      return;
    }

    try {
      _currentUserRole = await _repository.getCurrentUserRole();
    } catch (e) {
      _currentUserRole = null;
      errorMessage = 'Gagal memuat role akun.';
      notifyListeners();
      return;
    }

    if (_currentUserRole == 'customer' && currentUserId != null) {
      try {
        await _fcmService.registerToken(currentUserId!);
        notificationErrorMessage = null;
      } catch (e) {
        notificationErrorMessage =
            'Gagal mendaftarkan notifikasi pada perangkat.';
      }
    }

    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notificationErrorMessage = null;
    notifyListeners();

    try {
      await _repository.login(
        email: email,
        password: password,
      );

      await loadUserRole();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final userId = currentUserId;

    if (userId != null) {
      try {
        await _fcmService.unregisterToken(userId);
      } catch (e) {
        notificationErrorMessage =
            'Token notifikasi gagal dihapus dari perangkat.';
      }
    }

    await _repository.logout();

    _currentUserRole = null;
    notifyListeners();
  }
}
