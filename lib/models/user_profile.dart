
class UserProfile {
  final String id;
  final String fullName;
  final String? phone;
  final String role;

  const UserProfile({
    required this.id,
    required this.fullName,
    this.phone,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'].toString(),
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'customer',
    );
  }
}
