
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:tennisbook/core/theme/app_theme.dart';
import 'package:tennisbook/models/venue.dart';
import 'package:tennisbook/providers/auth_provider.dart';
import 'package:tennisbook/providers/venue_provider.dart';
import 'package:tennisbook/repositories/auth_repository.dart';
import 'package:tennisbook/repositories/venue_repository.dart';
import 'package:tennisbook/screens/customer/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  bool get isLoggedIn => false;

  @override
  String? get currentUserId => null;

  @override
  String get currentUserName => 'Pengguna Test';

  @override
  String get currentUserEmail => '-';

  @override
  Future<String?> getCurrentUserRole() async => null;

  @override
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
  }) async {}

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> logout() async {}
  @override
User? get currentUser => null;
}

class FakeVenueRepository implements VenueRepository {
  @override
  Future<List<Venue>> getVenues() async => [];

  @override
  Future<Venue?> getVenueById(String id) async => null;
}

void main() {
  testWidgets('TennisBook menampilkan halaman awal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              repository: FakeAuthRepository(),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => VenueProvider(
              repository: FakeVenueRepository(),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Ayo Main Tenis!'), findsOneWidget);
expect(find.text('Jelajahi Venue'), findsOneWidget);
  });
}
