import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../models/medical_record.dart';
import '../services/api_service.dart';
import 'edit_medical_record_screen.dart';

/// Opens a full-detail bottom-sheet for [record].
/// [patient]   — needed to enable Edit / Delete buttons.
/// [onChanged] — called after a successful edit or delete so the parent refreshes.
void showRecordDetailModal(
  BuildContext context,
  MedicalRecord record, {
  Patient? patient,
  VoidCallback? onChanged,
}) {
  final isDark      = Theme.of(context).brightness == Brightness.dark;
  final statusColor = _statusColor(record.determinedStatus ?? 'Stable');

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121212) : const Color(0xFFF2F6FA),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 42, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              // Title + status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      record.title,
                      style: TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0E2A40),
                      ),
                    ),
                  ),
                  if (record.determinedStatus != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor, width: 1.2),
                      ),
                      child: Text(
                        record.determinedStatus!,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),

              // Meta chips: date · record type · doctor
              Wrap(
                spacing: 8, runSpacing: 6,
                children: [
                  _MetaChip(label: record.date,       icon: Icons.calendar_today_rounded, isDark: isDark),
                  _MetaChip(label: record.recordType, icon: Icons.folder_outlined,        isDark: isDark),
                  _MetaChip(label: record.doctor,     icon: Icons.person_outline_rounded, isDark: isDark),
                ],
              ),
              const SizedBox(height: 20),

              // Clinical notes
              _Section(
                title: 'Clinical Notes',
                isDark: isDark,
                child: Text(
                  record.note,
                  style: TextStyle(
                    fontSize: 16, height: 1.55,
                    color: isDark
                        ? const Color(0xFFCCCCCC)
                        : const Color(0xFF3D5166),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Vitals — always shown
              _Section(
                title: 'Recorded Vitals',
                isDark: isDark,
                child: record.hasVitals
                    ? Column(
                        children: [
                          if (record.bloodPressureSystolic != null ||
                              record.bloodPressureDiastolic != null)
                            _VitalRow(
                              icon: Icons.favorite_border_rounded,
                              label: 'Blood Pressure',
                              value: record.bloodPressureDisplay,
                              flagged: _bpFlagged(record.bloodPressureSystolic,
                                  record.bloodPressureDiastolic),
                              isDark: isDark,
                            ),
                          if (record.heartRate != null)
                            _VitalRow(
                              icon: Icons.monitor_heart_outlined,
                              label: 'Heart Rate',
                              value: '${record.heartRate} bpm',
                              flagged: record.heartRate! >= 100 ||
                                  record.heartRate! < 55,
                              isDark: isDark,
                            ),
                          if (record.oxygenSaturation != null)
                            _VitalRow(
                              icon: Icons.air_outlined,
                              label: 'Oxygen Saturation',
                              value: '${record.oxygenSaturation}%',
                              flagged: record.oxygenSaturation! < 95,
                              isDark: isDark,
                            ),
                          if (record.temperature != null)
                            _VitalRow(
                              icon: Icons.thermostat_outlined,
                              label: 'Temperature',
                              value: '${record.temperature}°C',
                              flagged: record.temperature! >= 38.0,
                              isDark: isDark,
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 16, color: Colors.grey.shade400),
                          const SizedBox(width: 8),
                          Text(
                            'No vitals were recorded for this visit.',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 14),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // ── Status banners — Critical / Follow-up / Stable ────────────
              // Shown whenever a status was determined for this record.
              if (record.determinedStatus != null) ...[
                if (record.determinedStatus == 'Critical')
                  _StatusBanner(
                    color: const Color(0xFFE74C3C),
                    bgColor: const Color(0xFFE74C3C),
                    icon: Icons.warning_rounded,
                    message: 'Immediate medical attention required. '
                        'Patient vitals are in a critical range.',
                  ),
                if (record.determinedStatus == 'Follow-up')
                  _StatusBanner(
                    color: const Color(0xFFF39C12),
                    bgColor: const Color(0xFFF39C12),
                    icon: Icons.schedule_rounded,
                    message: record.followUpRecommended
                        ? 'Follow-up visit recommended by the attending doctor.'
                        : 'Patient vitals indicate a follow-up visit is needed.',
                  ),
                if (record.determinedStatus == 'Stable')
                  _StatusBanner(
                    color: const Color(0xFF20A39E),
                    bgColor: const Color(0xFF20A39E),
                    icon: Icons.check_circle_outline_rounded,
                    message: 'All vitals are within normal range. '
                        'Patient is in stable condition.',
                  ),
              ],

              // ── Edit / Delete buttons ─────────────────────────────────────
              if (patient != null) ...[
                const SizedBox(height: 28),
                const Divider(),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Record',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF20A39E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      Navigator.pop(sheetCtx);
                      final result =
                          await Navigator.push<Map<String, dynamic>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditMedicalRecordScreen(
                            patient: patient,
                            record: record,
                          ),
                        ),
                      );
                      if (result != null) {
                        onChanged?.call();
                        if (context.mounted) {
                          final ns = result['updatedStatus'] as String? ?? '';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ns.isNotEmpty
                                  ? 'Record updated. Status: $ns'
                                  : 'Record updated successfully.'),
                              backgroundColor: const Color(0xFF20A39E),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete Record',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () =>
                        _confirmDelete(sheetCtx, context, record, patient, onChanged),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

// ── Delete confirmation ───────────────────────────────────────────────────────

void _confirmDelete(
  BuildContext sheetCtx,
  BuildContext parentCtx,
  MedicalRecord record,
  Patient patient,
  VoidCallback? onChanged,
) {
  showDialog(
    context: sheetCtx,
    builder: (dialogCtx) => AlertDialog(
      title: const Text('Delete Record'),
      content: Text(
        'Are you sure you want to delete "${record.title}"? '
        "This can't be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: () async {
            Navigator.pop(dialogCtx);
            Navigator.pop(sheetCtx);
            try {
              await ApiService.deleteMedicalRecord(
                patientId: patient.id,
                recordId:  record.id,
              );
              onChanged?.call();
              if (parentCtx.mounted) {
                ScaffoldMessenger.of(parentCtx).showSnackBar(
                  const SnackBar(
                    content: Text('Record deleted.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            } catch (e) {
              if (parentCtx.mounted) {
                ScaffoldMessenger.of(parentCtx).showSnackBar(
                  SnackBar(
                    content: Text('Delete failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

// ── Private helpers ───────────────────────────────────────────────────────────

Color _statusColor(String s) {
  switch (s) {
    case 'Critical':  return const Color(0xFFE74C3C);
    case 'Follow-up': return const Color(0xFFF39C12);
    default:          return const Color(0xFF20A39E);
  }
}

bool _bpFlagged(int? s, int? d) {
  if (s != null && (s >= 140 || s < 90)) return true;
  if (d != null &&  d >= 90)             return true;
  return false;
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

/// Coloured banner shown at the bottom of the modal for each status.
class _StatusBanner extends StatelessWidget {
  final Color    color;
  final Color    bgColor;
  final IconData icon;
  final String   message;

  const _StatusBanner({
    required this.color,
    required this.bgColor,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1.4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final bool   isDark;
  const _Section({required this.title, required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 15,
                color: isDark
                    ? const Color(0xFFB0BEC5)
                    : const Color(0xFF6B7A8C),
              )),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: child,
          ),
        ],
      );
}

class _VitalRow extends StatelessWidget {
  final IconData icon;
  final String   label, value;
  final bool     flagged, isDark;
  const _VitalRow({
    required this.icon, required this.label, required this.value,
    required this.isDark, this.flagged = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = flagged ? const Color(0xFFE74C3C) : const Color(0xFF20A39E);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: isDark
                      ? const Color(0xFFB0BEC5)
                      : const Color(0xFF6B7A8C))),
          const Spacer(),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          if (flagged) ...[
            const SizedBox(width: 6),
            const Icon(Icons.warning_amber_rounded,
                size: 14, color: Color(0xFFE74C3C)),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label; final IconData icon; final bool isDark;
  const _MetaChip({required this.label, required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE4EBF2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13,
                color: isDark
                    ? const Color(0xFFB0BEC5)
                    : const Color(0xFF6B7A8C)),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFFB0BEC5)
                        : const Color(0xFF3D5166))),
          ],
        ),
      );
}
