
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/venue.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().fetchAdminData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<AdminProvider>().fetchAdminData(),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading &&
              provider.users.isEmpty &&
              provider.venues.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.errorMessage != null &&
              provider.users.isEmpty &&
              provider.venues.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: AppTheme.errorColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: provider.fetchAdminData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.fetchAdminData,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                const Text(
                  'Ringkasan Sistem',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _summaryCard(
                      'Pengguna',
                      provider.users.length.toString(),
                      Icons.people_outline,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      'Manager',
                      provider.managers.length.toString(),
                      Icons.manage_accounts_outlined,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      'Venue',
                      provider.venues.length.toString(),
                      Icons.stadium_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _sectionHeader(
                  'Pengelolaan Pengguna',
                  Icons.people_alt_outlined,
                ),
                const SizedBox(height: 10),
                if (provider.users.isEmpty)
                  _emptyCard('Belum ada data pengguna.')
                else
                  ...provider.users.map(
                    (user) => _userCard(context, user, provider),
                  ),
                const SizedBox(height: 26),
                _sectionHeader(
                  'Pengelolaan Manager Venue',
                  Icons.assignment_ind_outlined,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: provider.managers.isEmpty ||
                            provider.venues.isEmpty ||
                            provider.isUpdating
                        ? null
                        : () => _showAssignDialog(context, provider),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Tetapkan Manager ke Venue'),
                  ),
                ),
                const SizedBox(height: 12),
                if (provider.assignments.isEmpty)
                  _emptyCard('Belum ada penugasan Manager.')
                else
                  ...provider.assignments.map(
                    (assignment) =>
                        _assignmentCard(context, assignment, provider),
                  ),
                if (provider.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      provider.errorMessage!,
                      style: const TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TennisBook Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Kelola pengguna dan penugasan venue.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 22),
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
    );
  }

  Widget _summaryCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 5,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 25,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 9),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userCard(
    BuildContext context,
    UserProfile user,
    AdminProvider provider,
  ) {
    final currentUserId =
        context.read<AuthProvider>().currentUserId;

    final isCurrentUser = user.id == currentUserId;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppTheme.secondaryColor.withValues(
                    alpha: 0.4,
                  ),
                  child: Text(
                    user.fullName.isEmpty
                        ? '?'
                        : user.fullName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName.isEmpty
                            ? 'Tanpa Nama'
                            : user.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.phone ?? 'Tidak ada nomor telepon',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Text(
                  'Role pengguna',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Spacer(),
                DropdownButton<String>(
                  value: user.role,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(14),
                  items: const [
                    DropdownMenuItem(
                      value: 'customer',
                      child: Text('Customer'),
                    ),
                    DropdownMenuItem(
                      value: 'manager',
                      child: Text('Manager'),
                    ),
                    DropdownMenuItem(
                      value: 'admin',
                      child: Text('Admin'),
                    ),
                  ],
                  onChanged: provider.isUpdating || isCurrentUser
                      ? null
                      : (role) async {
                          if (role == null || role == user.role) return;

                          final confirmed = await _confirm(
                            context,
                            'Ubah Role',
                            'Ubah role pengguna menjadi $role?',
                          );

                          if (!confirmed || !context.mounted) return;

                          final success =
                              await provider.updateUserRole(
                            userId: user.id,
                            role: role,
                          );

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Role berhasil diperbarui.'
                                    : provider.errorMessage ??
                                        'Gagal memperbarui role.',
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
            if (isCurrentUser)
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Akun yang sedang digunakan',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _assignmentCard(
    BuildContext context,
    Map<String, dynamic> assignment,
    AdminProvider provider,
  ) {
    final venueId = assignment['venue_id'].toString();
    final managerId = assignment['manager_id'].toString();

    final Venue? venue = provider.venues
        .where((item) => item.id == venueId)
        .firstOrNull;

    final UserProfile? manager = provider.users
        .where((item) => item.id == managerId)
        .firstOrNull;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 5,
        ),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppTheme.secondaryColor.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.stadium_outlined,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          venue?.name ?? 'Venue tidak ditemukan',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          'Manager: ${manager?.fullName ?? 'Pengguna tidak ditemukan'}',
        ),
        trailing: IconButton(
          tooltip: 'Hapus penugasan',
          icon: const Icon(
            Icons.delete_outline,
            color: AppTheme.errorColor,
          ),
          onPressed: provider.isUpdating
              ? null
              : () async {
                  final confirmed = await _confirm(
                    context,
                    'Hapus Penugasan',
                    'Hapus Manager dari venue ini?',
                  );

                  if (!confirmed || !context.mounted) return;

                  final success =
                      await provider.removeVenueManager(
                    venueId: venueId,
                    managerId: managerId,
                  );

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Penugasan berhasil dihapus.'
                            : provider.errorMessage ??
                                'Gagal menghapus penugasan.',
                      ),
                    ),
                  );
                },
        ),
      ),
    );
  }

  Future<void> _showAssignDialog(
    BuildContext context,
    AdminProvider provider,
  ) async {
    String? selectedVenueId;
    String? selectedManagerId;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Tetapkan Manager',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedVenueId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Venue',
                      prefixIcon: Icon(Icons.stadium_outlined),
                    ),
                    items: provider.venues.map((venue) {
                      return DropdownMenuItem(
                        value: venue.id,
                        child: Text(
                          venue.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedVenueId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedManagerId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Manager',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: provider.managers.map((manager) {
                      return DropdownMenuItem(
                        value: manager.id,
                        child: Text(
                          manager.fullName.isEmpty
                              ? 'Tanpa Nama'
                              : manager.fullName,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedManagerId = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton.icon(
                  onPressed: provider.isUpdating
                      ? null
                      : () async {
                          if (selectedVenueId == null ||
                              selectedManagerId == null) {
                            return;
                          }

                          Navigator.pop(dialogContext);

                          final success =
                              await provider.assignVenueManager(
                            venueId: selectedVenueId!,
                            managerId: selectedManagerId!,
                          );

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Manager berhasil ditetapkan.'
                                    : provider.errorMessage ??
                                        'Gagal menetapkan Manager.',
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String message,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Ya'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
