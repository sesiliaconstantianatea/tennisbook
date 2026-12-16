
import '../core/services/supabase_service.dart';
import '../models/court.dart';

class CourtRepository {
  final _client = SupabaseService.client;

  Future<List<Court>> getCourtsByVenue(String venueId) async {
    final response = await _client
        .from('courts')
        .select()
        .eq('venue_id', venueId)
        .eq('is_active', true)
        .order('name');

    return response.map((item) => Court.fromJson(item)).toList();
  }

  Future<List<Court>> getCourtsForManagement(String venueId) async {
    final response = await _client
        .from('courts')
        .select()
        .eq('venue_id', venueId)
        .order('name');

    return response.map((item) => Court.fromJson(item)).toList();
  }

  Future<Court?> getCourtById(String id) async {
    final response = await _client
        .from('courts')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Court.fromJson(response);
  }

  Future<void> createCourt({
    required String venueId,
    required String name,
    required String description,
    required double pricePerHour,
  }) async {
    await _client.from('courts').insert({
      'venue_id': venueId,
      'name': name,
      'description': description,
      'price_per_hour': pricePerHour,
      'is_active': true,
    });
  }

  Future<void> updateCourt({
    required String courtId,
    required String name,
    required String description,
    required double pricePerHour,
  }) async {
    await _client.from('courts').update({
      'name': name,
      'description': description,
      'price_per_hour': pricePerHour,
    }).eq('id', courtId);
  }

  Future<void> deactivateCourt(String courtId) async {
    await _client
        .from('courts')
        .update({'is_active': false})
        .eq('id', courtId);
  }

  Future<void> activateCourt(String courtId) async {
    await _client
        .from('courts')
        .update({'is_active': true})
        .eq('id', courtId);
  }
}
