
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/services/supabase_service.dart';

class AuthRepository {
  final SupabaseClient _client = SupabaseService.client;

  User? get currentUser => _client.auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  String? get currentUserId => currentUser?.id;

  String get currentUserEmail => currentUser?.email ?? '-';

  String get currentUserName {
    final metadata = currentUser?.userMetadata;
    final name = metadata?['full_name'];

    if (name is String && name.isNotEmpty) {
      return name;
    }

    return 'Pengguna TennisBook';
  }

  Future<String?> getCurrentUserRole() async {
    final user = currentUser;

    if (user == null) return null;

    final response = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    return response?['role'] as String?;
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
      },
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }
}
