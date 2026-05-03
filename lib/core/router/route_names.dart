// lib/core/router/route_names.dart
// DragonFist — Named route constants used throughout the app.
// Centralised here to avoid magic strings.

abstract final class RouteNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String teacherRegister = 'teacher-register';

  // Student routes
  static const String studentShell = 'student-shell';
  static const String studentHome = 'student-home';
  static const String studentAttendance = 'student-attendance';
  static const String studentFees = 'student-fees';
  static const String studentProfile = 'student-profile';

  // Teacher routes
  static const String teacherShell = 'teacher-shell';
  static const String teacherOverview = 'teacher-overview';
  static const String teacherStudents = 'teacher-students';
  static const String studentDetail = 'student-detail';
  static const String teacherAttendance = 'teacher-attendance';
  static const String teacherSchedule = 'teacher-schedule';
  static const String teacherSettings = 'teacher-settings';
}
