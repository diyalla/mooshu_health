import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../widgets/stat_card.dart';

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

  String formatLabel(String text) {
    return text
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  void showAlertModal(BuildContext context, Map<String, dynamic> alert) {
    final summaryItems = (alert['summaryItems'] as List?) ?? [];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          alert['title'] ?? 'Alert',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: summaryItems.isEmpty
              ? Text(
                  alert['message'] ?? '',
                  style: const TextStyle(fontSize: 16),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: summaryItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = Map<String, dynamic>.from(summaryItems[index]);
                    final lines = (item['lines'] as List?) ?? [];

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...lines.map(
                            (line) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                line.toString(),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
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
                  Text(
                    'MooshuHealth',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Clinic dashboard overview',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF111111) : const Color(0xFF12364F),
                      borderRadius: BorderRadius.circular(24),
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
                  const SizedBox(height: 24),
                  Text(
                    'Patient Metrics',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.15,
                    children: [
                      StatCard(
                        title: 'Total Patients',
                        value: '${data['totalPatients'] ?? 0}',
                        color: const Color(0xFF1F8A70),
                      ),
                      StatCard(
                        title: 'Female',
                        value: '${data['femaleCount'] ?? 0}',
                        color: const Color(0xFF4C956C),
                      ),
                      StatCard(
                        title: 'Male',
                        value: '${data['maleCount'] ?? 0}',
                        color: const Color(0xFF8D99AE),
                      ),
                      StatCard(
                        title: 'Critical',
                        value: '${data['criticalCount'] ?? 0}',
                        color: const Color(0xFFE63946),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Today\'s Alerts',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 14),
                  if (alerts.isEmpty)
                    Container(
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
                              ? const Color(0xFFB0BEC5)
                              : const Color(0xFF6B7A8C),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: alerts.map((rawAlert) {
                        final alert = Map<String, dynamic>.from(rawAlert);
                        final title = alert['title'] ?? '';
                        final message = alert['message'] ?? '';

                        return Padding(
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
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 8,
                                      backgroundColor: title.toString().toLowerCase().contains('critical')
                                          ? const Color(0xFFE63946)
                                          : const Color(0xFF1F8A70),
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
                                                  ? const Color(0xFFB0BEC5)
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
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SwitchListTile(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme(value);
                      },
                      title: Text(
                        'Dark Mode',
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF12364F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Toggle the app theme',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFB0BEC5)
                              : const Color(0xFF6B7A8C),
                        ),
                      ),
                    ),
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