import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../services/clinic_service.dart';

import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddClinicDialog extends StatefulWidget {
  const AddClinicDialog({super.key});

  @override
  State<AddClinicDialog> createState() => _AddClinicDialogState();
}

class _AddClinicDialogState extends State<AddClinicDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final _clinicService = ClinicService();

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        backgroundColor: AppColors.white,

        title: const Text(
          'إضافة عيادة جديدة',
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
                    label: 'اسم العيادة',
                    icon: Icons.local_hospital_outlined,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _emailController,
                    label: 'بريد المدير الإلكتروني',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _phoneController,
                    label: 'رقم الهاتف',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _addressController,
                    label: 'عنوان العيادة',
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
                : const Text('إنشاء العيادة'),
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
          return 'حقل "$label" مطلوب';
        }

        if (keyboardType == TextInputType.emailAddress &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
          return 'أدخل بريداً إلكترونياً صحيحاً';
        }

        return null;
      },
    );
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      final password = await _clinicService.createClinic(
        name: _nameController.text.trim(),
        email: email,
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (!mounted) return;

      await _showCredentialsDialog(email, password);

      if (!mounted) return;

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'فشل إنشاء حساب العيادة';

      if (e.code == 'email-already-in-use') {
        message = 'هذا البريد الإلكتروني مسجّل بالفعل';
      } else if (e.code == 'invalid-email') {
        message = 'بريد إلكتروني غير صالح';
      } else if (e.code == 'network-request-failed') {
        message = 'تحقق من اتصال الإنترنت';
      }

      _showError(message);
    } catch (e) {
      if (!mounted) return;

      _showError(
        'تعذر تأكيد إنشاء العيادة. '
        'تحقق من قائمة العيادات قبل إعادة المحاولة.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Show generated manager credentials
  Future<void> _showCredentialsDialog(String email, String password) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: AppColors.white,

            title: const Text(
              'تم إنشاء العيادة بنجاح',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 50),

                const SizedBox(height: 20),

                const Text('بريد المدير الإلكتروني'),

                SelectableText(
                  email,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                const Text('كلمة المرور المُنشأة'),

                SelectableText(
                  password,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'احفظ هذه البيانات بأمان. '
                  'لن تظهر كلمة المرور مرة أخرى.',
                  style: TextStyle(color: Colors.orange),
                ),
              ],
            ),

            actions: [
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: 'Email: $email\nPassword: $password'),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('نسخ البيانات'),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('تم'),
              ),
            ],
          ),
        );
      },
    );
  }

  // Show error message
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
