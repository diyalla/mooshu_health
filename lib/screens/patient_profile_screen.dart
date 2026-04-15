import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/api_service.dart';
import '../widgets/status_chip.dart';
import '../utils/status_utils.dart';
import 'medical_records_screen.dart';
import 'add_medical_record_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  final Patient patient;
  const PatientProfileScreen({super.key, required this.patient});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late Patient _patient;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
  }

  Future<void> _refreshPatient() async {
    try {
      final updated = await ApiService.fetchPatient(_patient.id);
      if (mounted) setState(() => _patient = updated);
    } catch (_) {
      // Fail silently — profile still shows with cached data
    }
  }

  Future<void> _addRecord() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicalRecordScreen(patient: _patient),
      ),
    );

    if (result != null && mounted) {
      final newStatus     = result['updatedStatus'] as String? ?? _patient.status;
      final statusChanged = result['statusChanged'] as bool? ?? false;

      await _refreshPatient();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statusChanged
              ? 'Record saved — patient status updated to $newStatus.'
              : 'Medical record added successfully.'),
          backgroundColor: StatusUtils.statusColor(newStatus),
        ),
      );
    }
  }

  Future<void> _deletePatient() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Patient'),
        content: Text(
            'Are you sure you want to delete ${_patient.name}? '
            'All their records will also be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.deletePatient(_patient.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Patient deleted'), backgroundColor: Colors.red),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Delete failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark      = Theme.of(context).brightness == Brightness.dark;
    final statusColor = StatusUtils.statusColor(_patient.status);

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient Profile',
                style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4),
            Text('Detailed patient information',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),

            // Patient header card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFDDF3F1),
                    child: Text(
                      _patient.name.isNotEmpty
                          ? _patient.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Color(0xFF20A39E),
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _patient.name,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF12364F),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID #${_patient.id} • ${_patient.gender} • ${_patient.age} yrs',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFB0BEC5)
                                : const Color(0xFF6B7A8C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusChip(
                            label: _patient.status, color: statusColor),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Info grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.55,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _InfoBox(label: 'Phone',         value: _patient.phone,        isDark: isDark),
                _InfoBox(label: 'Blood Group',   value: _patient.bloodGroup,   isDark: isDark),
                _InfoBox(label: 'Primary Issue', value: _patient.primaryIssue, isDark: isDark),
                _InfoBox(label: 'Last Visit',    value: _patient.lastVisit,    isDark: isDark),
              ],
            ),

            // Pending notice — shown only when no records yet
            if (_patient.status == 'Pending') ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF9E9E9E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF9E9E9E), width: 1.2),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: Color(0xFF9E9E9E), size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No medical records yet. Add the first record to determine this patient\'s status.',
                        style: TextStyle(
                            color: Color(0xFF9E9E9E), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),

            Text('Quick Actions',
                style: Theme.of(context)
                    .textTheme
                    .headlineLarge
                    ?.copyWith(fontSize: 22)),
            const SizedBox(height: 12),

            _ActionButton(
              label: 'View Patient Records',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => MedicalRecordsScreen(patient: _patient)),
              ),
            ),
            const SizedBox(height: 12),
            _ActionButton(label: 'Add Medical Record', outlined: true, onTap: _addRecord),
            const SizedBox(height: 12),
            _ActionButton(
                label: 'Delete Patient', outlined: true, danger: true, onTap: _deletePatient),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String label, value;
  final bool   isDark;
  const _InfoBox({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? const Color(0xFFB0BEC5)
                      : const Color(0xFF6B7A8C),
                )),
            const SizedBox(height: 8),
            Text(value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDark ? Colors.white : const Color(0xFF12364F),
                )),
          ],
        ),
      );
}

class _ActionButton extends StatelessWidget {
  final String       label;
  final VoidCallback onTap;
  final bool         outlined, danger;
  const _ActionButton({
    required this.label, required this.onTap,
    this.outlined = false, this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Text(label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                foregroundColor: danger ? Colors.red : null,
                side: danger ? const BorderSide(color: Colors.red) : null,
                shape: shape,
              ),
              child: child,
            )
          : ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF20A39E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: shape,
              ),
              child: child,
            ),
    );
  }
}
