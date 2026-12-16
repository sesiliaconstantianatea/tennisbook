
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/venue.dart';
import '../../providers/auth_provider.dart';
import '../../providers/manager_provider.dart';
import 'manager_court_screen.dart';
import 'manager_booking_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  State<ManagerDashboardScreen> createState() =>
      _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState
    extends State<ManagerDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final managerId = context.read<AuthProvider>().currentUserId;

      if (managerId != null) {
        context.read<ManagerProvider>().fetchManagedVenues(managerId);
      }
    });
  }

  Future<void> _saveVenueLocation(
    ManagerProvider provider,
    Venue venue,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ambil Lokasi GPS'),
        content: Text(
          'Pastikan kamu sedang berada di lokasi ${venue.name} '
          'sebelum mengambil koordinat GPS.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ambil Lokasi'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await provider.updateVenueLocation(venue);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Lokasi ${venue.name} berhasil disimpan.'
              : provider.locationErrorMessage ??
                  'Gagal menyimpan lokasi.',
        ),
      ),
    );
  }

  Widget _buildShortcut({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.secondaryColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryColor,
            size: 25,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppTheme.primaryColor,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildVenueCard(
    Venue venue,
    ManagerProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ManagerCourtScreen(venue: venue),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.sports_tennis,
                      color: AppTheme.primaryColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          venue.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          venue.address,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Ketuk untuk mengelola lapangan',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppTheme.primaryColor,
                  ),
                ],
              ),
            ),
            const Divider(height: 26),
            Row(
              children: [
                Icon(
                  venue.hasCoordinates
                      ? Icons.location_on
                      : Icons.location_off_outlined,
                  color: venue.hasCoordinates
                      ? AppTheme.successColor
                      : AppTheme.warningColor,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    venue.hasCoordinates
                        ? 'Koordinat GPS tersimpan'
                        : 'Lokasi GPS belum diatur',
                    style: TextStyle(
                      fontSize: 12,
                      color: venue.hasCoordinates
                          ? AppTheme.successColor
                          : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (venue.hasCoordinates) ...[
              const SizedBox(height: 7),
              Text(
                '${venue.latitude!.toStringAsFixed(6)}, '
                '${venue.longitude!.toStringAsFixed(6)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: provider.isUpdatingLocation
                    ? null
                    : () => _saveVenueLocation(provider, venue),
                icon: provider.isUpdatingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  provider.isUpdatingLocation
                      ? 'Mengambil Lokasi...'
                      : venue.hasCoordinates
                          ? 'Perbarui Lokasi GPS'
                          : 'Ambil Lokasi GPS',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManagerProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manager Dashboard'),
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        onRefresh: () async {
          final managerId = auth.currentUserId;

          if (managerId != null) {
            await provider.fetchManagedVenues(managerId);
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.dashboard_customize_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Selamat Datang, Manager!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    auth.currentUserName,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Kelola venue dan lapangan tenis yang menjadi '
                    'tanggung jawabmu.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Menu Pengelolaan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildShortcut(
              icon: Icons.event_note_outlined,
              title: 'Kelola Booking',
              subtitle: 'Lihat, setujui, atau tolak permintaan booking.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManagerBookingScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Venue yang Dikelola',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.errorMessage != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 38,
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () {
                          final managerId = auth.currentUserId;

                          if (managerId != null) {
                            provider.fetchManagedVenues(managerId);
                          }
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (provider.venues.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.storefront_outlined,
                        size: 42,
                        color: AppTheme.textSecondary,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum Ada Venue',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Belum ada venue yang terhubung dengan akun ini.',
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
              ...provider.venues.map(
                (venue) => _buildVenueCard(venue, provider),
              ),
          ],
        ),
      ),
    );
  }
}
