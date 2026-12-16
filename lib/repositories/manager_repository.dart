
import '../core/services/supabase_service.dart';
import '../models/booking.dart';
import '../models/venue.dart';

class ManagerRepository {
  final _client = SupabaseService.client;

  Future<List<Venue>> getManagedVenues(String managerId) async {
    final response = await _client
        .from('venue_managers')
        .select('venues(*)')
        .eq('manager_id', managerId);

    return response
        .map((item) {
          return Venue.fromJson(
            Map<String, dynamic>.from(item['venues']),
          );
        })
        .toList();
  }

  Future<List<Booking>> getManagedBookings(
    String managerId,
  ) async {
    final venues = await getManagedVenues(managerId);
    final venueIds = venues.map((venue) => venue.id).toList();

    if (venueIds.isEmpty) {
      return [];
    }

    final response = await _client
        .from('bookings')
        .select('*, courts!inner(name, venue_id)')
        .inFilter('courts.venue_id', venueIds)
        .order('booking_date', ascending: false);

    return response
        .map((item) => Booking.fromJson(item))
        .toList();
  }

  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    await _client.rpc(
      'manager_update_booking_status',
      params: {
        'p_booking_id': bookingId,
        'p_status': status,
      },
    );
  }

  Future<void> updateVenueCoordinates({
    required String venueId,
    required double latitude,
    required double longitude,
  }) async {
    await _client
        .from('venues')
        .update({
          'latitude': latitude,
          'longitude': longitude,
        })
        .eq('id', venueId);
  }
}
