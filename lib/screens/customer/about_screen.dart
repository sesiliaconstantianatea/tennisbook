import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<Map<String, String>> teamMembers = [
    {
      'name': 'Jamilatul Amalia',
      'nim': '2415051107',
      'role': 'Admin Module',
    },
    {
      'name': 'Sesilia Constantiana Tea',
      'nim': '2415051112',
      'role': 'Backend & Integration',
    },
    {
      'name': 'Putu Tasya Putri Ayuni',
      'nim': '2415051031',
      'role': 'Manager Module',
    },
    {
      'name': 'Putri Ari Laksmi',
      'nim': '2415051091',
      'role': 'Customer Module',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang TennisBook'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(28),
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
            child: const Column(
              children: [
                Icon(
                  Icons.sports_tennis,
                  color: Colors.white,
                  size: 58,
                ),
                SizedBox(height: 14),
                Text(
                  'TennisBook',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Aplikasi Pemesanan Lapangan Tenis',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Versi 1.0.0+1',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'TennisBook merupakan aplikasi pemesanan '
            'lapangan tenis yang membantu pengguna melihat '
            'informasi venue, memilih jadwal, melakukan booking, '
            'dan memantau status pembayaran secara digital.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Tim Pengembang',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...teamMembers.map(
            (member) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor:
                      AppTheme.secondaryColor.withValues(alpha: 0.3),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(
                  member['name']!,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    'NIM: ${member['nim']!}\n${member['role']!}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
                isThreeLine: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Pemrograman Mobile • Universitas Pendidikan Ganesha',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}