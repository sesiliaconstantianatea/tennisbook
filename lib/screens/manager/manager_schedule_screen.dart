
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/court.dart';
import '../../providers/court_schedule_provider.dart';

class ManagerScheduleScreen extends StatefulWidget {
  final Court court;

  const ManagerScheduleScreen({
    super.key,
    required this.court,
  });

  @override
  State<ManagerScheduleScreen> createState() =>
      _ManagerScheduleScreenState();
}

class _ManagerScheduleScreenState
    extends State<ManagerScheduleScreen> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadSchedules();
      }
    });
  }

  Future<void> _loadSchedules() async {
    await context.read<CourtScheduleProvider>()
        .fetchSchedulesForManagement(
          courtId: widget.court.id,
          date: _selectedDate,
        );
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.primaryColor,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = DateUtils.dateOnly(selected);
    });

    await _loadSchedules();
  }

  Future<void> _generateSchedules() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Buat Jadwal 30 Hari',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        content: Text(
          'Buat jadwal untuk ${widget.court.name} mulai '
          '${_formatDate(_selectedDate)} selama 30 hari. '
          'Jadwal yang sudah ada tidak akan dibuat ulang.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.add),
            label: const Text('Buat Jadwal'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<CourtScheduleProvider>();

    final success = await provider.generateSchedules(
      courtId: widget.court.id,
      startDate: _selectedDate,
      days: 30,
    );

    if (!mounted) return;

    if (success) {
      await _loadSchedules();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Proses pembuatan jadwal berhasil.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal membuat jadwal.',
          ),
        ),
      );
    }
  }

  Future<void> _changeAvailability({
    required String scheduleId,
    required bool isAvailable,
  }) async {
    final provider = context.read<CourtScheduleProvider>();

    final success = await provider.updateScheduleAvailability(
      courtId: widget.court.id,
      date: _selectedDate,
      scheduleId: scheduleId,
      isAvailable: isAvailable,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? isAvailable
                  ? 'Slot berhasil dibuka.'
                  : 'Slot berhasil ditutup.'
              : provider.errorMessage ??
                  'Gagal mengubah ketersediaan slot.',
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day-$month-${date.year}';
  }

  String _formatTime(String time) {
    return time.length >= 5 ? time.substring(0, 5) : time;
  }

  Widget _buildSummaryCard({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(dynamic schedule, CourtScheduleProvider provider) {
    final isAvailable = schedule.isAvailable;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: isAvailable
                    ? AppTheme.successColor.withValues(alpha: 0.10)
                    : Colors.grey.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isAvailable ? Icons.access_time : Icons.event_busy,
                color: isAvailable
                    ? AppTheme.successColor
                    : Colors.grey,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_formatTime(schedule.startTime)} - '
                    '${_formatTime(schedule.endTime)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isAvailable
                        ? 'Tersedia'
                        : 'Tidak tersedia (ditutup atau dipesan)',
                    style: TextStyle(
                      fontSize: 11,
                      color: isAvailable
                          ? AppTheme.successColor
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isAvailable,
              activeThumbColor: AppTheme.primaryColor,
              onChanged: provider.isUpdatingAvailability
                  ? null
                  : (value) => _changeAvailability(
                        scheduleId: schedule.id,
                        isAvailable: value,
                      ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourtScheduleProvider>();

    final availableCount = provider.schedules
        .where((schedule) => schedule.isAvailable)
        .length;

    final unavailableCount =
        provider.schedules.length - availableCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Jadwal'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSchedules,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.calendar_month,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Manajemen Jadwal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.court.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Rp ${widget.court.pricePerHour.toStringAsFixed(0)} / jam',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _selectDate,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        'Tanggal: ${_formatDate(_selectedDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: provider.isGenerating
                          ? null
                          : _generateSchedules,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: AppTheme.primaryDark,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: provider.isGenerating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primaryDark,
                              ),
                            )
                          : const Icon(Icons.add),
                      label: const Text(
                        'Buat Jadwal 30 Hari',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Jadwal ${_formatDate(_selectedDate)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.errorMessage != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 40,
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      TextButton.icon(
                        onPressed: _loadSchedules,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (provider.schedules.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_note,
                        size: 48,
                        color: AppTheme.textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada jadwal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Gunakan tombol Buat Jadwal 30 Hari untuk membuat jadwal lapangan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  _buildSummaryCard(
                    label: 'Total Slot',
                    count: provider.schedules.length,
                    icon: Icons.grid_view,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 10),
                  _buildSummaryCard(
                    label: 'Tersedia',
                    count: availableCount,
                    icon: Icons.check_circle_outline,
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(width: 10),
                  _buildSummaryCard(
                    label: 'Tidak Tersedia',
                    count: unavailableCount,
                    icon: Icons.event_busy,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ...provider.schedules.map(
                (schedule) => _buildScheduleCard(schedule, provider),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
