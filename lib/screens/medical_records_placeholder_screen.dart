import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import '../services/api_service.dart';
import 'record_detail_modal.dart';

class MedicalRecordsPlaceholderScreen extends StatefulWidget {
  const MedicalRecordsPlaceholderScreen({super.key});

  @override
  State<MedicalRecordsPlaceholderScreen> createState() =>
      _MedicalRecordsPlaceholderScreenState();
}

class _MedicalRecordsPlaceholderScreenState
    extends State<MedicalRecordsPlaceholderScreen> {
  late Future<List<MedicalRecord>> futureRecords;
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

  @override
  void initState() {
    super.initState();
    futureRecords = ApiService.fetchRecentRecords();
  }

  Future<void> _refresh() async {
    setState(() => futureRecords = ApiService.fetchRecentRecords());
    await futureRecords;
  }

  List<MedicalRecord> _filter(List<MedicalRecord> records) {
    if (searchText.trim().isEmpty) return records;
    final q = searchText.toLowerCase().trim();
    return records.where((r) =>
        r.patientName.toLowerCase().contains(q) ||
        r.title.toLowerCase().contains(q) ||
        r.doctor.toLowerCase().contains(q)).toList();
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
            const _AnimatedSection(delay: 0, child: _Header()),
            const SizedBox(height: 16),
            _AnimatedSection(
              delay: 80,
              child: TextField(
                controller: searchController,
                onChanged: (v) => setState(() => searchText = v),
                decoration: InputDecoration(
                  hintText: 'Search by patient, title, or doctor',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchText = '');
                          })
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
                future: futureRecords,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                        child: Text('Error loading records:\n${snapshot.error}',
                            textAlign: TextAlign.center));
                  }

                  final records  = _filter(snapshot.data ?? []);
                  final critical = records.where((r) => r.patientStatus == 'Critical').toList();
                  final followUp = records.where((r) => r.patientStatus == 'Follow-up').toList();
                  final stable   = records.where((r) => r.patientStatus == 'Stable').toList();
                  // Pending patients shouldn't appear in recent records
                  // (they have no records yet), but guard just in case
                  final other    = records.where((r) =>
                      r.patientStatus != 'Critical' &&
                      r.patientStatus != 'Follow-up' &&
                      r.patientStatus != 'Stable').toList();

                  if (records.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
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
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        _section('Critical Patients',  critical, const Color(0xFFE74C3C), 140),
                        _section('Follow-up Patients', followUp, const Color(0xFFF39C12), 200),
                        _section('Stable Patients',    stable,   const Color(0xFF20A39E), 260),
                        if (other.isNotEmpty)
                          _section('Other', other, const Color(0xFF9E9E9E), 320),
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

  Widget _section(
      String title, List<MedicalRecord> records, Color color, int startDelay) {
    if (records.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AnimatedSection(
          delay: startDelay,
          child: _SectionHeader(title: title, color: color),
        ),
        const SizedBox(height: 12),
        ...records.asMap().entries.map((e) => _AnimatedSection(
              delay: startDelay + 40 + e.key * 50,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _RecordCard(record: e.value),
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ── Record card ───────────────────────────────────────────────────────────────

class _RecordCard extends StatelessWidget {
  final MedicalRecord record;
  const _RecordCard({required this.record});

  Color _statusColor(String s) {
    switch (s) {
      case 'Critical':  return const Color(0xFFE74C3C);
      case 'Follow-up': return const Color(0xFFF39C12);
      case 'Pending':   return const Color(0xFF9E9E9E);
      default:          return const Color(0xFF20A39E);
    }
  }

  Color _statusBg(String s) {
    switch (s) {
      case 'Critical':  return const Color(0xFFFDEBEC);
      case 'Follow-up': return const Color(0xFFFEF3E2);
      case 'Pending':   return const Color(0xFFF0F0F0);
      default:          return const Color(0xFFE8F5EE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark      = Theme.of(context).brightness == Brightness.dark;
    final status      = record.patientStatus;
    final statusColor = _statusColor(status);

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => showRecordDetailModal(context, record),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient name badge
              if (record.patientName.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? statusColor.withOpacity(0.2)
                        : _statusBg(status),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(record.patientName,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ),
              // Date chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFE8ECEF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(record.date,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : const Color(0xFF333333),
                      fontSize: 13, fontWeight: FontWeight.bold,
                    )),
              ),
              const SizedBox(height: 14),
              Text(record.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF12364F),
                    fontSize: 20, fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 6),
              Text(record.note,
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB8B8B8)
                        : const Color(0xFF6B7A8C),
                    fontSize: 15, height: 1.4,
                  )),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(record.doctor,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF12364F),
                        fontSize: 15, fontWeight: FontWeight.bold,
                      )),
                  const Spacer(),
                  Text('Tap to view',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded,
                      size: 16, color: Colors.grey.shade400),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Records',
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 4),
          Text('Latest medical activity across all patients',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
}

class _SectionHeader extends StatelessWidget {
  final String title; final Color color;
  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          CircleAvatar(radius: 6, backgroundColor: color),
          const SizedBox(width: 10),
          Text(title,
              style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF12364F),
              )),
        ],
      );
}

class _AnimatedSection extends StatefulWidget {
  final Widget child; final int delay;
  const _AnimatedSection({required this.child, required this.delay});

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection> {
  bool visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay),
        () { if (mounted) setState(() => visible = true); });
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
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
