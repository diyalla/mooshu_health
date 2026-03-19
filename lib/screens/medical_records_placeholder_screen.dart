import 'package:flutter/material.dart';

class MedicalRecordsPlaceholderScreen extends StatelessWidget {
  const MedicalRecordsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Records',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Open a patient profile to view medical history',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_open_rounded,
                    size: 56,
                    color: isDark ? const Color(0xFFB0BEC5) : const Color(0xFF6B7A8C),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No patient selected',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF12364F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Go to the Patients tab, select a patient, then tap "View Patient Records" to open their medical history.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark ? const Color(0xFFB0BEC5) : const Color(0xFF6B7A8C),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}