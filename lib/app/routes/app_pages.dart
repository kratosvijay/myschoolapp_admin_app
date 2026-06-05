import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../modules/dashboard/dashboard_binding.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/auth/login_binding.dart';
import '../modules/auth/login_view.dart';

// Role-specific Feature Imports
import '../../features/super_admin/bindings/super_admin_binding.dart';
import '../../features/super_admin/views/super_admin_view.dart';
import '../../features/principal/bindings/principal_binding.dart';
import '../../features/principal/views/principal_view.dart';
import '../../features/vice_principal/bindings/vice_principal_binding.dart';
import '../../features/vice_principal/views/vice_principal_view.dart';
import '../../features/office_staff/bindings/office_staff_binding.dart';
import '../../features/office_staff/views/office_staff_view.dart';
import '../../features/teacher/bindings/teacher_dashboard_binding.dart';
import '../../features/teacher/views/teacher_dashboard_view.dart';
import '../../features/driver/bindings/driver_binding.dart';
import '../../features/driver/views/driver_view.dart';
import '../../features/gate_keeper/bindings/gate_keeper_binding.dart';
import '../../features/gate_keeper/views/gate_keeper_view.dart';
import '../../features/parent/bindings/parent_binding.dart';
import '../../features/parent/views/parent_view.dart';
import '../../features/admin/bindings/admin_binding.dart';
import '../../features/admin/views/admin_view.dart';

part 'app_routes.dart';

class RoleGuard extends GetMiddleware {
  final List<UserRole> allowedRoles;

  RoleGuard({required this.allowedRoles});

  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<FirebaseAuthService>();

    if (!authService.isAuthenticated) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    final role = authService.userRole;
    if (role == null || !allowedRoles.contains(role)) {
      return const RouteSettings(name: Routes.UNAUTHORIZED);
    }

    return null;
  }
}

class DashboardRedirectMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<FirebaseAuthService>();

    if (!authService.isAuthenticated) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    final role = authService.userRole;
    if (role != null) {
      switch (role) {
        case UserRole.superAdmin:
          return const RouteSettings(name: Routes.SUPER_ADMIN_DASHBOARD);
        case UserRole.admin:
          return const RouteSettings(name: Routes.ADMIN_DASHBOARD);
        case UserRole.principal:
          return const RouteSettings(name: Routes.PRINCIPAL_DASHBOARD);
        case UserRole.vicePrincipal:
          return const RouteSettings(name: Routes.VICE_PRINCIPAL_DASHBOARD);
        case UserRole.officeStaff:
          return const RouteSettings(name: Routes.OFFICE_DASHBOARD);
        case UserRole.teacher:
          return const RouteSettings(name: Routes.TEACHER_DASHBOARD);
        case UserRole.driver:
          return const RouteSettings(name: Routes.DRIVER_DASHBOARD);
        case UserRole.gateKeeper:
          return const RouteSettings(name: Routes.GATE_DASHBOARD);
        case UserRole.parent:
          return const RouteSettings(name: Routes.PARENT_DASHBOARD);
      }
    }

    return const RouteSettings(name: Routes.UNAUTHORIZED);
  }
}

class AppPages {
  AppPages._();

  static const INITIAL = Routes.DASHBOARD;

