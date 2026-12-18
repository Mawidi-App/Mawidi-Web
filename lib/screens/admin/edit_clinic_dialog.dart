import 'package:flutter/material.dart';

import '../../models/clinic_model.dart';
import '../../services/clinic_service.dart';
import '../../utils/app_colors.dart';

class EditClinicDialog extends StatefulWidget {
  final ClinicModel clinic;

  const EditClinicDialog({super.key, required this.clinic});

  @override
  State<EditClinicDialog> createState() => _EditClinicDialogState();
}

class _EditClinicDialogState extends State<EditClinicDialog> {
  final _formKey = GlobalKey<FormState>();
  final _clinicService = ClinicService();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        backgroundColor: AppColors.white,

        title: const Text(
          'Edit Clinic',
          style: TextStyle(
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
                    label: 'Clinic Name',
                    icon: Icons.local_hospital_outlined,
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: widget.clinic.email,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: 'Manager Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _addressController,
                    label: 'Clinic Address',
                    icon: Icons.location_on_outlined,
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
                : const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.clinic.name);

    _phoneController = TextEditingController(text: widget.clinic.phone);

    _addressController = TextEditingController(text: widget.clinic.address);
  }

  // Text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: !_isLoading,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }

        return null;
      },
    );
  }

  // Update clinic information
  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final updatedClinic = ClinicModel(
      id: widget.clinic.id,
      name: _nameController.text.trim(),
      email: widget.clinic.email,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      managerId: widget.clinic.managerId,
      isActive: widget.clinic.isActive,
    );

    try {
      await _clinicService.updateClinic(updatedClinic);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clinic updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update clinic'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
