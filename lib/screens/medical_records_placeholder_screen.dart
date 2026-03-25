import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import '../services/api_service.dart';

class MedicalRecordsPlaceholderScreen extends StatefulWidget {
  const MedicalRecordsPlaceholderScreen({super.key});

  @override
  State<MedicalRecordsPlaceholderScreen> createState() =>
      _MedicalRecordsPlaceholderScreenState();
}

class _MedicalRecordsPlaceholderScreenState
    extends State<MedicalRecordsPlaceholderScreen> {
  late Future<List<MedicalRecord>> futureRecentRecords;

  @override
  void initState() {
    super.initState();
    futureRecentRecords = ApiService.fetchRecentRecords();
  }

  Future<void> refreshRecentRecords() async {
    setState(() {
      futureRecentRecords = ApiService.fetchRecentRecords();
    });
    await futureRecentRecords;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Records',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Latest medical activity across all patients',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<MedicalRecord>>(
                future: futureRecentRecords,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading recent records:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final records = snapshot.data ?? [];

                  if (records.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: refreshRecentRecords,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 180),
                          Center(child: Text('No recent records found.')),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: refreshRecentRecords,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: records.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final record = records[index];
                        return _RecentRecordCard(record: record);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentRecordCard extends StatelessWidget {
  final MedicalRecord record;

  const _RecentRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF12364F);
    final subtitleColor =
        isDark ? const Color(0xFFB0BEC5) : const Color(0xFF6B7A8C);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (record.patientName.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF3F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                record.patientName,
                style: const TextStyle(
                  color: Color(0xFF20A39E),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFDDE8F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              record.date,
              style: const TextStyle(
                color: Color(0xFF2E86DE),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            record.title,
            style: TextStyle(
              color: titleColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            record.note,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              record.doctor,
              style: TextStyle(
                color: titleColor,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}