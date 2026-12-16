
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/payment.dart';
import '../repositories/payment_repository.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentRepository _repository = PaymentRepository();

  Payment? payment;
  bool isLoading = false;
  bool isSubmitting = false;
  bool isVerifying = false;
  String? errorMessage;

  Future<void> fetchPayment(String bookingId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      payment = await _repository.getPaymentByBookingId(bookingId);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitPayment({
    required String bookingId,
    required String paymentMethod,
    required XFile proof,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      payment = await _repository.submitPaymentProof(
        bookingId: bookingId,
        paymentMethod: paymentMethod,
        proof: proof,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> verifyPayment({
    required String bookingId,
    required String status,
  }) async {
    isVerifying = true;
    errorMessage = null;
    notifyListeners();

    try {
      payment = await _repository.verifyPayment(
        bookingId: bookingId,
        status: status,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isVerifying = false;
      notifyListeners();
    }
  }

  Future<String?> getSignedProofUrl(String filePath) async {
    try {
      return await _repository.getSignedProofUrl(filePath);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
}
