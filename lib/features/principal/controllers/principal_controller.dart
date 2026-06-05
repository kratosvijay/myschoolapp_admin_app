import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/principal_service.dart';

class PrincipalController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final PrincipalService _dashboardService = Get.find<PrincipalService>();

  final RxBool isLoading = true.obs;

  // KPI Metrics
  final RxInt totalStudents = 0.obs;
  final RxInt totalTeachers = 0.obs;
  final RxDouble todayAttendanceRate = 0.0.obs;
  final RxDouble feeCollectionTotal = 0.0.obs;
  
  // Status Observables
  final RxString busStatus = "4 Active / 0 Alerts".obs;
  final RxDouble schoolPerformance = 88.5.obs; // scale of 100
  final RxDouble teacherPerformance = 92.0.obs;

  final RxList<EventModel> upcomingEvents = <EventModel>[].obs;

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
      final kpis = await _dashboardService.fetchSchoolKPIs(schoolId);
      totalStudents.value = kpis['totalStudents'] as int;
      totalTeachers.value = kpis['totalTeachers'] as int;
      todayAttendanceRate.value = kpis['todayAttendance'] as double;
      feeCollectionTotal.value = kpis['feeCollection'] as double;

      upcomingEvents.value = await _dashboardService.fetchUpcomingEvents(schoolId);
    } catch (e) {
      Get.log("Error loading principal dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void manageAnnouncements() {
    Get.snackbar("Broadcast", "Create School-wide Announcement dialog opened.");
  }

  void exportReports() {
    Get.snackbar("Reports", "System Report generation dialog loaded.");
  }

  void openAnalytics() {
    Get.snackbar("Analytics", "Academic Performance analytics opened.");
  }
}
