// lib/features/teacher/presentation/students/add_student_sheet.dart
// DragonFist — Bottom sheet form to add a new student to Supabase.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../providers/all_students_provider.dart';
import '../../providers/teacher_provider.dart';

class AddStudentSheet extends ConsumerStatefulWidget {
  const AddStudentSheet({super.key});

  @override
  ConsumerState<AddStudentSheet> createState() => _AddStudentSheetState();
}

class _AddStudentSheetState extends ConsumerState<AddStudentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();

  String _batch = 'morning';
  String _beltRank = 'white';
  DateTime _joinDate = DateTime.now();
  bool _loading = false;

  static const _batches = ['morning', 'evening', 'weekend'];
  static const _belts = [
    'white', 'yellow', 'orange', 'green', 'blue', 'brown', 'black'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(teacherRepositoryProvider);
      await repo.addStudent(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        batch: _batch,
        beltRank: _beltRank,
        joinDate: _joinDate,
        monthlyFee: double.tryParse(_feeCtrl.text) ?? 0,
      );
      ref.invalidate(allStudentsProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student added successfully!'),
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
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkCard
              : Colors.white,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.all(20),
            children: [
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
              Text('Add Student', style: AppTextStyles.headlineMedium()),
              const SizedBox(height: 20),

              CustomTextField(
                label: 'Full Name',
                hint: 'John Doe',
                controller: _nameCtrl,
                prefixIcon: Icons.person_outline,
                validator: (v) => Validators.required(v, label: 'Full Name'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Email',
                hint: 'john@example.com',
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
                label: 'Monthly Fee (₹)',
                hint: '1500',
                controller: _feeCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.account_balance_wallet_outlined,
                validator: Validators.positiveNumber,
              ),
              const SizedBox(height: 14),

              // Batch dropdown
              Text('Batch', style: AppTextStyles.labelMedium()),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _batch,
                decoration: const InputDecoration(),
                items: _batches
                    .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(
                              '${b[0].toUpperCase()}${b.substring(1)}'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _batch = v!),
              ),
              const SizedBox(height: 14),

              // Belt rank dropdown
              Text('Belt Rank', style: AppTextStyles.labelMedium()),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _beltRank,
                decoration: const InputDecoration(),
                items: _belts
                    .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(
                              '${b[0].toUpperCase()}${b.substring(1)} Belt'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _beltRank = v!),
              ),
              const SizedBox(height: 14),

              // Join date
              Text('Join Date', style: AppTextStyles.labelMedium()),
              const SizedBox(height: 6),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _joinDate,
                    firstDate: DateTime(2015),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _joinDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkCard
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppColors.dragonRed),
                      const SizedBox(width: 12),
                      Text(DateFormatter.dayMonthYear(_joinDate),
                          style: AppTextStyles.bodyMedium()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                label: 'Add Student',
                onPressed: _submit,
                isLoading: _loading,
                icon: Icons.person_add_outlined,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
