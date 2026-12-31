import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/doctor_model.dart';
import '../../services/cloudinary_service.dart';
import '../../services/doctor_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/specialties.dart';
import '../../utils/specialty_icons.dart';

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
  final _cloudinaryService = CloudinaryService();

  String? _selectedSpecialty;
  String? _photoUrl;
  bool _isLoading = false;
  bool _isUploadingPhoto = false;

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
      _photoUrl = doctor.photoUrl;
    }
  }

  Future<void> _pickPhoto() async {
    setState(() => _isUploadingPhoto = true);

    try {
      final url = await _cloudinaryService.pickAndUploadImage();
      if (url != null) setState(() => _photoUrl = url);
    } catch (e) {
      if (!mounted) return;

      final message = e is StateError ? e.message : 'تعذر رفع الصورة: $e';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        backgroundColor: AppColors.white,

        title: Text(
          widget.isEditing ? 'تعديل الطبيب' : 'إضافة طبيب جديد',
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
                  Center(child: _buildPhotoPicker()),

                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: _nameController,
                    label: 'اسم الطبيب',
                    validator: _validateName,
                  ),

                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedSpecialty,
                    decoration: InputDecoration(
                      labelText: 'التخصص',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: Specialties.all
                        .map(
                          (specialty) => DropdownMenuItem(
                        value: specialty,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(specialtyIcon(specialty), size: 17, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(specialty),
                          ],
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (value) => setState(() => _selectedSpecialty = value),
                    validator: (value) =>
                    value == null ? 'التخصص مطلوب' : null,
                  ),

                  const SizedBox(height: 14),

                  _buildTextField(
                    controller: _feeController,
                    label: 'رسوم الكشف (₪)',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    validator: _validateFee,
                  ),

                  const SizedBox(height: 14),

                  _buildTextField(
                    controller: _phoneController,
                    label: 'رقم الهاتف',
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
            child: const Text('إلغاء'),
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
                : Text(widget.isEditing ? 'حفظ التغييرات' : 'إضافة طبيب'),
          ),
        ],
      ),
    );
  }

  // Text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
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
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }

  // Photo picker avatar
  Widget _buildPhotoPicker() {
    return GestureDetector(
      onTap: _isLoading || _isUploadingPhoto ? null : _pickPhoto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.secondary,
            backgroundImage: _photoUrl != null && _photoUrl!.isNotEmpty
                ? NetworkImage(_photoUrl!)
                : null,
            child: _isUploadingPhoto
                ? const CircularProgressIndicator(strokeWidth: 2)
                : (_photoUrl == null || _photoUrl!.isEmpty)
                ? const Icon(Icons.person_outline, size: 40, color: AppColors.primaryDark)
                : null,
          ),
          Positioned(
            bottom: -2,
            left: -2,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_outlined, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Validators
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) return 'اسم الطبيب مطلوب';
    if (name.length < 3) return 'يجب أن يتكون الاسم من 3 أحرف على الأقل';

    return null;
  }

  String? _validateFee(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return 'رسوم الكشف مطلوبة';

    final fee = double.tryParse(text);

    if (fee == null) return 'أدخل مبلغاً صحيحاً';
    if (fee <= 0) return 'يجب أن تكون الرسوم أكبر من 0';
    if (fee > 10000) return 'الرسوم مرتفعة جداً';

    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) return 'رقم الهاتف مطلوب';
    if (!RegExp(r'^\+?[0-9]{9,15}$').hasMatch(phone)) {
      return 'أدخل رقم هاتف صحيح';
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
            photoUrl: _photoUrl ?? _cloudinaryService.defaultAvatarUrl,
          ),
        );
      } else {
        await _doctorService.addDoctor(
          clinicId: widget.clinicId,
          name: _nameController.text,
          specialty: _selectedSpecialty!,
          consultationFee: fee,
          phone: _phoneController.text,
          photoUrl: _photoUrl ?? _cloudinaryService.defaultAvatarUrl,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'تم تحديث بيانات الطبيب بنجاح'
                : 'تم إضافة الطبيب بنجاح',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      final fallback = widget.isEditing
          ? 'فشل تحديث بيانات الطبيب'
          : 'فشل إضافة الطبيب';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$fallback: $e'), backgroundColor: Colors.red),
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