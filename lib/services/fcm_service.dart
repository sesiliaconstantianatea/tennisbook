
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FcmService {
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  SupabaseClient get _supabase => Supabase.instance.client;

  StreamSubscription<String>? _registrationSubscription;
  StreamSubscription<String>? _unregistrationSubscription;

  String? _installationId;

  Future<void> registerToken(String userId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await _registrationSubscription?.cancel();
    await _unregistrationSubscription?.cancel();

    _registrationSubscription = _messaging.onRegistered.listen(
      (installationId) async {
        _installationId = installationId;

        await _supabase.from('device_tokens').upsert({
          'user_id': userId,
          'token': installationId,
          'platform': 'android',
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }, onConflict: 'token');
      },
    );

    _unregistrationSubscription = _messaging.onUnregistered.listen(
      (installationId) async {
        await _supabase
            .from('device_tokens')
            .delete()
            .eq('user_id', userId)
            .eq('token', installationId);

        _installationId = null;
      },
    );

    await _messaging.register();
  }

  Future<void> unregisterToken(String userId) async {
    await _registrationSubscription?.cancel();
    await _unregistrationSubscription?.cancel();

    _registrationSubscription = null;
    _unregistrationSubscription = null;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    final installationId = _installationId;

    if (installationId != null) {
      await _supabase
          .from('device_tokens')
          .delete()
          .eq('user_id', userId)
          .eq('token', installationId);
    }

    await _messaging.unregister();
    _installationId = null;
  }
}
