import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/doctor_model.dart';
import '../../services/doctor_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/specialties.dart';

class DoctorFormDialog extends StatefulWidget {
  final String clinicId;
  final DoctorModel? doctor;
  final DoctorService? doctorService;

  const DoctorFormDialog({
    super.key,
    required this.clinicId,
    this.doctor,
    this.doctorService,
  });

  bool get isEditing => doctor != null;

  @override
  State<DoctorFormDialog> createState() => _DoctorFormDialogState();
}

class _DoctorFormDialogState extends State<DoctorFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _feeController = TextEditingController();
  final _phoneController = TextEditingController();

  late final DoctorService _doctorService;

  String? _selectedSpecialty;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _doctorService = widget.doctorService ?? DoctorService();

    final doctor = widget.doctor;

    if (doctor != null) {
      _nameController.text = doctor.name;
      _feeController.text = doctor.consultationFee.toStringAsFixed(
        doctor.consultationFee.truncateToDouble() == doctor.consultationFee
            ? 0
            : 2,
      );
      _phoneController.text = doctor.phone;
      _selectedSpecialty = Specialties.all.contains(doctor.specialty)
          ? doctor.specialty
          : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        backgroundColor: AppColors.white,

        title: Text(
          widget.isEditing ? 'Edit Doctor' : 'Add New Doctor',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Doctor Name',
                    icon: Icons.person_outline,
                    validator: _validateName,
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedSpecialty,
                    decoration: InputDecoration(
                      labelText: 'Specialty',
                      prefixIcon: const Icon(Icons.medical_services_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: Specialties.all
                        .map(
                          (specialty) => DropdownMenuItem(
                        value: specialty,
                        child: Text(specialty),
                      ),
                    )
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (value) => setState(() => _selectedSpecialty = value),
                    validator: (value) =>
                    value == null ? 'Specialty is required' : null,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _feeController,
                    label: 'Consultation Fee',
                    icon: Icons.payments_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    validator: _validateFee,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    ],
                    validator: _validatePhone,
                  ),
                ],
              ),
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(widget.isEditing ? 'Save Changes' : 'Add Doctor'),
          ),
        ],
      ),
    );
  }

  // Text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      enabled: !_isLoading,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: validator,
    );
  }

  // Validators
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) return 'Doctor name is required';
    if (name.length < 3) return 'Name must be at least 3 characters';

    return null;
  }

  String? _validateFee(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return 'Consultation fee is required';

    final fee = double.tryParse(text);

    if (fee == null) return 'Enter a valid amount';
    if (fee <= 0) return 'Fee must be greater than 0';
    if (fee > 10000) return 'Fee is too high';

    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9]{9,15}$').hasMatch(phone)) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final fee = double.parse(_feeController.text.trim());

    try {
      if (widget.isEditing) {
        await _doctorService.updateDoctor(
          widget.doctor!.copyWith(
            name: _nameController.text.trim(),
            specialty: _selectedSpecialty,
            consultationFee: fee,
            phone: _phoneController.text.trim(),
          ),
        );
      } else {
        await _doctorService.addDoctor(
          clinicId: widget.clinicId,
          name: _nameController.text,
          specialty: _selectedSpecialty!,
          consultationFee: fee,
          phone: _phoneController.text,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Doctor updated successfully'
                : 'Doctor added successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Failed to update doctor'
                : 'Failed to add doctor',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _feeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}