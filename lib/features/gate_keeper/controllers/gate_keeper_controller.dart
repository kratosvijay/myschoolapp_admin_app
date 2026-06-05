import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/gate_keeper_service.dart';

class GateKeeperController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final GateKeeperService _dashboardService = Get.find<GateKeeperService>();

  final RxBool isLoading = true.obs;

  final RxInt studentEntries = 0.obs;
  final RxInt studentExits = 0.obs;
  final RxInt visitorLogsCount = 0.obs;

  final RxList<String> entryLogs = <String>[
    "John Doe (Student #101) - Checked IN (08:02 AM)",
    "Jane Watson (Student #102) - Checked IN (08:05 AM)",
    "Bill Gates (Visitor) - Checked IN (09:12 AM)"
  ].obs;

  final RxList<String> todayVisitors = <String>[
    "Bruce Wayne - Reason: Meeting Principal (09:30 AM)",
    "Clark Kent - Reason: Media Interview (10:15 AM)"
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
      final counts = await _dashboardService.fetchDailyCheckInCounts(schoolId);
      studentEntries.value = counts['studentEntries'] ?? 0;
      studentExits.value = counts['studentExits'] ?? 0;
      visitorLogsCount.value = counts['visitorLogs'] ?? 0;
    } catch (e) {
      Get.log("Error loading Gate Keeper dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void scanQrCode() {
    // Simulate a scanned QR payload
    Get.defaultDialog(
      title: "Simulated QR Scan",
      middleText: "Scan result: Student ID #10432 (Peter Parker)",
      textConfirm: "Log Entry",
      textCancel: "Log Exit",
      onConfirm: () {
        entryLogs.insert(0, "Peter Parker (Student #10432) - Checked IN (${DateTime.now().toString().substring(11, 16)})");
        studentEntries.value++;
        Get.back();
        Get.snackbar("Logged", "Peter Parker checked in successfully.");
      },
      onCancel: () {
        entryLogs.insert(0, "Peter Parker (Student #10432) - Checked OUT (${DateTime.now().toString().substring(11, 16)})");
        studentExits.value++;
        Get.back();
        Get.snackbar("Logged", "Peter Parker checked out successfully.");
      }
    );
  }

  void manualEntry() {
    Get.snackbar("Manual Registry", "Load manual identity override.");
  }

  void registerVisitor() {
    Get.snackbar("Visitor Management", "New visitor pass registration form opened.");
  }
}
