
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';

class BookingDetailScreen extends StatefulWidget {
  final Booking booking;

  const BookingDetailScreen({
    super.key,
    required this.booking,
  });

  @override
  State<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Booking _booking;

  final ImagePicker _imagePicker = ImagePicker();

  XFile? _proof;
  String _paymentMethod = 'Transfer Bank';

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PaymentProvider>().fetchPayment(_booking.id);
      }
    });
  }

  String _formatPrice(double price) {
    return 'Rp ${price.toStringAsFixed(0)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Menunggu Persetujuan';
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.errorColor;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return AppTheme.textSecondary;
      default:
        return AppTheme.warningColor;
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
        return 'Pembayaran Ditolak';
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

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 21),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Future<void> _pickProof(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 75,
      );

      if (!mounted || file == null) return;

      setState(() {
        _proof = file;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  Future<void> _submitPayment() async {
    if (_proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih foto bukti pembayaran terlebih dahulu.'),
        ),
      );
      return;
    }

    final provider = context.read<PaymentProvider>();

    final success = await provider.submitPayment(
      bookingId: _booking.id,
      paymentMethod: _paymentMethod,
      proof: _proof!,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _proof = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bukti pembayaran berhasil dikirim.'),
          backgroundColor: AppTheme.successColor,
        ),
      );

      await provider.fetchPayment(_booking.id);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal mengirim pembayaran.',
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _cancelBooking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Pemesanan?'),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan pemesanan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<BookingProvider>();
    final updatedBooking = await provider.cancelBooking(_booking.id);

    if (!mounted) return;

    if (updatedBooking != null) {
      setState(() {
        _booking = updatedBooking;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pemesanan berhasil dibatalkan.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal membatalkan pemesanan.',
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Widget _buildPaymentSection() {
    final provider = context.watch<PaymentProvider>();
    final payment = provider.payment;

    if (provider.isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (provider.errorMessage != null && payment == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                color: AppTheme.errorColor,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => provider.fetchPayment(_booking.id),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_booking.status.toLowerCase() != 'approved') {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'Pembayaran dapat dilakukan setelah pemesanan '
            'disetujui oleh pengelola.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      );
    }

    if (payment == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'Data pembayaran belum tersedia. Silakan muat ulang '
            'halaman atau hubungi pengelola.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      );
    }

    final canSubmit =
        payment.status == 'unpaid' || payment.status == 'rejected';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailItem(
              'Jumlah Pembayaran',
              _formatPrice(payment.amount),
            ),
            const Divider(),
            _detailItem(
              'Status Pembayaran',
              _paymentStatusLabel(payment.status),
            ),
            const SizedBox(height: 8),
            _statusBadge(
              _paymentStatusLabel(payment.status),
              _paymentStatusColor(payment.status),
            ),
            if (payment.status == 'awaiting_verification') ...[
              const SizedBox(height: 14),
              const Text(
                'Bukti pembayaran sudah dikirim dan sedang diperiksa '
                'oleh pengelola.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            if (payment.status == 'paid') ...[
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.successColor,
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pembayaran telah berhasil diverifikasi.',
                      style: TextStyle(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (canSubmit) ...[
              const Divider(height: 30),
              Text(
                payment.status == 'rejected'
                    ? 'Kirim Ulang Bukti Pembayaran'
                    : 'Kirim Bukti Pembayaran',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Metode Pembayaran',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Transfer Bank',
                    child: Text('Transfer Bank'),
                  ),
                  DropdownMenuItem(
                    value: 'Tunai',
                    child: Text('Tunai'),
                  ),
                ],
                onChanged: provider.isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _paymentMethod = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: provider.isSubmitting
                      ? null
                      : () => _pickProof(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Pilih dari Galeri'),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: provider.isSubmitting
                      ? null
                      : () => _pickProof(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Ambil Foto Kamera'),
                ),
              ),
              if (_proof != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.creamColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.image_outlined,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _proof!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : () => setState(() => _proof = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed:
                      provider.isSubmitting ? null : _submitPayment,
                  icon: provider.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.upload_file),
                  label: Text(
                    provider.isSubmitting
                        ? 'Mengirim...'
                        : 'Kirim Bukti Pembayaran',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_booking.status);
    final isCancelling =
        context.watch<BookingProvider>().isCancelling;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemesanan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 26,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.sports_tennis,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Status Pemesanan',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      _statusLabel(_booking.status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(
            'Informasi Pemesanan',
            Icons.receipt_long_outlined,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Column(
                children: [
                  _detailItem('ID Pemesanan', _booking.id),
                  const Divider(),
                  _detailItem(
                    'Tanggal',
                    _formatDate(_booking.bookingDate),
                  ),
                  const Divider(),
                  _detailItem(
                    'Waktu Mulai',
                    _booking.startTime.substring(0, 5),
                  ),
                  const Divider(),
                  _detailItem(
                    'Waktu Selesai',
                    _booking.endTime.substring(0, 5),
                  ),
                  const Divider(),
                  _detailItem(
                    'Durasi',
                    '${_booking.durationHours} jam',
                  ),
                  const Divider(),
                  _detailItem(
                    'Total Harga',
                    _formatPrice(_booking.totalPrice),
                  ),
                  if (_booking.notes != null &&
                      _booking.notes!.isNotEmpty) ...[
                    const Divider(),
                    _detailItem('Catatan', _booking.notes!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(
            'Informasi Pembayaran',
            Icons.account_balance_wallet_outlined,
          ),
          _buildPaymentSection(),
          if (_booking.status.toLowerCase() == 'pending') ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: isCancelling ? null : _cancelBooking,
                icon: isCancelling
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cancel_outlined),
                label: Text(
                  isCancelling
                      ? 'Membatalkan...'
                      : 'Batalkan Pemesanan',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
