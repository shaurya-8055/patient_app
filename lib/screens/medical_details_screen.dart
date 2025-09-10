import 'package:flutter/material.dart';
import '../models/patient_profile.dart';
import '../services/supabase_patient_profile_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class MedicalDetailsScreen extends StatefulWidget {
  final PatientProfile profile;

  const MedicalDetailsScreen({super.key, required this.profile});

  @override
  State<MedicalDetailsScreen> createState() => _MedicalDetailsScreenState();
}

class _MedicalDetailsScreenState extends State<MedicalDetailsScreen> {
  final _allergyController = TextEditingController();
  final _medicationController = TextEditingController();
  final _medicalConditionController = TextEditingController();
  final _notesController = TextEditingController();

  List<String> _allergies = [];
  List<String> _medications = [];
  Map<String, dynamic> _medicalHistory = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMedicalData();
  }

  @override
  void dispose() {
    _allergyController.dispose();
    _medicationController.dispose();
    _medicalConditionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadMedicalData() {
    setState(() {
      _allergies = List<String>.from(widget.profile.allergies);
      _medications = List<String>.from(widget.profile.medications);
      _medicalHistory = Map<String, dynamic>.from(
        widget.profile.medicalHistory,
      );
      _notesController.text = _medicalHistory['notes'] ?? '';
    });
  }

  Future<void> _saveMedicalData() async {
    setState(() => _isLoading = true);

    try {
      // Update medical history with notes
      final updatedMedicalHistory = Map<String, dynamic>.from(_medicalHistory);
      updatedMedicalHistory['notes'] = _notesController.text.trim();
      updatedMedicalHistory['lastUpdated'] = DateTime.now().toIso8601String();

      final updatedProfile = widget.profile.copyWith(
        allergies: _allergies,
        medications: _medications,
        medicalHistory: updatedMedicalHistory,
      );

      final success = await PatientProfileService.savePatientProfile(
        updatedProfile,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medical details saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(updatedProfile);
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addAllergy() {
    final allergy = _allergyController.text.trim();
    if (allergy.isNotEmpty && !_allergies.contains(allergy)) {
      setState(() {
        _allergies.add(allergy);
        _allergyController.clear();
      });
    }
  }

  void _removeAllergy(String allergy) {
    setState(() {
      _allergies.remove(allergy);
    });
  }

  void _addMedication() {
    final medication = _medicationController.text.trim();
    if (medication.isNotEmpty && !_medications.contains(medication)) {
      setState(() {
        _medications.add(medication);
        _medicationController.clear();
      });
    }
  }

  void _removeMedication(String medication) {
    setState(() {
      _medications.remove(medication);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Medical Details'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveMedicalData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Allergies Section
            _buildSectionCard(
              'Allergies',
              Icons.warning_amber_rounded,
              Colors.orange,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _allergyController,
                          labelText: 'Add Allergy',
                          hintText: 'e.g., Peanuts, Dust, etc.',
                          prefixIcon: Icons.add_circle_outline,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addAllergy,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_allergies.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'No allergies recorded',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allergies.map((allergy) {
                        return Chip(
                          label: Text(allergy),
                          deleteIcon: const Icon(Icons.close, size: 18),
                          onDeleted: () => _removeAllergy(allergy),
                          backgroundColor: Colors.orange[50],
                          deleteIconColor: Colors.orange[700],
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Current Medications Section
            _buildSectionCard(
              'Current Medications',
              Icons.medication,
              Colors.blue,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _medicationController,
                          labelText: 'Add Medication',
                          hintText: 'e.g., Aspirin 100mg, Metformin, etc.',
                          prefixIcon: Icons.add_circle_outline,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addMedication,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_medications.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'No current medications',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _medications.map((medication) {
                        return Chip(
                          label: Text(medication),
                          deleteIcon: const Icon(Icons.close, size: 18),
                          onDeleted: () => _removeMedication(medication),
                          backgroundColor: Colors.blue[50],
                          deleteIconColor: Colors.blue[700],
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Medical Notes Section
            _buildSectionCard(
              'Medical Notes',
              Icons.note_alt,
              Colors.teal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Additional medical information, conditions, or notes:',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Enter any additional medical information...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Save Medical Details',
                onPressed: _isLoading ? null : () => _saveMedicalData(),
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    IconData icon,
    Color color, {
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
