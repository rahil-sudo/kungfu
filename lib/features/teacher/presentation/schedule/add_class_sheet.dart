// lib/features/teacher/presentation/schedule/add_class_sheet.dart
// DragonFist — Bottom sheet to add a new scheduled class.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../providers/schedule_provider.dart';
import '../../../student/models/class_model.dart';

const _uuid = Uuid();

class AddClassSheet extends ConsumerStatefulWidget {
  const AddClassSheet({super.key});

  @override
  ConsumerState<AddClassSheet> createState() => _AddClassSheetState();
}

class _AddClassSheetState extends ConsumerState<AddClassSheet> {
  final _notesCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 19, minute: 30);
  String _batch = 'morning';
  String _sessionType = 'regular';

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
    final model = ClassModel(
      id: _uuid.v4(),
      batch: _batch,
      date: _date,
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      sessionType: _sessionType,
      notes: _notesCtrl.text.trim(),
      createdBy: uid,
    );

    final success = await ref
        .read(scheduleNotifierProvider.notifier)
        .addClass(model);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Class scheduled!'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to schedule class.'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final submitState = ref.watch(scheduleNotifierProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (ctx, ctrl) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: ctrl,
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
            Text('Schedule Class', style: AppTextStyles.headlineMedium()),
            const SizedBox(height: 20),

            // Date
            Text('Date', style: AppTextStyles.labelMedium()),
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _date = d);
              },
              child: _FieldBox(
                  child: Row(children: [
                const Icon(Icons.event,
                    color: AppColors.dragonRed, size: 18),
                const SizedBox(width: 8),
                Text(DateFormatter.dayMonthYear(_date),
                    style: AppTextStyles.bodyMedium()),
              ])),
            ),
            const SizedBox(height: 14),

            // Times row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start', style: AppTextStyles.labelMedium()),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final t = await showTimePicker(
                              context: context, initialTime: _startTime);
                          if (t != null) setState(() => _startTime = t);
                        },
                        child: _FieldBox(
                            child: Text(_formatTime(_startTime),
                                style: AppTextStyles.bodyMedium())),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('End', style: AppTextStyles.labelMedium()),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final t = await showTimePicker(
                              context: context, initialTime: _endTime);
                          if (t != null) setState(() => _endTime = t);
                        },
                        child: _FieldBox(
                            child: Text(_formatTime(_endTime),
                                style: AppTextStyles.bodyMedium())),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Batch
            Text('Batch', style: AppTextStyles.labelMedium()),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _batch,
              decoration: const InputDecoration(),
              items: ['morning', 'evening', 'weekend']
                  .map((b) => DropdownMenuItem(
                        value: b,
                        child: Text(
                            '${b[0].toUpperCase()}${b.substring(1)}'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _batch = v!),
            ),
            const SizedBox(height: 14),

            // Session type
            Text('Session Type', style: AppTextStyles.labelMedium()),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _sessionType,
              decoration: const InputDecoration(),
              items: ['regular', 'sparring', 'conditioning']
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(
                            '${s[0].toUpperCase()}${s.substring(1)}'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _sessionType = v!),
            ),
            const SizedBox(height: 14),

            CustomTextField(
              label: 'Notes (optional)',
              hint: 'Any special instructions…',
              controller: _notesCtrl,
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            CustomButton(
              label: 'Schedule Class',
              icon: Icons.add,
              onPressed: _submit,
              isLoading: submitState.isLoading,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}
