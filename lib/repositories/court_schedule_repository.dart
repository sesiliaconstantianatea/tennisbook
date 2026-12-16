
import '../core/services/supabase_service.dart';
import '../models/court_schedule.dart';

class CourtScheduleRepository {
  final _client = SupabaseService.client;

  // Digunakan Customer: hanya mengambil slot yang tersedia.
  Future<List<CourtSchedule>> getSchedulesByCourt({
    required String courtId,
    required DateTime date,
  }) async {
    final formattedDate = date.toIso8601String().split('T').first;

    final response = await _client
        .from('court_schedules')
        .select()
        .eq('court_id', courtId)
        .eq('schedule_date', formattedDate)
        .eq('is_available', true)
        .order('start_time');

    return response
        .map((item) => CourtSchedule.fromJson(item))
        .toList();
  }

  // Digunakan Manager: mengambil semua slot, termasuk yang ditutup.
  Future<List<CourtSchedule>> getSchedulesForManagement({
    required String courtId,
    required DateTime date,
  }) async {
    final formattedDate = date.toIso8601String().split('T').first;

    final response = await _client
        .from('court_schedules')
        .select()
        .eq('court_id', courtId)
        .eq('schedule_date', formattedDate)
        .order('start_time');

    return response
        .map((item) => CourtSchedule.fromJson(item))
        .toList();
  }

  Future<void> generateManagerSchedules({
    required String courtId,
    required DateTime startDate,
    int days = 30,
  }) async {
    await _client.rpc(
      'generate_manager_schedules',
      params: {
        'p_court_id': courtId,
        'p_start_date': startDate.toIso8601String().split('T').first,
        'p_days': days,
      },
    );
  }

  Future<void> setScheduleAvailability({
    required String scheduleId,
    required bool isAvailable,
  }) async {
    await _client.rpc(
      'set_schedule_availability',
      params: {
        'p_schedule_id': scheduleId,
        'p_is_available': isAvailable,
      },
    );
  }
}
