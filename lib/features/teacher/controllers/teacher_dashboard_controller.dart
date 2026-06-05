import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../../../app/routes/app_pages.dart';
import '../services/teacher_dashboard_service.dart';

class TeacherDashboardController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final TeacherDashboardService _dashboardService = Get.find<TeacherDashboardService>();

  final RxBool isLoading = true.obs;
  
  // Navigation
  final RxInt currentTabIndex = 0.obs;
  
  // Theme state
  final RxBool isDarkTheme = false.obs;
  
  // Data Observables
  final RxList<ClassModel> myClasses = <ClassModel>[].obs;
  final RxList<Timetable> todayTimetable = <Timetable>[].obs;
  final RxInt attendancePendingCount = 3.obs;
  final RxInt homeworkPendingCount = 2.obs;
  final RxList<Exam> upcomingExams = <Exam>[].obs;
  
  // Timetable Day Filter
  final List<String> weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  final RxString selectedTimetableDay = 'Monday'.obs;

  // Parent Messages
  final RxList<Map<String, String>> parentMessages = <Map<String, String>>[
    {
      "sender": "Parent of John Doe",
      "message": "Is John doing fine in Math? His recent tests were low.",
      "time": "10:30 AM",
      "reply": ""
    },
    {
      "sender": "Parent of Jane Smith",
      "message": "Jane will be late today due to a dental checkup.",
      "time": "Yesterday",
      "reply": "Noted. Thanks for informing."
    },
    {
      "sender": "Parent of David Lee",
      "message": "Can we meet tomorrow after school hours to discuss his progress?",
      "time": "2 days ago",
      "reply": ""
    }
  ].obs;

  // Notifications
  final RxList<String> notifications = <String>[
    "Staff meeting today at 3:00 PM in Conference Room.",
    "Submit final marks sheet by Friday.",
    "Sports Day coordination meeting scheduled for Monday."
  ].obs;

  @override
  void onInit() {
    super.onInit();
    isDarkTheme.value = Get.isDarkMode;
    selectedTimetableDay.value = _currentDayName;
    loadDashboard();
  }

  String get _currentDayName {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final weekday = DateTime.now().weekday; // 1 = Monday, 7 = Sunday
    if (weekday > 6) return 'Monday';
    return days[weekday - 1];
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void selectTimetableDay(String day) {
    selectedTimetableDay.value = day;
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    final teacherId = _authService.currentUser.value?.id;
    if (schoolId == null || teacherId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      myClasses.value = await _dashboardService.getMyClasses(schoolId, teacherId);
      todayTimetable.value = await _dashboardService.getTodayTimetable(schoolId, teacherId);
      upcomingExams.value = await _dashboardService.getUpcomingExams(schoolId);
    } catch (e) {
      Get.log("Error loading teacher dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void markAttendance() {
    Get.toNamed(Routes.ATTENDANCE);
  }

  void addHomework() {
    Get.toNamed(Routes.HOMEWORK);
  }

  void enterMarks() {
    Get.snackbar("Marks Entry", "Marks register loaded.");
  }

  void sendNotification() {
    Get.snackbar("Notifications", "Compose notification dialog opened.");
  }

  void replyToParentMessage(int index, String reply) {
    if (reply.trim().isNotEmpty) {
      var updated = Map<String, String>.from(parentMessages[index]);
      updated['reply'] = reply.trim();
      parentMessages[index] = updated;
      Get.snackbar("Success", "Reply sent to ${updated['sender']}");
    }
  }

  void toggleTheme() {
    if (Get.isDarkMode) {
      Get.changeThemeMode(ThemeMode.light);
      isDarkTheme.value = false;
    } else {
      Get.changeThemeMode(ThemeMode.dark);
      isDarkTheme.value = true;
    }
    Get.snackbar("Theme Changed", "Switched application color scheme.");
  }
}
