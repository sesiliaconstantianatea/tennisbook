
class Payment {
  final String id;
  final String bookingId;
  final double amount;
  final String? paymentMethod;
  final String? paymentProofUrl;
  final String status;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime createdAt;

  const Payment({
    required this.id,
    required this.bookingId,
    required this.amount,
    this.paymentMethod,
    this.paymentProofUrl,
    required this.status,
    this.verifiedBy,
    this.verifiedAt,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'].toString(),
      bookingId: json['booking_id'].toString(),
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String?,
      paymentProofUrl: json['payment_proof_url'] as String?,
      status: json['status'] as String,
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at'] == null
          ? null
          : DateTime.parse(json['verified_at'].toString()),
      createdAt: DateTime.parse(json['created_at'].toString()),
    );
  }
}
