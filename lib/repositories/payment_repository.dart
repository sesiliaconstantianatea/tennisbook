
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/payment.dart';

class PaymentRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String _bucketName = 'payment-proofs';

  Future<Payment?> getPaymentByBookingId(String bookingId) async {
    final response = await _supabase
        .from('payments')
        .select()
        .eq('booking_id', bookingId)
        .maybeSingle();

    if (response == null) return null;

    return Payment.fromJson(response);
  }

  Future<Payment> submitPaymentProof({
    required String bookingId,
    required String paymentMethod,
    required XFile proof,
  }) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('Pengguna belum login.');
    }

    final extension = proof.name.contains('.')
        ? proof.name.split('.').last.toLowerCase()
        : 'jpg';

    final filePath =
        '$bookingId/${DateTime.now().microsecondsSinceEpoch}.$extension';

    final bytes = await proof.readAsBytes();

    await _supabase.storage.from(_bucketName).uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            contentType: proof.mimeType ?? 'image/jpeg',
            upsert: false,
          ),
        );

    await _supabase.rpc(
      'submit_booking_payment',
      params: {
        'p_booking_id': bookingId,
        'p_payment_method': paymentMethod,
        'p_payment_proof_url': filePath,
      },
    );

    final payment = await getPaymentByBookingId(bookingId);

    if (payment == null) {
      throw Exception('Data pembayaran tidak ditemukan.');
    }

    return payment;
  }

  Future<Payment> verifyPayment({
    required String bookingId,
    required String status,
  }) async {
    if (status != 'paid' && status != 'rejected') {
      throw Exception('Status verifikasi tidak valid.');
    }

    await _supabase.rpc(
      'verify_booking_payment',
      params: {
        'p_booking_id': bookingId,
        'p_status': status,
      },
    );

    final payment = await getPaymentByBookingId(bookingId);

    if (payment == null) {
      throw Exception('Data pembayaran tidak ditemukan.');
    }

    return payment;
  }

  Future<String> getSignedProofUrl(String filePath) async {
    return _supabase.storage
        .from(_bucketName)
        .createSignedUrl(filePath, 3600);
  }
}
