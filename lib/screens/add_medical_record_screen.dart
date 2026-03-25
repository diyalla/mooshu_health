import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/api_service.dart';

class AddMedicalRecordScreen extends StatefulWidget {
  final Patient patient;

  const AddMedicalRecordScreen({super.key, required this.patient});

  @override
  State<AddMedicalRecordScreen> createState() => _AddMedicalRecordScreenState();
}

class _AddMedicalRecordScreenState extends State<AddMedicalRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController dateController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController doctorController = TextEditingController();

  bool isLoading = false;

  Future<void> saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.addMedicalRecord(
        patientId: widget.patient.id,
        date: dateController.text.trim(),
        title: titleController.text.trim(),
        note: noteController.text.trim(),
        doctor: doctorController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical record added successfully'),
          backgroundColor: Color(0xFF20A39E),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add medical record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    dateController.dispose();
    titleController.dispose();
    noteController.dispose();
    doctorController.dispose();
    super.dispose();
  }

  InputDecoration inputDecoration(BuildContext context, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey.shade500,
        fontWeight: FontWeight.normal,
      ),
      filled: true,
      fillColor: Theme.of(context).cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Medical Record',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Create a new record for ${widget.patient.name}',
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
                        'Complete record details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'All fields are required before submission.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildLabel('Visit Date *', isDark),
                TextFormField(
                  controller: dateController,
                  decoration: inputDecoration(context, 'Mar 25, 2026'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter visit date';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildLabel('Record Title *', isDark),
                TextFormField(
                  controller: titleController,
                  decoration: inputDecoration(context, 'Hypertension follow-up'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter record title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildLabel('Notes *', isDark),
                TextFormField(
                  controller: noteController,
                  maxLines: 4,
                  decoration: inputDecoration(
                    context,
                    'Enter observations, treatment, or summary',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter notes';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildLabel('Doctor Name *', isDark),
                TextFormField(
                  controller: doctorController,
                  decoration: inputDecoration(context, 'Dr. Okafor'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter doctor name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : saveRecord,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF20A39E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Record',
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
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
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
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDark ? const Color(0xFFB0BEC5) : const Color(0xFF6B7A8C),
        ),
      ),
    );
  }
}