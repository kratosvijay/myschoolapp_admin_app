import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/vice_principal_service.dart';

class VicePrincipalController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final VicePrincipalService _dashboardService = Get.find<VicePrincipalService>();

  final RxBool isLoading = true.obs;

  // Academic / Behavior Stats
  final RxDouble syllabusCoverage = 0.0.obs;
  final RxDouble teacherAttendance = 0.0.obs;
  final RxInt pendingLeavesCount = 0.obs;
  final RxInt studentDisciplineCount = 0.obs;

  final RxList<LeaveRequest> pendingLeaves = <LeaveRequest>[].obs;
  final RxList<String> todayTimetables = <String>[
    "Grade 10 Math: 09:00 AM - 10:00 AM (Assigned to Mr. John)",
    "Grade 11 Physics: 11:00 AM - 12:00 PM (Assigned to Mrs. Sarah)",
    "Grade 12 Chemistry: 01:00 PM - 02:00 PM (Substitute Assigned)"
  ].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      final metrics = await _dashboardService.fetchAcademicMetrics(schoolId);
      syllabusCoverage.value = metrics['syllabusCoverage'] as double;
      teacherAttendance.value = metrics['teacherAttendance'] as double;
      pendingLeavesCount.value = metrics['pendingLeaveRequests'] as int;
      studentDisciplineCount.value = metrics['studentDisciplineIssues'] as int;

      pendingLeaves.value = await _dashboardService.fetchPendingLeaves(schoolId);
    } catch (e) {
      Get.log("Error loading Vice Principal dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void manageTimetable() {
    Get.snackbar("Timetable Management", "Adjust schedule and class rosters.");
  }

  void approveLeaves() {
    Get.snackbar("Leave Approvals", "Pending leaves list loaded.");
  }

  void viewReports() {
    Get.snackbar("Academic Reports", "Download syllabus tracker & student logs.");
  }
}
