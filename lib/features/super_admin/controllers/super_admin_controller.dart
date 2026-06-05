import 'package:get/get.dart';
import '../services/super_admin_service.dart';


class SuperAdminController extends GetxController {
  final SuperAdminService _dashboardService = Get.find<SuperAdminService>();

  final RxBool isLoading = true.obs;

  // KPI Metrics
  final RxInt totalSchools = 0.obs;
  final RxInt activeSchools = 0.obs;
  final RxDouble globalRevenue = 0.0.obs;
  final RxInt totalStudents = 0.obs;
  final RxInt totalTeachers = 0.obs;
  final RxDouble systemHealth = 0.0.obs;

  final RxList<String> recentSchools = <String>[
    "Greenwood High Academy (Active - Premium)",
    "Saint Jude International (Active - Standard)",
    "Oakridge STEM School (Suspended - Overdue)"
  ].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      isLoading.value = true;
      final kpis = await _dashboardService.fetchGlobalKPIs();
      totalSchools.value = kpis['totalSchools'] as int;
      activeSchools.value = kpis['activeSchools'] as int;
      globalRevenue.value = kpis['globalRevenue'] as double;
      totalStudents.value = kpis['totalStudents'] as int;
      totalTeachers.value = kpis['totalTeachers'] as int;
      systemHealth.value = kpis['systemHealth'] as double;
    } catch (e) {
      Get.log("Error loading Super Admin dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void createSchool() {
    Get.snackbar("School Creator", "Launch new tenant provisioning wizard.");
  }

  void suspendSchool() {
    Get.snackbar("School Operations", "Tenant suspension/activation dialog opened.");
  }

  void manageSubscriptions() {
    Get.snackbar("Subscription Billing", "Stripe Connect plans portal loaded.");
  }
}
