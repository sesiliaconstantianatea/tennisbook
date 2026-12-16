
class Venue {
  final String id;
  final String name;
  final String address;
  final String description;
  final String? imageUrl;
  final bool isActive;
  final double? latitude;
  final double? longitude;

  const Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.description,
    this.imageUrl,
    this.isActive = true,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates =>
      latitude != null && longitude != null;

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'].toString(),
      name: json['name'] as String,
      address: json['address'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'description': description,
      'image_url': imageUrl,
      'is_active': isActive,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