  static final routes = [
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.UNAUTHORIZED,
      page: () => const UnauthorizedScreen(),
    ),
    GetPage(
      name: _Paths.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      middlewares: [
        DashboardRedirectMiddleware(),
      ],
    ),
    GetPage(
      name: _Paths.SUPER_ADMIN_DASHBOARD,
      page: () => const SuperAdminView(),
      binding: SuperAdminBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.superAdmin]),
      ],
    ),
    GetPage(
      name: _Paths.ADMIN_DASHBOARD,
      page: () => const AdminView(),
      binding: AdminBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.admin]),
      ],
    ),
    GetPage(
      name: _Paths.PRINCIPAL_DASHBOARD,
      page: () => const PrincipalView(),
      binding: PrincipalBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.principal]),
      ],
    ),
    GetPage(
      name: _Paths.VICE_PRINCIPAL_DASHBOARD,
      page: () => const VicePrincipalView(),
      binding: VicePrincipalBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.vicePrincipal]),
      ],
    ),
    GetPage(
      name: _Paths.OFFICE_DASHBOARD,
      page: () => const OfficeStaffView(),
      binding: OfficeStaffBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.officeStaff]),
      ],
    ),
    GetPage(
      name: _Paths.TEACHER_DASHBOARD,
      page: () => const TeacherDashboardView(),
      binding: TeacherDashboardBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.teacher]),
      ],
    ),
    GetPage(
      name: _Paths.DRIVER_DASHBOARD,
      page: () => const DriverView(),
      binding: DriverBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.driver]),
      ],
    ),
    GetPage(
      name: _Paths.GATE_DASHBOARD,
      page: () => const GateKeeperView(),
      binding: GateKeeperBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.gateKeeper]),
      ],
    ),
    GetPage(
      name: _Paths.PARENT_DASHBOARD,
      page: () => const ParentView(),
      binding: ParentBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [UserRole.parent]),
      ],
    ),

    GetPage(
      name: _Paths.STUDENTS,
      page: () => const StudentMgmtScreen(),
      binding: StudentMgmtBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [
          UserRole.superAdmin,
          UserRole.admin,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.officeStaff,
        ]),
      ],
    ),
    GetPage(
      name: _Paths.TEACHERS,
      page: () => const TeacherMgmtScreen(),
      binding: TeacherMgmtBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [
          UserRole.superAdmin,
          UserRole.admin,
          UserRole.principal,
          UserRole.vicePrincipal,
        ]),
      ],
    ),
    GetPage(
      name: _Paths.ATTENDANCE,
      page: () => const AttendanceScreen(),
      binding: AttendanceBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [
          UserRole.superAdmin,
          UserRole.admin,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.teacher,
        ]),
      ],
    ),
    GetPage(
      name: _Paths.HOMEWORK,
      page: () => const HomeworkScreen(),
      binding: HomeworkBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [
          UserRole.superAdmin,
          UserRole.admin,
          UserRole.principal,
          UserRole.vicePrincipal,
          UserRole.teacher,
        ]),
      ],
    ),
    GetPage(
      name: _Paths.ASSIGNMENTS,
      page: () => const TeacherAssignmentScreen(),
      binding: TeacherAssignmentBinding(),
      middlewares: [
        RoleGuard(allowedRoles: [
          UserRole.superAdmin,
          UserRole.admin,
          UserRole.principal,
          UserRole.vicePrincipal,
        ]),
      ],
    ),
  ];
}

class UnauthorizedScreen extends StatelessWidget { const UnauthorizedScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Unauthorized"))); }
class StudentMgmtScreen extends StatelessWidget { const StudentMgmtScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Student Management"))); }
class StudentMgmtBinding extends Bindings { @override void dependencies() {} }
class TeacherMgmtScreen extends StatelessWidget { const TeacherMgmtScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Teacher Management"))); }
class TeacherMgmtBinding extends Bindings { @override void dependencies() {} }
class AttendanceController extends GetxController {
  final RxString selectedClass = 'Grade 10 - Section A'.obs;
  final List<String> classesList = ['Grade 10 - Section A', 'Grade 11 - Section B', 'Grade 12 - Section C'];
  
  final RxList<Map<String, dynamic>> students = <Map<String, dynamic>>[
    {'roll': '101', 'name': 'Alexander Wright', 'status': 'present'},
    {'roll': '102', 'name': 'Charlotte Davis', 'status': 'present'},
    {'roll': '103', 'name': 'Daniel Green', 'status': 'absent'},
    {'roll': '104', 'name': 'Emma Martinez', 'status': 'present'},
    {'roll': '105', 'name': 'James Taylor', 'status': 'late'},
    {'roll': '106', 'name': 'Sophia Wilson', 'status': 'present'},
    {'roll': '107', 'name': 'William Anderson', 'status': 'absent'},
  ].obs;

  void toggleStatus(int index, String status) {
    var updated = Map<String, dynamic>.from(students[index]);
    updated['status'] = status;
    students[index] = updated;
  }

