
class Booking {
  final String id;
  final String customerId;
  final String courtId;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final int durationHours;
  final double totalPrice;
  final String status;
  final String? notes;
  final String? courtName;

  const Booking({
    required this.id,
    required this.customerId,
    required this.courtId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.totalPrice,
    required this.status,
    this.notes,
    this.courtName,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final court = json['courts'];

    return Booking(
      id: json['id'].toString(),
      customerId: json['customer_id'].toString(),
      courtId: json['court_id'].toString(),
      bookingDate: DateTime.parse(json['booking_date'] as String),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationHours: json['duration_hours'] as int,
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      courtName: court is Map ? court['name'] as String? : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'court_id': courtId,
      'booking_date': bookingDate.toIso8601String().split('T').first,
      'start_time': startTime,
      'end_time': endTime,
      'duration_hours': durationHours,
      'total_price': totalPrice,
      'status': status,
      'notes': notes,
      'court_name': courtName,
    };
  }
}
