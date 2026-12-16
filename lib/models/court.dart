
class Court {
  final String id;
  final String venueId;
  final String name;
  final String description;
  final double pricePerHour;
  final String? imageUrl;
  final bool isActive;

  const Court({
    required this.id,
    required this.venueId,
    required this.name,
    required this.description,
    required this.pricePerHour,
    this.imageUrl,
    this.isActive = true,
  });

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      id: json['id'].toString(),
      venueId: json['venue_id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'venue_id': venueId,
      'name': name,
      'description': description,
      'price_per_hour': pricePerHour,
      'image_url': imageUrl,
      'is_active': isActive,
    };
  }
}
