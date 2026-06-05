import 'dart:async';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/driver_service.dart';

class DriverController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final DriverService _dashboardService = Get.find<DriverService>();

  final RxBool isLoading = true.obs;
  final Rxn<Vehicle> assignedVehicle = Rxn<Vehicle>();

  // Route details
  final RxString assignedRouteName = "Route #12: North Residential Loop".obs;
  final RxList<String> todayTrips = <String>[
    "Morning Pickup (07:00 AM - 08:15 AM) - Completed",
    "Evening Drop-off (03:30 PM - 04:45 PM) - Pending"
  ].obs;

  final RxList<String> assignedStudents = <String>[
    "Peter Parker - Grade 10 (Stop 1)",
    "Harry Osborn - Grade 10 (Stop 2)",
    "Gwen Stacy - Grade 11 (Stop 3)",
    "Mary Jane - Grade 12 (Stop 4)"
  ].obs;

  // GPS and Trip State
  final RxString tripState = "Not Started".obs; // "Not Started", "Active", "Completed"
  final RxDouble currentLat = 40.7128.obs;
  final RxDouble currentLng = (-74.0060).obs;
  
  Timer? _gpsTimer;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  @override
  void onClose() {
    _gpsTimer?.cancel();
    super.onClose();
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    final driverId = _authService.currentUser.value?.id;
    if (schoolId == null || driverId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      assignedVehicle.value = await _dashboardService.getDriverVehicle(schoolId, driverId);
    } catch (e) {
      Get.log("Error loading driver dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void startRoute() {
    if (tripState.value == "Active") {
      Get.snackbar("Warning", "Route is already running.");
      return;
    }

    tripState.value = "Active";
    Get.snackbar("Route Status", "Route has started. Live GPS location sharing is now active.");

    // Start simulated GPS movement
    _gpsTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      currentLat.value += 0.0005;
      currentLng.value += 0.0003;
      final vehId = assignedVehicle.value?.id ?? 'v1';
      final schoolId = _authService.schoolId ?? 's1';
      await _dashboardService.updateDriverLocation(vehId, schoolId, currentLat.value, currentLng.value);
    });
  }

  void endRoute() {
    if (tripState.value != "Active") {
      Get.snackbar("Warning", "No active route to end.");
      return;
    }

    _gpsTimer?.cancel();
    tripState.value = "Completed";
    Get.snackbar("Route Status", "Route has finished. GPS stream stopped.");
  }

  void updateStatus(String status) {
    Get.snackbar("Transit Update", "Vehicle Status updated to: $status");
  }
}
