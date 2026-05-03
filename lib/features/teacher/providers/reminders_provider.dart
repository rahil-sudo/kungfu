// lib/features/teacher/providers/reminders_provider.dart
// DragonFist — Placeholder reminder/notification provider.
// In production, this would call a Supabase Edge Function that sends FCM push notifications.

import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class RemindersNotifier extends StateNotifier<AsyncValue<void>> {
  RemindersNotifier() : super(const AsyncValue.data(null));

  /// Stores the notification record and would trigger FCM via Edge Function.
  Future<bool> sendReminder({
    required String targetBatch,
    required String title,
    required String body,
  }) async {
    state = const AsyncValue.loading();
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      await Supabase.instance.client.from('notifications').insert({
        'id': _uuid.v4(),
        'target_batch': targetBatch,
        'title': title,
        'body': body,
        'sent_at': DateTime.now().toIso8601String(),
        'sent_by': uid,
      });
      // TODO: Call Supabase Edge Function to send FCM push to batch
      log('Reminder sent to $targetBatch: $title', name: 'Reminders');
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      log('RemindersNotifier.sendReminder: $e', name: 'Reminders');
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final remindersNotifierProvider =
    StateNotifierProvider<RemindersNotifier, AsyncValue<void>>(
  (ref) => RemindersNotifier(),
);
