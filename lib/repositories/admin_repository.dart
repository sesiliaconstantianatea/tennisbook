
import '../core/services/supabase_service.dart';
import '../models/user_profile.dart';
import '../models/venue.dart';

class AdminRepository {
  final _client = SupabaseService.client;

  // Mengambil seluruh data pengguna.
  Future<List<UserProfile>> getUsers() async {
    final response = await _client
        .from('profiles')
        .select('id, full_name, phone, role')
        .order('full_name');

    return response
        .map((item) => UserProfile.fromJson(item))
        .toList();
  }

  // Mengambil seluruh venue, termasuk yang tidak aktif.
  Future<List<Venue>> getAllVenues() async {
    final response = await _client
        .from('venues')
        .select()
        .order('name');

    return response
        .map((item) => Venue.fromJson(item))
        .toList();
  }

  // Mengambil data penugasan Manager ke venue.
  Future<List<Map<String, dynamic>>> getVenueManagerAssignments() async {
    final response = await _client
        .from('venue_managers')
        .select('id, venue_id, manager_id')
        .order('created_at', ascending: false);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Mengubah role pengguna.
  Future<void> updateUserRole({
    required String userId,
    required String role,
  }) async {
    await _client.rpc(
      'admin_set_user_role',
      params: {
        'p_user_id': userId,
        'p_role': role,
      },
    );
  }

  // Menetapkan Manager ke venue.
  Future<void> assignVenueManager({
    required String venueId,
    required String managerId,
  }) async {
    await _client.rpc(
      'admin_assign_venue_manager',
      params: {
        'p_venue_id': venueId,
        'p_manager_id': managerId,
      },
    );
  }

  // Menghapus penugasan Manager dari venue.
  Future<void> removeVenueManager({
    required String venueId,
    required String managerId,
  }) async {
    await _client.rpc(
      'admin_remove_venue_manager',
      params: {
        'p_venue_id': venueId,
        'p_manager_id': managerId,
      },
    );
  }
}
