
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/court.dart';
import '../../providers/auth_provider.dart';
import '../../providers/court_schedule_provider.dart';
import '../auth/login_screen.dart';
import 'booking_form_screen.dart';

class CourtScheduleScreen extends StatefulWidget {
  final Court court;

  const CourtScheduleScreen({
    super.key,
    required this.court,
  });

  @override
  State<CourtScheduleScreen> createState() =>
      _CourtScheduleScreenState();
}

class _CourtScheduleScreenState extends State<CourtScheduleScreen> {
  DateTime selectedDate = DateTime.now();
  String? selectedScheduleId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchedules();
    });
  }

  Future<void> _loadSchedules() async {
    setState(() {
      selectedScheduleId = null;
    });

    await context.read<CourtScheduleProvider>().fetchSchedules(
      courtId: widget.court.id,
      date: selectedDate,
    );
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 29),
      ),
    );

    if (pickedDate == null) return;

    setState(() {
      selectedDate = pickedDate;
      selectedScheduleId = null;
    });

    await _loadSchedules();
  }

  String _formatTime(String time) {
    return time.substring(0, 5);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _continueBooking() {
    if (selectedScheduleId == null) return;

    final authProvider = context.read<AuthProvider>();

    if (!authProvider.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu untuk memesan lapangan.',
          ),
        ),
      );

      return;
    }

    if (authProvider.isManager || authProvider.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun Manager dan Admin tidak dapat melakukan pemesanan.',
          ),
        ),
      );

      return;
    }

    if (authProvider.currentUserRole != 'customer') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hanya akun Customer yang dapat melakukan pemesanan.',
          ),
        ),
      );

      return;
    }

    final schedules =
        context.read<CourtScheduleProvider>().schedules;

    final selectedSchedule = schedules.firstWhere(
      (schedule) => schedule.id == selectedScheduleId,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFormScreen(
          court: widget.court,
          schedule: selectedSchedule,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    final canBook = !authProvider.isLoggedIn ||
        authProvider.currentUserRole == 'customer';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Jadwal Lapangan'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryDark,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sports_tennis,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jadwal Lapangan',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.court.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Rp ${widget.court.pricePerHour.toStringAsFixed(0)} / jam',
                          style: const TextStyle(
                            color: AppTheme.accentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Pilih Tanggal',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(_formatDate(selectedDate)),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pilih Jadwal Tersedia',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (selectedScheduleId != null)
                  const Icon(
                    Icons.check_circle,
                    color: AppTheme.successColor,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<CourtScheduleProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (provider.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_outlined,
                            size: 44,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat jadwal:\n${provider.errorMessage}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _loadSchedules,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (provider.schedules.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_busy_outlined,
                            size: 48,
                            color: AppTheme.secondaryColor,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Belum ada jadwal tersedia pada tanggal ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _loadSchedules,
                    child: GridView.builder(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: provider.schedules.length,
                      itemBuilder: (context, index) {
                        final schedule = provider.schedules[index];
                        final isSelected =
                            selectedScheduleId == schedule.id;

                        return Card(
                          margin: EdgeInsets.zero,
                          elevation: isSelected ? 2 : 0,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.secondaryColor.withValues(
                                      alpha: 0.5,
                                    ),
                              width: 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () {
                              setState(() {
                                selectedScheduleId = schedule.id;
                              });
                            },
                            child: Center(
                              child: Text(
                                '${_formatTime(schedule.startTime)} - '
                                '${_formatTime(schedule.endTime)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (!canBook)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'Akun Manager dan Admin hanya dapat melihat jadwal.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: selectedScheduleId == null || !canBook
                    ? null
                    : _continueBooking,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Lanjutkan Pemesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
