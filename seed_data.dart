// seed_data.dart
// DragonFist — Seed script to populate Supabase with 1 teacher + 3 sample students.
// Run with: dart run seed_data.dart
// IMPORTANT: Set your Supabase URL and SERVICE ROLE key below (not anon key).

import 'dart:developer';
import 'package:supabase/supabase.dart'; 

const _supabaseUrl = 'https://qysugjpjwkuxesuqxsit.supabase.co'; // ← Replace if needed
const _serviceRoleKey = 'YOUR_SERVICE_ROLE_KEY';            // ← Replace (never ship this!)

Future<void> main() async {
  log('🐉 DragonFist — Seeding database...\n', name: 'Seed');

  final client = SupabaseClient(_supabaseUrl, _serviceRoleKey);

  // ── 1. Create teacher ─────────────────────────────────────────────────────
  log('Creating teacher account…', name: 'Seed');
  final teacherAuth = await client.auth.admin.createUser(
    AdminUserAttributes(
      email: 'sensei@dragonfist.com',
      password: 'DragonFist@123',
      emailConfirm: true,
    ),
  );
  final teacherId = teacherAuth.user!.id;

  await client.from('users').insert({
    'id': teacherId,
    'name': 'Sensei Chen',
    'email': 'sensei@dragonfist.com',
    'phone': '9000000001',
    'role': 'teacher',
  });

  log('✅ Teacher created: sensei@dragonfist.com / DragonFist@123\n', name: 'Seed');

  // ── 2. Create students ────────────────────────────────────────────────────
  final students = [
    {
      'name': 'Rahul Sharma',
      'email': 'rahul@dragonfist.com',
      'phone': '9876543210',
      'batch': 'morning',
      'belt_rank': 'green',
      'monthly_fee': 1500.0,
      'join_date': '2024-01-15',
    },
    {
      'name': 'Priya Patel',
      'email': 'priya@dragonfist.com',
      'phone': '9876543211',
      'batch': 'evening',
      'belt_rank': 'yellow',
      'monthly_fee': 1500.0,
      'join_date': '2024-03-01',
    },
    {
      'name': 'Arjun Nair',
      'email': 'arjun@dragonfist.com',
      'phone': '9876543212',
      'batch': 'weekend',
      'belt_rank': 'white',
      'monthly_fee': 1200.0,
      'join_date': '2025-01-10',
    },
  ];

  for (final s in students) {
    log('Creating student: ${s['name']}…', name: 'Seed');
    final authRes = await client.auth.admin.createUser(
      AdminUserAttributes(
        email: s['email'] as String,
        password: 'DragonFist@123',
        emailConfirm: true,
      ),
    );
    final uid = authRes.user!.id;

    await client.from('users').insert({
      'id': uid,
      'name': s['name'],
      'email': s['email'],
      'phone': s['phone'],
      'role': 'student',
    });

    await client.from('students').insert({
      'user_id': uid,
      'batch': s['batch'],
      'belt_rank': s['belt_rank'],
      'join_date': s['join_date'],
      'monthly_fee': s['monthly_fee'],
    });

    log('✅ ${s['name']} created: ${s['email']} / DragonFist@123', name: 'Seed');
  }

  // ── 3. Seed a class ────────────────────────────────────────────────────────
  await client.from('classes').insert({
    'batch': 'morning',
    'date': DateTime.now().add(const Duration(days: 1)).toIso8601String().split('T')[0],
    'start_time': '06:00',
    'end_time': '07:30',
    'session_type': 'regular',
    'notes': 'Warm-up + Kata practice',
    'created_by': teacherId,
  });
  log('\n✅ Sample class seeded for morning batch tomorrow.', name: 'Seed');

  // ── 4. Seed an activity ───────────────────────────────────────────────────
  await client.from('activities').insert({
    'title': 'Summer Tournament 2026',
    'description': 'Inter-school Kung-Fu sparring tournament. All belts welcome.',
    'date': DateTime.now().add(const Duration(days: 30)).toIso8601String().split('T')[0],
    'created_by': teacherId,
  });
  log('✅ Sample activity seeded.', name: 'Seed');

  log('\n🎉 Seeding complete!\n', name: 'Seed');
  log('Login credentials (all use password: DragonFist@123):', name: 'Seed');
  log('  Teacher : sensei@dragonfist.com', name: 'Seed');
  log('  Student 1: rahul@dragonfist.com', name: 'Seed');
  log('  Student 2: priya@dragonfist.com', name: 'Seed');
  log('  Student 3: arjun@dragonfist.com', name: 'Seed');
}
