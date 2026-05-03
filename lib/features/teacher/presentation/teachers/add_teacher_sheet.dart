// lib/features/teacher/presentation/teachers/add_teacher_sheet.dart
// DragonFist — Bottom sheet form to add a new teacher to Supabase.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/teachers_list_provider.dart';

class AddTeacherSheet extends ConsumerStatefulWidget {
  const AddTeacherSheet({super.key});

  @override
  ConsumerState<AddTeacherSheet> createState() => _AddTeacherSheetState();
}

class _AddTeacherSheetState extends ConsumerState<AddTeacherSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl =
      TextEditingController(text: 'DragonFist@123');

  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      await repo.addTeacher(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        tempPassword: _passwordCtrl.text.trim(),
      );
      ref.invalidate(allTeachersProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Teacher added successfully!'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.all(20),
            children: [
              // drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.dragonRed.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.school_outlined,
                        color: AppColors.dragonRed, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text('Add Teacher', style: AppTextStyles.headlineMedium()),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'The teacher will receive login credentials via email.',
                style: AppTextStyles.bodySmall(
                    color: AppColors.darkTextSecondary),
              ),
              const SizedBox(height: 22),

              CustomTextField(
                label: 'Full Name',
                hint: 'Sensei Chen',
                controller: _nameCtrl,
                prefixIcon: Icons.person_outline,
                validator: (v) => Validators.required(v, label: 'Full Name'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: 'Email',
                hint: 'teacher@dragonfist.com',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                validator: Validators.email,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: 'Phone',
                hint: '9876543210',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: Validators.phone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: 'Temporary Password',
                hint: 'DragonFist@123',
                controller: _passwordCtrl,
                obscureText: true,
                prefixIcon: Icons.lock_outline,
                validator: (v) =>
                    Validators.minLength(v, 6, label: 'Password'),
              ),
              const SizedBox(height: 8),

              // Info banner
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.infoBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.infoBlue.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: AppColors.infoBlue, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'The teacher should change this password after first login.',
                        style: AppTextStyles.bodySmall(
                            color: AppColors.infoBlue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                label: 'Add Teacher',
                onPressed: _submit,
                isLoading: _loading,
                icon: Icons.school_outlined,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
