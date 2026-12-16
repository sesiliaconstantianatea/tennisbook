
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/booking.dart';
import '../models/venue.dart';
import '../repositories/manager_repository.dart';

class ManagerProvider extends ChangeNotifier {
  final ManagerRepository _repository = ManagerRepository();

  List<Venue> _venues = [];
  List<Booking> _bookings = [];

  bool _isLoading = false;
  bool _isLoadingBookings = false;
  bool _isUpdatingBooking = false;
  bool _isUpdatingLocation = false;

  String? _errorMessage;
  String? _bookingErrorMessage;
  String? _locationErrorMessage;

  List<Venue> get venues => _venues;
  List<Booking> get bookings => _bookings;

  bool get isLoading => _isLoading;
  bool get isLoadingBookings => _isLoadingBookings;
  bool get isUpdatingBooking => _isUpdatingBooking;
  bool get isUpdatingLocation => _isUpdatingLocation;

  String? get errorMessage => _errorMessage;
  String? get bookingErrorMessage => _bookingErrorMessage;
  String? get locationErrorMessage => _locationErrorMessage;

  Future<void> fetchManagedVenues(String managerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _venues = await _repository.getManagedVenues(managerId);
    } catch (e) {
      _venues = [];
      _errorMessage = 'Gagal memuat venue yang dikelola.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchManagedBookings(String managerId) async {
    _isLoadingBookings = true;
    _bookingErrorMessage = null;
    notifyListeners();

    try {
      _bookings = await _repository.getManagedBookings(managerId);
    } catch (e) {
      _bookingErrorMessage = 'Gagal memuat data booking.';
    } finally {
      _isLoadingBookings = false;
      notifyListeners();
    }
  }

  Future<bool> updateBookingStatus({
    required String bookingId,
    required String status,
    required String managerId,
  }) async {
    _isUpdatingBooking = true;
    _bookingErrorMessage = null;
    notifyListeners();

    try {
      await _repository.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );

      await fetchManagedBookings(managerId);
      return true;
    } catch (e) {
      _bookingErrorMessage = 'Gagal memperbarui status booking.';
      return false;
    } finally {
      _isUpdatingBooking = false;
      notifyListeners();
    }
  }

  Future<bool> updateVenueLocation(Venue venue) async {
    _isUpdatingLocation = true;
    _locationErrorMessage = null;
    notifyListeners();

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Aktifkan GPS/lokasi perangkat terlebih dahulu.',
        );
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan aplikasi.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      await _repository.updateVenueCoordinates(
        venueId: venue.id,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      _venues = _venues.map((item) {
        if (item.id != venue.id) return item;

        return Venue(
          id: item.id,
          name: item.name,
          address: item.address,
          description: item.description,
          imageUrl: item.imageUrl,
          isActive: item.isActive,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }).toList();

      return true;
    } catch (e) {
      _locationErrorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
      return false;
    } finally {
      _isUpdatingLocation = false;
      notifyListeners();
    }
  }
}
