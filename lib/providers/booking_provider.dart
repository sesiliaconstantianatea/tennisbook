
import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../repositories/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepository _repository = BookingRepository();

  List<Booking> _bookings = [];
  bool _isLoading = false;
  bool _isCancelling = false;
  String? _errorMessage;

  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  bool get isCancelling => _isCancelling;
  String? get errorMessage => _errorMessage;

  Future<void> fetchBookings(String customerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _repository.getBookingsByCustomer(customerId);
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat pemesanan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Booking?> createBooking({
    required String courtId,
    required DateTime bookingDate,
    required String startTime,
    required int durationHours,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final booking = await _repository.createBooking(
        courtId: courtId,
        bookingDate: bookingDate,
        startTime: startTime,
        durationHours: durationHours,
        notes: notes,
      );

      _bookings.insert(0, booking);
      return booking;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Booking?> cancelBooking(String bookingId) async {
    _isCancelling = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedBooking =
          await _repository.cancelBooking(bookingId);

      final index = _bookings.indexWhere(
        (booking) => booking.id == bookingId,
      );

      if (index != -1) {
        _bookings[index] = updatedBooking;
      }

      return updatedBooking;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isCancelling = false;
      notifyListeners();
    }
  }
}
