import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MooshuHealthApp(),
    ),
  );
}

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }
}

class MooshuHealthApp extends StatelessWidget {
  const MooshuHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MooshuHealth',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        cardColor: Colors.white,
        primaryColor: const Color(0xFF20A39E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF20A39E),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F7FA),
          elevation: 0,
          foregroundColor: Color(0xFF12364F),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF12364F),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7A8C),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1720),
        cardColor: const Color(0xFF1B2632),
        primaryColor: const Color(0xFF20A39E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF20A39E),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F1720),
          elevation: 0,
          foregroundColor: Colors.white,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFFB0BEC5),
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    PatientsScreen(),
    MedicalRecordsScreen(),
    AddPatientScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        height: 74,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Patients',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Records',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add_alt_outlined),
            selectedIcon: Icon(Icons.person_add_alt_1),
            label: 'Add Patient',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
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
                color: const Color(0xFF12364F),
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
              childAspectRatio: 1.35,
              children: const [
                StatCard(
                  title: 'Total Patients',
                  value: '128',
                  color: Color(0xFF2E86DE),
                ),
                StatCard(
                  title: 'Female',
                  value: '74',
                  color: Color(0xFF20A39E),
                ),
                StatCard(
                  title: 'Male',
                  value: '54',
                  color: Color(0xFF4A6FA5),
                ),
                StatCard(
                  title: 'Critical',
                  value: '11',
                  color: Color(0xFFE74C3C),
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

            AlertCard(
              title: '3 follow-up appointments overdue',
              subtitle: 'Tap to review flagged patients',
              color: Colors.amber.shade700,
            ),
            const SizedBox(height: 12),
            const AlertCard(
              title: 'Critical patient record updated',
              subtitle: 'Amina Yusuf requires immediate review',
              color: Color(0xFFE74C3C),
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
        ),
      ),
    );
  }
}

class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patients = [
      {
        'name': 'John Doe',
        'subtitle': 'ID #MH-2044 • Male • Stable',
        'status': 'Stable',
        'note': 'Next visit: Mar 13',
      },
      {
        'name': 'Amina Yusuf',
        'subtitle': 'ID #MH-1931 • Female • Critical',
        'status': 'Critical',
        'note': 'Needs urgent review',
      },
      {
        'name': 'Sarah Smith',
        'subtitle': 'ID #MH-2018 • Female • Follow-up',
        'status': 'Follow-up',
        'note': 'Lab results pending',
      },
      {
        'name': 'Michael Lee',
        'subtitle': 'ID #MH-1986 • Male • Stable',
        'status': 'Stable',
        'note': 'Medication refill due',
      },
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patients',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'All registered patients',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, ID, or phone',
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: ListView.separated(
                itemCount: patients.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final patient = patients[index];
                  return PatientCard(
                    name: patient['name']!,
                    subtitle: patient['subtitle']!,
                    status: patient['status']!,
                    note: patient['note']!,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PatientProfileScreen(),
                        ),
                      );
                    },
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

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Profile',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Detailed patient information',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0xFFDDF3F1),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Color(0xFF20A39E),
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Amina Yusuf',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text('ID #MH-1931 • Female • 29 years'),
                        SizedBox(height: 8),
                        StatusChip(
                          label: 'Critical',
                          color: Color(0xFFE74C3C),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            InfoBoxGrid(isDark: isDark),
            const SizedBox(height: 22),

            Text(
              'Quick Actions',
              style: Theme.of(context)
                  .textTheme
                  .headlineLarge
                  ?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF20A39E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MedicalRecordsScreen(),
                    ),
                  );
                },
                child: const Text(
                  'View Patient Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddMedicalRecordScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Add New Record',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final records = [
      {
        'date': 'Mar 9, 2026',
        'title': 'Hypertension follow-up',
        'note': 'Blood pressure remains elevated. Medication plan adjusted.',
        'doctor': 'Dr. Okafor',
      },
      {
        'date': 'Feb 18, 2026',
        'title': 'Laboratory review',
        'note': 'CBC and electrolyte results reviewed. No urgent abnormalities.',
        'doctor': 'Dr. Chen',
      },
      {
        'date': 'Jan 26, 2026',
        'title': 'Initial assessment',
        'note': 'Patient reported dizziness and headaches. ECG requested.',
        'doctor': 'Dr. Okafor',
      },
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medical Records',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Amina Yusuf • ID #MH-1931',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            Expanded(
              child: ListView.separated(
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final record = records[index];
                  return RecordCard(
                    date: record['date']!,
                    title: record['title']!,
                    note: record['note']!,
                    doctor: record['doctor']!,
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

class AddMedicalRecordScreen extends StatelessWidget {
  const AddMedicalRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: FormScreen(
          title: 'Add Medical Record',
          subtitle: 'Create a visit entry',
          fields: [
            'Diagnosis *',
            'Treatment *',
            'Doctor Name *',
            'Visit Date *',
            'Notes',
          ],
          placeholders: [
            'Hypertension follow-up',
            'Adjust medication dosage',
            'Dr. Okafor',
            'March 11, 2026',
            'Patient reports improved sleep',
          ],
          buttonText: 'Save Record',
        ),
      ),
    );
  }
}

class AddPatientScreen extends StatelessWidget {
  const AddPatientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FormScreen(
        title: 'Add Patient',
        subtitle: 'Register a new patient',
        fields: [
          'Full Name *',
          'Age *',
          'Gender *',
          'Phone Number *',
          'Address',
        ],
        placeholders: [
          'e.g., Amina Yusuf',
          '29',
          'Female',
          '+1 (416) 555-1082',
          '245 Eglinton Ave E, Toronto',
        ],
        buttonText: 'Save Patient',
      ),
    );
  }
}

class FormScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> fields;
  final List<String> placeholders;
  final String buttonText;

  const FormScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.placeholders,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Complete patient details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'All starred fields are required before submission.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            for (int i = 0; i < fields.length; i++) ...[
              Text(
                fields[i],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B7A8C),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: placeholders[i],
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF20A39E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {},
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 10, backgroundColor: color),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF12364F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: isDark
                  ? const Color(0xFFB0BEC5)
                  : const Color(0xFF6B7A8C),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class AlertCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const AlertCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 8, backgroundColor: color),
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
                  subtitle,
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
    );
  }
}

class PatientCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String status;
  final String note;
  final VoidCallback onTap;

  const PatientCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.note,
    required this.onTap,
  });

  Color getStatusColor() {
    switch (status) {
      case 'Critical':
        return const Color(0xFFE74C3C);
      case 'Follow-up':
        return const Color(0xFF2E86DE);
      default:
        return const Color(0xFF20A39E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFDDE8F6),
                child: Text(
                  name[0],
                  style: const TextStyle(
                    color: Color(0xFF2E86DE),
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF12364F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFB0BEC5)
                            : const Color(0xFF6B7A8C),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : const Color(0xFF12364F),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              StatusChip(label: status, color: getStatusColor()),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class InfoBoxGrid extends StatelessWidget {
  final bool isDark;

  const InfoBoxGrid({super.key, required this.isDark});

  Widget buildBox(String label, String value) {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFB0BEC5)
                    : const Color(0xFF6B7A8C),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF12364F),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.55,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        buildBox('Phone', '+1 (416) 555-1082'),
        buildBox('Blood Group', 'O+'),
        buildBox('Primary Issue', 'Hypertension'),
        buildBox('Last Visit', 'March 9, 2026'),
      ],
    );
  }
}

class RecordCard extends StatelessWidget {
  final String date;
  final String title;
  final String note;
  final String doctor;

  const RecordCard({
    super.key,
    required this.date,
    required this.title,
    required this.note,
    required this.doctor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusChip(label: date, color: const Color(0xFF2E86DE)),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF12364F),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            note,
            style: TextStyle(
              color: isDark
                  ? const Color(0xFFB0BEC5)
                  : const Color(0xFF6B7A8C),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              doctor,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF12364F),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}