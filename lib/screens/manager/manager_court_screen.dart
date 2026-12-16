
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/court.dart';
import '../../models/venue.dart';
import '../../providers/court_provider.dart';
import 'manager_schedule_screen.dart';

class ManagerCourtScreen extends StatefulWidget {
  final Venue venue;

  const ManagerCourtScreen({
    super.key,
    required this.venue,
  });

  @override
  State<ManagerCourtScreen> createState() =>
      _ManagerCourtScreenState();
}

class _ManagerCourtScreenState extends State<ManagerCourtScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context
          .read<CourtProvider>()
          .fetchCourtsForManagement(widget.venue.id);
    });
  }

  Future<void> _showCourtForm({Court? court}) async {
    final nameController =
        TextEditingController(text: court?.name ?? '');
    final descriptionController =
        TextEditingController(text: court?.description ?? '');
    final priceController = TextEditingController(
      text: court == null
          ? ''
          : court.pricePerHour.toStringAsFixed(0),
    );

    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            court == null ? 'Tambah Lapangan' : 'Edit Lapangan',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lapangan',
                      prefixIcon: Icon(Icons.sports_tennis),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama lapangan wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      prefixIcon: Icon(Icons.description_outlined),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Harga per Jam (Rp)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: (value) {
                      final price = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );

                      if (price == null || price <= 0) {
                        return 'Masukkan harga yang valid.';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton.icon(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final provider = context.read<CourtProvider>();
                final price = double.parse(
                  priceController.text.trim().replaceAll(',', '.'),
                );

                final success = court == null
                    ? await provider.createCourt(
                        venueId: widget.venue.id,
                        name: nameController.text.trim(),
                        description: descriptionController.text.trim(),
                        pricePerHour: price,
                      )
                    : await provider.updateCourt(
                        courtId: court.id,
                        venueId: widget.venue.id,
                        name: nameController.text.trim(),
                        description: descriptionController.text.trim(),
                        pricePerHour: price,
                      );

                if (!mounted || !dialogContext.mounted) return;

                if (success) {
                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        court == null
                            ? 'Lapangan berhasil ditambahkan.'
                            : 'Lapangan berhasil diperbarui.',
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        provider.errorMessage ?? 'Operasi gagal.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
  }

  Future<void> _deactivateCourt(Court court) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Nonaktifkan Lapangan'),
        content: Text(
          'Apakah lapangan ${court.name} ingin dinonaktifkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await context.read<CourtProvider>().deactivateCourt(
          courtId: court.id,
          venueId: widget.venue.id,
        );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Lapangan berhasil dinonaktifkan.'
              : 'Gagal menonaktifkan lapangan.',
        ),
      ),
    );
  }

  Future<void> _activateCourt(Court court) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Aktifkan Kembali Lapangan'),
        content: Text(
          'Apakah lapangan ${court.name} ingin diaktifkan kembali?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Aktifkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await context.read<CourtProvider>().activateCourt(
          courtId: court.id,
          venueId: widget.venue.id,
        );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Lapangan berhasil diaktifkan kembali.'
              : 'Gagal mengaktifkan kembali lapangan.',
        ),
      ),
    );
  }

  void _openSchedule(Court court) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManagerScheduleScreen(court: court),
      ),
    );
  }

  Widget _buildCourtCard(Court court) {
    final isActive = court.isActive;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppTheme.secondaryColor.withValues(alpha: 0.35)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    Icons.sports_tennis,
                    size: 27,
                    color: isActive
                        ? AppTheme.primaryColor
                        : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        court.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.successColor.withValues(alpha: 0.10)
                              : Colors.grey.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isActive ? 'Aktif' : 'Nonaktif',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isActive
                                ? AppTheme.successColor
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Pilihan lapangan',
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppTheme.textSecondary,
                  ),
                  onSelected: (value) {
                    if (value == 'schedule') {
                      _openSchedule(court);
                    } else if (value == 'edit') {
                      _showCourtForm(court: court);
                    } else if (value == 'deactivate') {
                      _deactivateCourt(court);
                    } else if (value == 'activate') {
                      _activateCourt(court);
                    }
                  },
                  itemBuilder: (context) => [
                    if (isActive)
                      const PopupMenuItem(
                        value: 'schedule',
                        child: ListTile(
                          leading: Icon(Icons.calendar_month_outlined),
                          title: Text('Kelola Jadwal'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit Lapangan'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    if (isActive)
                      const PopupMenuItem(
                        value: 'deactivate',
                        child: ListTile(
                          leading: Icon(Icons.block_outlined),
                          title: Text('Nonaktifkan'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    if (!isActive)
                      const PopupMenuItem(
                        value: 'activate',
                        child: ListTile(
                          leading: Icon(Icons.check_circle_outline),
                          title: Text('Aktifkan Kembali'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (court.description.isNotEmpty) ...[
              Text(
                court.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
            ],
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  size: 19,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Rp ${court.pricePerHour.toStringAsFixed(0)} / jam',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (isActive)
                  TextButton.icon(
                    onPressed: () => _openSchedule(court),
                    icon: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Jadwal'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourtProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Lapangan'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCourtForm(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Lapangan'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchCourtsForManagement(
          widget.venue.id,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryDark,
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.sports_tennis,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Manajemen Lapangan',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.venue.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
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
              'Daftar Lapangan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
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
                        onPressed: () {
                          provider.fetchCourtsForManagement(
                            widget.venue.id,
                          );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (provider.courts.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.sports_tennis,
                        size: 48,
                        color: AppTheme.textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada lapangan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tambahkan lapangan untuk venue ini menggunakan tombol di bawah.',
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
            else
              ...provider.courts.map(_buildCourtCard),
          ],
        ),
      ),
    );
  }
}
