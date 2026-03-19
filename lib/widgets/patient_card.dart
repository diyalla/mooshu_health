import 'package:flutter/material.dart';
import 'status_chip.dart';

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
                  name.isNotEmpty ? name[0] : '?',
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
                        color: isDark ? Colors.white70 : const Color(0xFF12364F),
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