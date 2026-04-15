import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/api_service.dart';
import '../widgets/patient_card.dart';
import '../widgets/empty_state.dart';
import 'patient_profile_screen.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  late Future<List<Patient>> futurePatients;
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

  @override
  void initState() {
    super.initState();
    futurePatients = ApiService.fetchPatients();
  }

  Future<void> refreshPatients() async {
    setState(() => futurePatients = ApiService.fetchPatients());
    await futurePatients;
  }

  List<Patient> filterPatients(List<Patient> patients) {
    if (searchText.trim().isEmpty) return patients;
    final q = searchText.toLowerCase().trim();
    return patients.where((p) =>
        p.name.toLowerCase().contains(q) ||
        p.id.toLowerCase().contains(q) ||
        p.phone.toLowerCase().contains(q)).toList();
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
            const _AnimatedSection(delay: 0, child: _PatientsHeader()),
            const SizedBox(height: 16),
            _AnimatedSection(
              delay: 80,
              child: TextField(
                controller: searchController,
                onChanged: (v) => setState(() => searchText = v),
                decoration: InputDecoration(
                  hintText: 'Search by name, ID, or phone',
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
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<Patient>>(
                future: futurePatients,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final all      = snapshot.data ?? [];
                  final filtered = filterPatients(all);

                  // ── Empty states ───────────────────────────────────────────
                  if (all.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: refreshPatients,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.person_add_alt_rounded,
                            title: 'No Patients Yet',
                            message:
                                'Tap the Add Patient tab below to register your first patient.',
                          ),
                        ],
                      ),
                    );
                  }

                  if (filtered.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: refreshPatients,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No Results Found',
                            message: 'Try a different name, ID, or phone number.',
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: refreshPatients,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final patient = filtered[index];
                        return _AnimatedSection(
                          delay: 120 + (index * 50),
                          child: PatientCard(
                            name: patient.name,
                            subtitle:
                                'ID #${patient.id} • ${patient.gender} • ${patient.status}',
                            status: patient.status,
                            note: 'Last visit: ${patient.lastVisit}',
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PatientProfileScreen(patient: patient),
                                ),
                              );
                              refreshPatients();
                            },
                          ),
                        );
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

class _PatientsHeader extends StatelessWidget {
  const _PatientsHeader();
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patients', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 4),
          Text('All registered patients', style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
}

class _AnimatedSection extends StatefulWidget {
  final Widget child; final int delay;
  const _AnimatedSection({required this.child, required this.delay});
  @override State<_AnimatedSection> createState() => _AnimatedSectionState();
}
class _AnimatedSectionState extends State<_AnimatedSection> {
  bool visible = false;
  @override void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay),
        () { if (mounted) setState(() => visible = true); });
  }
  @override Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 450), opacity: visible ? 1 : 0,
    child: AnimatedSlide(duration: const Duration(milliseconds: 450),
        offset: visible ? Offset.zero : const Offset(0, 0.05),
        curve: Curves.easeOut, child: widget.child),
  );
}
