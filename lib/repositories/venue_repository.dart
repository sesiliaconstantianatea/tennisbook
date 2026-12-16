
import '../core/services/supabase_service.dart';
import '../models/venue.dart';

class VenueRepository {
  final _client = SupabaseService.client;

  Future<List<Venue>> getVenues() async {
    final response = await _client
        .from('venues')
        .select()
        .eq('is_active', true)
        .order('name');

    return response
        .map((item) => Venue.fromJson(item))
        .toList();
  }

  Future<Venue?> getVenueById(String id) async {
    final response = await _client
        .from('venues')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Venue.fromJson(response);
  }
}
