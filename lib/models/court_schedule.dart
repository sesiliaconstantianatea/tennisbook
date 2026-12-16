class CourtSchedule {
  final String id;
  final String courtId;
  final DateTime scheduleDate;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  const CourtSchedule({
    required this.id,
    required this.courtId,
    required this.scheduleDate,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory CourtSchedule.fromJson(Map<String, dynamic> json) {
    return CourtSchedule(
      id: json['id'].toString(),
      courtId: json['court_id'].toString(),
      scheduleDate: DateTime.parse(
        json['schedule_date'] as String,
      ),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      isAvailable: json['is_available'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'court_id': courtId,
      'schedule_date': scheduleDate.toIso8601String().split('T').first,
      'start_time': startTime,
      'end_time': endTime,
      'is_available': isAvailable,
    };
  }
}