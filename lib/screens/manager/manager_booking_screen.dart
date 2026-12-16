
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../providers/manager_provider.dart';
import '../../providers/payment_provider.dart';

class ManagerBookingScreen extends StatefulWidget {
  const ManagerBookingScreen({super.key});

  @override
  State<ManagerBookingScreen> createState() =>
      _ManagerBookingScreenState();
}

class _ManagerBookingScreenState extends State<ManagerBookingScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookings();
    });
  }

  Future<void> _loadBookings() async {
    final managerId = context.read<AuthProvider>().currentUserId;

    if (managerId != null) {
      await context
          .read<ManagerProvider>()
          .fetchManagedBookings(managerId);
    }
  }

  Future<void> _updateStatus(
    Booking booking,
    String status,
  ) async {
    final action = status == 'approved' ? 'menyetujui' : 'menolak';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Konfirmasi Booking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah kamu yakin ingin $action booking ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Lanjutkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final managerId = context.read<AuthProvider>().currentUserId;
    if (managerId == null) return;

    final success = await context
        .read<ManagerProvider>()
        .updateBookingStatus(
          bookingId: booking.id,
          status: status,
          managerId: managerId,
        );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Booking berhasil ${status == 'approved' ? 'disetujui' : 'ditolak'}.'
              : 'Gagal memperbarui booking.',
        ),
      ),
    );

    if (success) {
      await _loadBookings();
    }
  }

  Future<void> _reviewPayment(Booking booking) async {
    final paymentProvider = context.read<PaymentProvider>();

    await paymentProvider.fetchPayment(booking.id);

    if (!mounted) return;

    final payment = paymentProvider.payment;

    if (payment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            paymentProvider.errorMessage ??
                'Data pembayaran tidak ditemukan.',
          ),
        ),
      );
      return;
    }

    String? proofUrl;

    if (payment.paymentProofUrl != null &&
        payment.paymentProofUrl!.isNotEmpty) {
      proofUrl = await paymentProvider.getSignedProofUrl(
        payment.paymentProofUrl!,
      );
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Verifikasi Pembayaran',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 360,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _paymentInfoRow(
                      'Lapangan',
                      booking.courtName ?? 'Lapangan',
                    ),
                    _paymentInfoRow(
                      'Tanggal',
                      _formatDate(booking.bookingDate),
                    ),
                    _paymentInfoRow(
                      'Jumlah',
                      'Rp ${payment.amount.toStringAsFixed(0)}',
                    ),
                    _paymentInfoRow(
                      'Metode',
                      payment.paymentMethod ?? '-',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Status Pembayaran',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _paymentStatusColor(payment.status)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _paymentStatusLabel(payment.status),
                        style: TextStyle(
                          color: _paymentStatusColor(payment.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Bukti Pembayaran',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (proofUrl != null)
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 320,
                            height: 200,
                            color: AppTheme.backgroundColor,
                            child: Image.network(
                              proofUrl,
                              fit: BoxFit.contain,
                              loadingBuilder: (
                                context,
                                child,
                                progress,
                              ) {
                                if (progress == null) return child;

                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: AppTheme.primaryColor,
                                  ),
                                );
                              },
                              errorBuilder: (
                                context,
                                error,
                                stackTrace,
                              ) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text(
                                      'Gagal memuat bukti pembayaran.',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Bukti pembayaran belum tersedia atau gagal dimuat.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            if (payment.status == 'awaiting_verification') ...[
              TextButton(
                onPressed: () async {
                  final success =
                      await paymentProvider.verifyPayment(
                    bookingId: booking.id,
                    status: 'rejected',
                  );

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Pembayaran berhasil ditolak.'
                            : paymentProvider.errorMessage ??
                                'Gagal menolak pembayaran.',
                      ),
                    ),
                  );

                  if (success) {
                    await _loadBookings();
                  }
                },
                child: const Text(
                  'Tolak',
                  style: TextStyle(color: AppTheme.errorColor),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final success =
                      await paymentProvider.verifyPayment(
                    bookingId: booking.id,
                    status: 'paid',
                  );

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Pembayaran berhasil diverifikasi.'
                            : paymentProvider.errorMessage ??
                                'Gagal memverifikasi pembayaran.',
                      ),
                    ),
                  );

                  if (success) {
                    await _loadBookings();
                  }
                },
                child: const Text('Terima'),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _paymentInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(String time) {
    return time.substring(0, 5);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.errorColor;
      case 'cancelled':
        return AppTheme.textSecondary;
      case 'completed':
        return Colors.blue;
      default:
        return AppTheme.warningColor;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'cancelled':
        return 'Dibatalkan';
      case 'completed':
        return 'Selesai';
      default:
        return 'Menunggu Persetujuan';
    }
  }

  String _paymentStatusLabel(String status) {
    switch (status) {
      case 'unpaid':
        return 'Belum Dibayar';
      case 'awaiting_verification':
        return 'Menunggu Verifikasi';
      case 'paid':
        return 'Sudah Dibayar';
      case 'rejected':
        return 'Ditolak';
      default:
        return status;
    }
  }

  Color _paymentStatusColor(String status) {
    switch (status) {
      case 'paid':
        return AppTheme.successColor;
      case 'awaiting_verification':
        return AppTheme.warningColor;
      case 'rejected':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(Booking booking) {
    final status = booking.status.toLowerCase();
    final provider = context.watch<ManagerProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.secondaryColor.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.sports_tennis,
                    color: AppTheme.primaryColor,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    booking.courtName ?? 'Lapangan',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),
            const Divider(height: 1, color: AppTheme.creamColor),
            const SizedBox(height: 14),
            _bookingInfo(
              Icons.calendar_today_outlined,
              'Tanggal',
              _formatDate(booking.bookingDate),
            ),
            _bookingInfo(
              Icons.access_time,
              'Waktu',
              '${_formatTime(booking.startTime)} - '
                  '${_formatTime(booking.endTime)}',
            ),
            _bookingInfo(
              Icons.timelapse,
              'Durasi',
              '${booking.durationHours} jam',
            ),
            _bookingInfo(
              Icons.payments_outlined,
              'Total Harga',
              'Rp ${booking.totalPrice.toStringAsFixed(0)}',
            ),
            if (booking.notes != null &&
                booking.notes!.trim().isNotEmpty)
              _bookingInfo(
                Icons.notes,
                'Catatan',
                booking.notes!,
              ),
            if (status == 'pending') ...[
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: provider.isUpdatingBooking
                          ? null
                          : () => _updateStatus(booking, 'approved'),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Setujui'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: provider.isUpdatingBooking
                          ? null
                          : () => _updateStatus(booking, 'rejected'),
                      icon: const Icon(Icons.close),
                      label: const Text('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        side: const BorderSide(
                          color: AppTheme.errorColor,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (status == 'approved') ...[
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _reviewPayment(booking),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Periksa Pembayaran'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bookingInfo(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 75,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      children: [
        const SizedBox(height: 115),
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.09),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.event_busy_outlined,
            size: 43,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Belum Ada Booking',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Booking dari customer akan muncul di halaman ini.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.cloud_off_outlined,
          size: 52,
          color: AppTheme.errorColor,
        ),
        const SizedBox(height: 15),
        const Text(
          'Gagal Memuat Booking',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: ElevatedButton.icon(
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManagerProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Kelola Booking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        onRefresh: _loadBookings,
        child: provider.isLoadingBookings
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                ),
              )
            : provider.bookingErrorMessage != null
                ? _buildErrorState(provider.bookingErrorMessage!)
                : provider.bookings.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                        itemCount: provider.bookings.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: _buildSectionTitle(
                                'Daftar Booking',
                                'Kelola permintaan dan pembayaran customer.',
                              ),
                            );
                          }

                          return _buildBookingCard(
                            provider.bookings[index - 1],
                          );
                        },
                      ),
      ),
    );
  }
}
