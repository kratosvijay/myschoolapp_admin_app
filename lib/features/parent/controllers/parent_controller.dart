import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/parent_service.dart';

class ParentController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final ParentService _dashboardService = Get.find<ParentService>();

  final RxBool isLoading = true.obs;

  final RxList<Student> children = <Student>[].obs;
  final RxInt selectedChildIdx = 0.obs;

  // Selected child metrics
  final RxDouble attendanceRate = 96.2.obs;
  final RxList<Homework> homeworkList = <Homework>[].obs;
  final RxList<String> examResults = <String>[
    "Mathematics: A (92/100)",
    "English Literature: B+ (86/100)",
    "Science Unit Test: A+ (48/50)"
  ].obs;

  final RxDouble feesDue = 120.0.obs;
  final RxString busTrackingStatus = "Bus BUS-104 is 1.5 miles away".obs;
  final RxList<String> schoolNotifications = <String>[
    "Parent-Teacher meeting scheduled for next Saturday.",
    "Summer vacation commences from June 15th."
  ].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    final parentId = _authService.currentUser.value?.id;
    if (schoolId == null || parentId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      children.value = await _dashboardService.getMyChildren(schoolId, parentId);
      if (children.isNotEmpty) {
        final child = children[selectedChildIdx.value];
        homeworkList.value = await _dashboardService.getChildHomework(schoolId, child.classId);
      }
    } catch (e) {
      Get.log("Error loading Parent dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void changeSelectedChild(int idx) {
    if (idx >= 0 && idx < children.length) {
      selectedChildIdx.value = idx;
      loadDashboard();
    }
  }

  // Quick Action methods
  void applyLeave() {
    Get.snackbar("Leave Request", "Submit Student Leave application form.");
  }

  void chatTeacher() {
    Get.snackbar("Inbox", "Chat dialog with Class Teacher loaded.");
  }

  void payFees() {
    Get.snackbar("Billing", "Loading Stripe/Stripe Checkout billing gateway...");
  }
}
