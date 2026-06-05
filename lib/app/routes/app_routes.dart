part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const LOGIN = _Paths.LOGIN;
  static const UNAUTHORIZED = _Paths.UNAUTHORIZED;
  static const DASHBOARD = _Paths.DASHBOARD;
  static const STUDENTS = _Paths.STUDENTS;
  static const TEACHERS = _Paths.TEACHERS;
  static const ATTENDANCE = _Paths.ATTENDANCE;
  static const HOMEWORK = _Paths.HOMEWORK;
  static const ASSIGNMENTS = _Paths.ASSIGNMENTS;

  // Role-Specific Dashboards
  static const SUPER_ADMIN_DASHBOARD = _Paths.SUPER_ADMIN_DASHBOARD;
  static const ADMIN_DASHBOARD = _Paths.ADMIN_DASHBOARD;
  static const PRINCIPAL_DASHBOARD = _Paths.PRINCIPAL_DASHBOARD;
  static const VICE_PRINCIPAL_DASHBOARD = _Paths.VICE_PRINCIPAL_DASHBOARD;
  static const OFFICE_DASHBOARD = _Paths.OFFICE_DASHBOARD;
  static const TEACHER_DASHBOARD = _Paths.TEACHER_DASHBOARD;
  static const DRIVER_DASHBOARD = _Paths.DRIVER_DASHBOARD;
  static const GATE_DASHBOARD = _Paths.GATE_DASHBOARD;
  static const PARENT_DASHBOARD = _Paths.PARENT_DASHBOARD;
}

abstract class _Paths {
  _Paths._();
  static const LOGIN = '/login';
  static const UNAUTHORIZED = '/unauthorized';
  static const DASHBOARD = '/dashboard';
  static const STUDENTS = '/students';
  static const TEACHERS = '/teachers';
  static const ATTENDANCE = '/attendance';
  static const HOMEWORK = '/homework';
  static const ASSIGNMENTS = '/assignments';

  // Role-Specific Paths
  static const SUPER_ADMIN_DASHBOARD = '/super-admin/dashboard';
  static const ADMIN_DASHBOARD = '/admin/dashboard';
  static const PRINCIPAL_DASHBOARD = '/principal/dashboard';
  static const VICE_PRINCIPAL_DASHBOARD = '/vice-principal/dashboard';
  static const OFFICE_DASHBOARD = '/office/dashboard';
  static const TEACHER_DASHBOARD = '/teacher/dashboard';
  static const DRIVER_DASHBOARD = '/driver/dashboard';
  static const GATE_DASHBOARD = '/gate/dashboard';
  static const PARENT_DASHBOARD = '/parent/dashboard';
}

