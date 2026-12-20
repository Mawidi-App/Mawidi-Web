import 'package:flutter/material.dart';

import '../../models/clinic_model.dart';
import '../../models/user_model.dart';
import '../../services/clinic_service.dart';

class ClinicProfileScreen extends StatefulWidget {
  final UserModel user;
  final ClinicService? clinicService;

  const ClinicProfileScreen({
    super.key,
    required this.user,
    this.clinicService,
  });

  @override
  State<ClinicProfileScreen> createState() => _ClinicProfileScreenState();
}

class _ClinicProfileScreenState extends State<ClinicProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final ClinicService _clinicService;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  ClinicModel? _clinic;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _clinicService = widget.clinicService ?? ClinicService();
    _loadClinic();
  }

  Future<void> _loadClinic() async {
    final clinicId = widget.user.clinicId;

    if (clinicId == null || clinicId.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Clinic ID was not found.';
      });
      return;
    }

    try {
      final clinic = await _clinicService.getClinicById(clinicId);

      if (!mounted) return;

      if (clinic == null) {
        setState(() {
          _isLoading = false;
          _error = 'Clinic information was not found.';
        });
        return;
      }

      setState(() {
        _clinic = clinic;
        _nameController.text = clinic.name;
        _phoneController.text = clinic.phone;
        _addressController.text = clinic.address;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Failed to load clinic information.';
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate() || _clinic == null) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final updatedClinic = ClinicModel(
        id: _clinic!.id,
        name: _nameController.text.trim(),
        email: _clinic!.email,
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        managerId: _clinic!.managerId,
        isActive: _clinic!.isActive,
      );

      await _clinicService.updateClinic(updatedClinic);

      if (!mounted) return;

      setState(() {
        _clinic = updatedClinic;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clinic information updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update clinic information: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinic Profile'),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.local_hospital_outlined,
                    size: 70,
                    color: Color(0xFF0D9488),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Manage Clinic Information',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Clinic Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.local_hospital),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter clinic name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter phone number.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Clinic Address',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter clinic address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveChanges,
                    icon: _isSaving
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Save Changes',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9488),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}