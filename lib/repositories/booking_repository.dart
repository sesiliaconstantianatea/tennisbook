
import '../core/services/supabase_service.dart';
import '../models/booking.dart';

class BookingRepository {
  final _client = SupabaseService.client;

  Future<List<Booking>> getBookingsByCustomer(
    String customerId,
  ) async {
    final response = await _client
        .from('bookings')
        .select()
        .eq('customer_id', customerId)
        .order('booking_date', ascending: false);

    return response
        .map((item) => Booking.fromJson(item))
        .toList();
  }

  Future<Booking?> getBookingById(String id) async {
    final response = await _client
        .from('bookings')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Booking.fromJson(response);
  }

  Future<Booking> createBooking({
    required String courtId,
    required DateTime bookingDate,
    required String startTime,
    required int durationHours,
    String? notes,
  }) async {
    final response = await _client.rpc(
      'create_booking',
      params: {
        'p_court_id': courtId,
        'p_booking_date':
            bookingDate.toIso8601String().split('T').first,
        'p_start_time': startTime.length == 5
            ? '$startTime:00'
            : startTime,
        'p_duration_hours': durationHours,
        'p_notes': notes,
      },
    );

    if (response is! List || response.isEmpty) {
      throw Exception('Booking gagal dibuat.');
    }

    return Booking.fromJson(
      Map<String, dynamic>.from(response.first),
    );
  }

  Future<Booking> cancelBooking(String bookingId) async {
    await _client.rpc(
      'customer_cancel_booking',
      params: {
        'p_booking_id': bookingId,
      },
    );

    final updatedBooking = await getBookingById(bookingId);

    if (updatedBooking == null) {
      throw Exception('Data booking tidak ditemukan.');
    }

    return updatedBooking;
  }
}
