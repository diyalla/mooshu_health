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
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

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

  List<MedicalRecord> filterRecords(List<MedicalRecord> records) {
    if (searchText.trim().isEmpty) return records;

    final query = searchText.toLowerCase().trim();

    return records.where((record) {
      return record.patientName.toLowerCase().contains(query) ||
          record.title.toLowerCase().contains(query) ||
          record.doctor.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AnimatedSection(
              delay: 0,
              child: _RecordsHeader(),
            ),
            const SizedBox(height: 16),
            _AnimatedSection(
              delay: 80,
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by patient, title, or doctor',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              searchText = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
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

                  final records = filterRecords(snapshot.data ?? []);
                  final criticalRecords = records
                      .where((r) => r.patientStatus == 'Critical')
                      .toList();
                  final stableRecords = records
                      .where((r) => r.patientStatus != 'Critical')
                      .toList();

                  if (records.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: refreshRecentRecords,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 180),
                          Center(child: Text('No matching records found.')),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: refreshRecentRecords,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        if (criticalRecords.isNotEmpty) ...[
                          const _AnimatedSection(
                            delay: 140,
                            child: _SectionHeader(
                              title: 'Critical Patients',
                              color: Color(0xFFE63946),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(criticalRecords.length, (index) {
                            final record = criticalRecords[index];
                            return _AnimatedSection(
                              delay: 180 + (index * 50),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _RecentRecordCard(record: record),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                        ],
                        if (stableRecords.isNotEmpty) ...[
                          const _AnimatedSection(
                            delay: 220,
                            child: _SectionHeader(
                              title: 'Stable / Follow-up Patients',
                              color: Color(0xFF1F8A70),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(stableRecords.length, (index) {
                            final record = stableRecords[index];
                            return _AnimatedSection(
                              delay: 260 + (index * 50),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _RecentRecordCard(record: record),
                              ),
                            );
                          }),
                        ],
                      ],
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

class _RecordsHeader extends StatelessWidget {
  const _RecordsHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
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
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF12364F),
          ),
        ),
      ],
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
        isDark ? const Color(0xFFB8B8B8) : const Color(0xFF6B7A8C);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.16 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (record.patientName.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: record.patientStatus == 'Critical'
                    ? const Color(0xFFFDEBEC)
                    : const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                record.patientName,
                style: TextStyle(
                  color: record.patientStatus == 'Critical'
                      ? const Color(0xFFE63946)
                      : const Color(0xFF1F8A70),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8ECEF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              record.date,
              style: const TextStyle(
                color: Color(0xFF333333),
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

class _AnimatedSection extends StatefulWidget {
  final Widget child;
  final int delay;

  const _AnimatedSection({
    required this.child,
    required this.delay,
  });

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection> {
  bool visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        setState(() {
          visible = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 450),
      opacity: visible ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 450),
        offset: visible ? Offset.zero : const Offset(0, 0.05),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}