  void submitAttendance() {
    Get.defaultDialog(
      title: "Success",
      middleText: "Attendance for ${selectedClass.value} submitted successfully!",
      textConfirm: "OK",
      confirmTextColor: Colors.white,
      buttonColor: Colors.indigo,
      onConfirm: () {
        Get.back();
        Get.back();
      },
    );
  }
}

class AttendanceScreen extends GetView<AttendanceController> {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.indigo;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Date:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(todayStr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    Obx(() {
                      final list = controller.students;
                      final present = list.where((s) => s['status'] == 'present').length;
                      final late = list.where((s) => s['status'] == 'late').length;
                      final absent = list.where((s) => s['status'] == 'absent').length;

                      return Row(
                        children: [
                          _buildStatChip('P: $present', Colors.green),
                          const SizedBox(width: 8),
                          _buildStatChip('L: $late', Colors.orange),
                          const SizedBox(width: 8),
                          _buildStatChip('A: $absent', Colors.red),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Select Class: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                        initialValue: controller.selectedClass.value,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: controller.classesList.map((c) {
                          return DropdownMenuItem(value: c, child: Text(c));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) controller.selectedClass.value = val;
                        },
                      )),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Student Register', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(() {
                return ListView.builder(
                  itemCount: controller.students.length,
                  itemBuilder: (context, index) {
                    final student = controller.students[index];
                    final name = student['name'] ?? '';
                    final roll = student['roll'] ?? '';
                    final status = student['status'] ?? 'present';

                    Color statusColor;
                    if (status == 'present') {
                      statusColor = Colors.green;
                    } else if (status == 'late') {
                      statusColor = Colors.orange;
                    } else {
                      statusColor = Colors.red;
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: primaryColor.withValues(alpha: 0.1),
                          child: Text(roll, style: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text('Status: ${status.toUpperCase()}', style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildActionButton(index, 'P', 'present', status == 'present', Colors.green),
                            const SizedBox(width: 6),
                            _buildActionButton(index, 'L', 'late', status == 'late', Colors.orange),
                            const SizedBox(width: 6),
                            _buildActionButton(index, 'A', 'absent', status == 'absent', Colors.red),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () => controller.submitAttendance(),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('SUBMIT ATTENDANCE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildStatChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildActionButton(int index, String label, String value, bool isSelected, Color color) {
    return InkWell(
      onTap: () => controller.toggleStatus(index, value),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AttendanceController());
  }
}

class HomeworkController extends GetxController {
  final RxString selectedClass = 'Grade 10 - Section A'.obs;
  final RxString selectedSubject = 'Mathematics'.obs;
  
  final List<String> classesList = ['Grade 10 - Section A', 'Grade 11 - Section B', 'Grade 12 - Section C'];
  final List<String> subjectsList = ['Mathematics', 'Physics', 'Chemistry', 'English', 'History'];

  final titleController = TextEditingController();
  final descController = TextEditingController();
  final Rx<DateTime> dueDate = DateTime.now().add(const Duration(days: 1)).obs;

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    super.onClose();
  }

  void submitHomework() {
    final title = titleController.text.trim();
    final desc = descController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields before publishing.");
      return;
    }

    Get.defaultDialog(
      title: "Success",
      middleText: "Homework assignment '$title' published successfully!",
      textConfirm: "OK",
      confirmTextColor: Colors.white,
      buttonColor: Colors.indigo,
      onConfirm: () {
        Get.back();
        Get.back();
      },
    );
  }
}

class HomeworkScreen extends GetView<HomeworkController> {
  const HomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.indigo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Homework', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Publish New Assignment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Fill in the details below to notify class parents.', style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: controller.selectedClass.value,
              decoration: const InputDecoration(
                labelText: 'Target Class Group',
                border: OutlineInputBorder(),
              ),
              items: controller.classesList.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) controller.selectedClass.value = val;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: controller.selectedSubject.value,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
              items: controller.subjectsList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) {
                if (val != null) controller.selectedSubject.value = val;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.titleController,
              decoration: const InputDecoration(
                labelText: 'Assignment Title',
                hintText: 'e.g. Algebra Exercise 5.2',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Instructions / Task Description',
                hintText: 'List exercises, page numbers, or submission criteria...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: primaryColor),
                title: const Text('Submission Due Date'),
                subtitle: Obx(() => Text(controller.dueDate.value.toIso8601String().substring(0, 10), style: const TextStyle(fontWeight: FontWeight.bold))),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.dueDate.value,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      controller.dueDate.value = picked;
                    }
                  },
                  child: const Text('SELECT', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => controller.submitHomework(),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('PUBLISH ASSIGNMENT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeworkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeworkController());
  }
}
class TeacherAssignmentScreen extends StatelessWidget { const TeacherAssignmentScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Teacher Assignment"))); }
class TeacherAssignmentBinding extends Bindings { @override void dependencies() {} }
