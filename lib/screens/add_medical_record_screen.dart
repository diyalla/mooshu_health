import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/patient.dart';
import '../services/api_service.dart';
import '../utils/status_utils.dart';

class AddMedicalRecordScreen extends StatefulWidget {
  final Patient patient;
  const AddMedicalRecordScreen({super.key, required this.patient});

  @override
  State<AddMedicalRecordScreen> createState() => _AddMedicalRecordScreenState();
}

class _AddMedicalRecordScreenState extends State<AddMedicalRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController    = TextEditingController();
  final _noteController     = TextEditingController();
  final _doctorController   = TextEditingController();
  final _systolicController  = TextEditingController();
  final _diastolicController = TextEditingController();
  final _hrController        = TextEditingController();
  final _spo2Controller      = TextEditingController();
  final _tempController      = TextEditingController();

  DateTime _selectedDate    = DateTime.now();
  String   _recordType      = 'General Checkup';
  bool     _followUpFlag    = false;
  String?  _previewStatus;
  bool     _isLoading       = false;

  static const _recordTypes = [
    'General Checkup',
    'Blood Test',
    'Cardiology',
    'Emergency',
    'Follow-up',
    'Lab Results',
    'X-Ray / Imaging',
    'Other',
  ];

  @override
  void dispose() {
    for (final c in [
      _titleController, _noteController, _doctorController,
      _systolicController, _diastolicController,
      _hrController, _spo2Controller, _tempController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Live status preview ───────────────────────────────────────────────────

  void _updatePreview() {
    setState(() {
      _previewStatus = StatusUtils.determineStatus(
        systolic:         int.tryParse(_systolicController.text),
        diastolic:        int.tryParse(_diastolicController.text),
        heartRate:        int.tryParse(_hrController.text),
        oxygenSaturation: double.tryParse(_spo2Controller.text),
        temperature:      double.tryParse(_tempController.text),
        followUpRecommended: _followUpFlag,
        age: widget.patient.age,
      );
    });
  }

  // ── Date picker ───────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  String get _formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}';
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final result = await ApiService.addMedicalRecord(
        patientId:              widget.patient.id,
        patientAge:             widget.patient.age,
        date:                   _formattedDate,
        title:                  _titleController.text.trim(),
        note:                   _noteController.text.trim(),
        doctor:                 _doctorController.text.trim(),
        recordType:             _recordType,
        bloodPressureSystolic:  int.tryParse(_systolicController.text),
        bloodPressureDiastolic: int.tryParse(_diastolicController.text),
        heartRate:              int.tryParse(_hrController.text),
        oxygenSaturation:       double.tryParse(_spo2Controller.text),
        temperature:            double.tryParse(_tempController.text),
        followUpRecommended:    _followUpFlag,
      );

      if (!mounted) return;
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark       = Theme.of(context).brightness == Brightness.dark;
    final statusColor  = _previewStatus != null
        ? StatusUtils.statusColor(_previewStatus!)
        : Colors.transparent;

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
                Text('Add Medical Record',
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  'New record for ${widget.patient.name}'
                  '${widget.patient.age > 0 ? " · Age ${widget.patient.age}" : ""}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),

                // ── Visit details ─────────────────────────────────────────
                _SectionCard(
                  title: 'Visit Details',
                  children: [
                    _label('Visit Date *', isDark),
                    _DateTile(date: _formattedDate, onTap: _pickDate, isDark: isDark),
                    const SizedBox(height: 14),

                    _label('Record Type', isDark),
                    DropdownButtonFormField<String>(
                      value: _recordType,
                      decoration: _inputDec(context),
                      items: _recordTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setState(() => _recordType = v!),
                    ),
                    const SizedBox(height: 14),

                    _label('Record Title *', isDark),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration:
                          _inputDec(context, hint: 'e.g. Hypertension Follow-up'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Title is required'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Doctor Name *', isDark),
                    TextFormField(
                      controller: _doctorController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDec(context, hint: 'e.g. Dr. Okafor'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Doctor name is required'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Clinical Notes *', isDark),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDec(context,
                          hint: 'Observations, diagnosis, treatment…'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Notes are required'
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Vitals ────────────────────────────────────────────────
                _SectionCard(
                  title: 'Patient Vitals',
                  subtitle:
                      'Leave any field blank if not measured. '
                      'Status is automatically determined from these values'
                      '${widget.patient.age >= 65 ? " (age-adjusted for ${widget.patient.age}+)" : ""}.',
                  children: [
                    _label('Blood Pressure  (mmHg)', isDark),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _systolicController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration:
                                _inputDec(context, hint: 'Systolic'),
                            onChanged: (_) => _updatePreview(),
                            validator: (v) {
                              if (v == null || v.isEmpty) return null;
                              final n = int.tryParse(v);
                              if (n == null || n < 50 || n > 300) {
                                return '50–300';
                              }
                              return null;
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('/',
                              style: TextStyle(
                                fontSize: 22,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.black38,
                              )),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: _diastolicController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration:
                                _inputDec(context, hint: 'Diastolic'),
                            onChanged: (_) => _updatePreview(),
                            validator: (v) {
                              if (v == null || v.isEmpty) return null;
                              final n = int.tryParse(v);
                              if (n == null || n < 30 || n > 200) {
                                return '30–200';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _label('Heart Rate  (bpm)', isDark),
                    TextFormField(
                      controller: _hrController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDec(context, hint: 'e.g. 72'),
                      onChanged: (_) => _updatePreview(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = int.tryParse(v);
                        if (n == null || n < 20 || n > 250) {
                          return 'Enter 20–250';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    _label('Oxygen Saturation  (%)', isDark),
                    TextFormField(
                      controller: _spo2Controller,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: _inputDec(context, hint: 'e.g. 98.0'),
                      onChanged: (_) => _updatePreview(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = double.tryParse(v);
                        if (n == null || n < 50 || n > 100) {
                          return 'Enter 50–100';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    _label('Temperature  (°C)', isDark),
                    TextFormField(
                      controller: _tempController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: _inputDec(context, hint: 'e.g. 36.8'),
                      onChanged: (_) => _updatePreview(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        final n = double.tryParse(v);
                        if (n == null || n < 30 || n > 45) {
                          return 'Enter 30–45';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Follow-up toggle
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E1E1E)
                            : const Color(0xFFEEF2F6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SwitchListTile(
                        title: const Text('Recommend Follow-up',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text(
                            'Schedule patient for a return visit'),
                        value: _followUpFlag,
                        activeColor: const Color(0xFFF39C12),
                        onChanged: (v) {
                          setState(() => _followUpFlag = v);
                          _updatePreview();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Status preview banner ─────────────────────────────────
                if (_previewStatus != null)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: statusColor, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.monitor_heart_rounded,
                            color: statusColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Predicted Status: $_previewStatus',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                StatusUtils.statusDescription(
                                    _previewStatus!),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: statusColor.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // ── Save / Cancel ─────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveRecord,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF20A39E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white),
                          )
                        : const Text('Save Record',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _label(String text, bool isDark) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark
                  ? const Color(0xFFB0BEC5)
                  : const Color(0xFF6B7A8C),
            )),
      );

  InputDecoration _inputDec(BuildContext context, {String hint = ''}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: Colors.grey.shade500, fontWeight: FontWeight.normal),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      );
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String        title;
  final String?       subtitle;
  final List<Widget>  children;

  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!,
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey.shade500)),
            ],
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      );
}

class _DateTile extends StatelessWidget {
  final String     date;
  final VoidCallback onTap;
  final bool       isDark;

  const _DateTile({
    required this.date,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 18, color: Color(0xFF20A39E)),
              const SizedBox(width: 10),
              Text(date,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 15)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded,
                  color: Colors.grey.shade400),
            ],
          ),
        ),
      );
}
