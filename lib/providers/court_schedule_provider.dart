
import 'package:flutter/material.dart';

import '../models/court_schedule.dart';
import '../repositories/court_schedule_repository.dart';

class CourtScheduleProvider extends ChangeNotifier {
  final CourtScheduleRepository _repository =
      CourtScheduleRepository();

  List<CourtSchedule> schedules = [];

  bool isLoading = false;
  bool isGenerating = false;
  bool isUpdatingAvailability = false;

  String? errorMessage;

  // Fitur Customer: hanya slot tersedia.
  Future<void> fetchSchedules({
    required String courtId,
    required DateTime date,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      schedules = await _repository.getSchedulesByCourt(
        courtId: courtId,
        date: date,
      );
    } catch (e) {
      errorMessage = e.toString();
      schedules = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Fitur Manager: semua slot pada tanggal yang dipilih.
  Future<void> fetchSchedulesForManagement({
    required String courtId,
    required DateTime date,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      schedules = await _repository.getSchedulesForManagement(
        courtId: courtId,
        date: date,
      );
    } catch (e) {
      errorMessage = e.toString();
      schedules = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> generateSchedules({
    required String courtId,
    required DateTime startDate,
    int days = 30,
  }) async {
    isGenerating = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.generateManagerSchedules(
        courtId: courtId,
        startDate: startDate,
        days: days,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  Future<bool> updateScheduleAvailability({
    required String courtId,
    required DateTime date,
    required String scheduleId,
    required bool isAvailable,
  }) async {
    isUpdatingAvailability = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.setScheduleAvailability(
        scheduleId: scheduleId,
        isAvailable: isAvailable,
      );

      await fetchSchedulesForManagement(
        courtId: courtId,
        date: date,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isUpdatingAvailability = false;
      notifyListeners();
    }
  }
}
