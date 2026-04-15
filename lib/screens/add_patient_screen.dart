import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController       = TextEditingController();
  final _ageController        = TextEditingController();
  final _phoneController      = TextEditingController();
  final _addressController    = TextEditingController();
  final _primaryIssueController = TextEditingController();

  String? _selectedGender;
  String? _selectedBloodGroup;
  bool    _isLoading = false;

  static const _bloodGroups = ['A+', 'A−', 'B+', 'B−', 'O+', 'O−', 'AB+', 'AB−', 'Unknown'];
  static const _genders     = ['Male', 'Female'];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _primaryIssueController.dispose();
    super.dispose();
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await ApiService.addPatient(
        name:         _nameController.text.trim(),
        gender:       _selectedGender!,
        age:          int.parse(_ageController.text.trim()),
        phone:        _phoneController.text.trim(),
        address:      _addressController.text.trim(),
        bloodGroup:   _selectedBloodGroup ?? 'Unknown',
        primaryIssue: _primaryIssueController.text.trim().isEmpty
            ? 'General Checkup'
            : _primaryIssueController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Patient added successfully'),
          backgroundColor: Color(0xFF20A39E),
        ),
      );
      _clearForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add patient: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _nameController.clear();
    _ageController.clear();
    _phoneController.clear();
    _addressController.clear();
    _primaryIssueController.clear();
    setState(() {
      _selectedGender    = null;
      _selectedBloodGroup = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Patient', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text('Register a new patient', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),

              // Info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Complete patient details',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text('Fields marked * are required.',
                        style: TextStyle(color: Colors.grey.shade500)),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ── Name ──────────────────────────────────────────────────────
              _label('Full Name *', isDark),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDec(context, 'e.g. Amina Yusuf'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Full name is required';
                  if (v.trim().length < 2) return 'Name must be at least 2 characters';
                  if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim())) {
                    return 'Name should only contain letters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // ── Age ───────────────────────────────────────────────────────
              _label('Age *', isDark),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDec(context, 'e.g. 34'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Age is required';
                  final n = int.tryParse(v);
                  if (n == null)      return 'Enter a valid number';
                  if (n < 0 || n > 120) return 'Enter an age between 0 and 120';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // ── Gender ────────────────────────────────────────────────────
              _label('Gender *', isDark),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: _inputDec(context, 'Select gender'),
                items: _genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedGender = v),
                validator: (v) => (v == null || v.isEmpty) ? 'Please select a gender' : null,
              ),
              const SizedBox(height: 14),

              // ── Phone ─────────────────────────────────────────────────────
              _label('Phone Number *', isDark),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9\+\-\(\) ]'))],
                decoration: _inputDec(context, '+1 (416) 555-1234'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Phone number is required';
                  final digits = v.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 7) return 'Enter a valid phone number';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // ── Address ───────────────────────────────────────────────────
              _label('Address', isDark),
              TextFormField(
                controller: _addressController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDec(context, '245 Eglinton Ave E, Toronto'),
              ),
              const SizedBox(height: 14),

              // ── Blood group ───────────────────────────────────────────────
              _label('Blood Group', isDark),
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: _inputDec(context, 'Select blood group'),
                items: _bloodGroups
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedBloodGroup = v),
              ),
              const SizedBox(height: 14),

              // ── Primary issue ─────────────────────────────────────────────
              _label('Primary Issue', isDark),
              TextFormField(
                controller: _primaryIssueController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDec(context, 'e.g. Hypertension (leave blank for General Checkup)'),
              ),
              const SizedBox(height: 26),

              // ── Buttons ───────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _savePatient,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF20A39E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 22, width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Save Patient',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _clearForm,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Clear Form',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDark ? const Color(0xFFB0BEC5) : const Color(0xFF6B7A8C),
        )),
  );

  InputDecoration _inputDec(BuildContext context, String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.normal),
    filled: true,
    fillColor: Theme.of(context).cardColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}
