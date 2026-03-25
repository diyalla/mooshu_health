import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../widgets/stat_card.dart';
import '../models/patient.dart';
import 'patient_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> futureStats;

  @override
  void initState() {
    super.initState();
    futureStats = ApiService.fetchDashboardStats();
  }

  Future<void> refreshDashboard() async {
    setState(() {
      futureStats = ApiService.fetchDashboardStats();
    });
    await futureStats;
  }

  Patient buildPatientFromMap(Map<String, dynamic> patientMap) {
    return Patient(
      id: patientMap['id'] ?? '',
      name: patientMap['name'] ?? '',
      gender: patientMap['gender'] ?? '',
      age: patientMap['age'] ?? 0,
      phone: patientMap['phone'] ?? '',
      address: patientMap['address'] ?? '',
      status: patientMap['status'] ?? 'Stable',
      bloodGroup: patientMap['bloodGroup'] ?? 'Unknown',
      primaryIssue: patientMap['primaryIssue'] ?? '',
      lastVisit: patientMap['lastVisit'] ?? '',
    );
  }

  void showAlertModal(BuildContext context, Map<String, dynamic> alert) {
    final summaryItems = (alert['summaryItems'] as List?) ?? [];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          alert['title'] ?? 'Alert',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF12364F),
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: summaryItems.isEmpty
              ? Text(
                  alert['message'] ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFB8B8B8)
                        : const Color(0xFF6B7A8C),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: summaryItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = Map<String, dynamic>.from(summaryItems[index]);
                    final patientMap = item['patient'] != null
                        ? Map<String, dynamic>.from(item['patient'])
                        : null;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1A1A1A)
                            : const Color(0xFFF1F4F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : const Color(0xFF12364F),
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (patientMap != null) ...[
                            _ModalLine('Patient ID', '${patientMap['id'] ?? ''}'),
                            _ModalLine('Gender', '${patientMap['gender'] ?? ''}'),
                            _ModalLine('Age', '${patientMap['age'] ?? ''}'),
                            _ModalLine('Phone', '${patientMap['phone'] ?? ''}'),
                            _ModalLine('Status', '${patientMap['status'] ?? ''}'),
                            _ModalLine('Primary Issue', '${patientMap['primaryIssue'] ?? ''}'),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1F8A70),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    this.context,
                                    MaterialPageRoute(
                                      builder: (_) => PatientProfileScreen(
                                        patient: buildPatientFromMap(patientMap),
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('View Patient'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> dismissAlert(Map<String, dynamic> alert) async {
    await ApiService.dismissAlert(
      dismissType: alert['dismissType'],
      patientIds: (alert['patientIds'] as List?) ?? [],
    );
    await refreshDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refreshDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: FutureBuilder<Map<String, dynamic>>(
            future: futureStats,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 150),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.only(top: 150),
                  child: Center(
                    child: Text('Error: ${snapshot.error}'),
                  ),
                );
              }

              final data = snapshot.data ?? {};
              final alerts = (data['alerts'] as List?) ?? [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AnimatedSection(
                    delay: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'MooshuHealth',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        IconButton(
                          icon: Icon(
                            themeProvider.isDarkMode
                                ? Icons.light_mode
                                : Icons.dark_mode,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          onPressed: () {
                            themeProvider.toggleTheme(!themeProvider.isDarkMode);
                          },
                        ),
                      ],
                    ),
                  ),
                  _AnimatedSection(
                    delay: 80,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Clinic dashboard overview',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _AnimatedSection(
                    delay: 140,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF111111) : const Color(0xFF1A2B34),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good morning, Deinma',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Your patient summary for today is updated.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _AnimatedSection(
                    delay: 200,
                    child: Text(
                      'Patient Metrics',
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontSize: 22),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.28,
                    children: [
                      _AnimatedSection(
                        delay: 260,
                        child: StatCard(
                          title: 'Total Patients',
                          value: '${data['totalPatients'] ?? 0}',
                          color: const Color.fromARGB(255, 241, 255, 164),
                        ),
                      ),
                      _AnimatedSection(
                        delay: 320,
                        child: StatCard(
                          title: 'Female',
                          value: '${data['femaleCount'] ?? 0}',
                          color: const Color.fromARGB(255, 255, 0, 170),
                        ),
                      ),
                      _AnimatedSection(
                        delay: 380,
                        child: StatCard(
                          title: 'Male',
                          value: '${data['maleCount'] ?? 0}',
                          color: const Color.fromARGB(255, 2, 44, 116),
                        ),
                      ),
                      _AnimatedSection(
                        delay: 440,
                        child: StatCard(
                          title: 'Critical',
                          value: '${data['criticalCount'] ?? 0}',
                          color: const Color.fromARGB(255, 255, 0, 21),

                        ),
                      ),
                      _AnimatedSection(
                        delay: 500,
                        child: StatCard(
                          title: 'Stable',
                          value: '${data['stableCount'] ?? 0}',
                          color: const Color.fromARGB(255, 0, 255, 98),
                        ),
                      ),
                      _AnimatedSection(
                        delay: 560,
                        child: StatCard(
                          title: 'Follow-up',
                          value: '${data['followUpCount'] ?? 0}',
                          color: const Color.fromARGB(255, 252, 206, 0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _AnimatedSection(
                    delay: 620,
                    child: Text(
                      'Today\'s Alerts',
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontSize: 22),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (alerts.isEmpty)
                    _AnimatedSection(
                      delay: 680,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'No alerts right now.',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFB8B8B8)
                                : const Color(0xFF6B7A8C),
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: List.generate(alerts.length, (index) {
                        final alert = Map<String, dynamic>.from(alerts[index]);
                        final title = alert['title'] ?? '';
                        final message = alert['message'] ?? '';

                        return _AnimatedSection(
                          delay: 700 + (index * 70),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: ValueKey(alert['id']),
                              direction: DismissDirection.startToEnd,
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              onDismissed: (_) async {
                                await dismissAlert(alert);
                              },
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => showAlertModal(context, alert),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(isDark ? 0.18 : 0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(
                                        radius: 8,
                                        backgroundColor: Color(0xFF1F8A70),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                color: isDark ? Colors.white : const Color(0xFF12364F),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              message,
                                              style: TextStyle(
                                                color: isDark
                                                    ? const Color(0xFFB8B8B8)
                                                    : const Color(0xFF6B7A8C),
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ModalLine extends StatelessWidget {
  final String label;
  final String value;

  const _ModalLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 14,
            color: isDark ? const Color(0xFFB8B8B8) : const Color(0xFF6B7A8C),
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF12364F),
              ),
            ),
            TextSpan(text: value),
          ],
        ),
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