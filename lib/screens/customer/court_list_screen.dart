
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/venue.dart';
import '../../providers/court_provider.dart';
import 'court_schedule_screen.dart';

class CourtListScreen extends StatefulWidget {
  final Venue venue;

  const CourtListScreen({
    super.key,
    required this.venue,
  });

  @override
  State<CourtListScreen> createState() => _CourtListScreenState();
}

class _CourtListScreenState extends State<CourtListScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourtProvider>().fetchCourts(widget.venue.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final courtProvider = context.watch<CourtProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Lapangan'),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            courtProvider.fetchCourts(widget.venue.id),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.venue.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            if (courtProvider.isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (courtProvider.errorMessage != null)
              Center(
                child: Column(
                  children: [
                    Text(courtProvider.errorMessage!),
                    TextButton(
                      onPressed: () =>
                          courtProvider.fetchCourts(widget.venue.id),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            else if (courtProvider.courts.isEmpty)
              const Center(
                child: Text('Belum ada lapangan tersedia.'),
              )
            else
              ...courtProvider.courts.map(
                (court) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.sports_tennis,
                      size: 32,
                    ),
                    title: Text(court.name),
                    subtitle: Text(
                      'Rp${court.pricePerHour.toStringAsFixed(0)} / jam',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourtScheduleScreen(
                            court: court,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
