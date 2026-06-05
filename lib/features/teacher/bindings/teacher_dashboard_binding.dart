import 'package:get/get.dart';
import '../services/teacher_dashboard_service.dart';
import '../controllers/teacher_dashboard_controller.dart';

class TeacherDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeacherDashboardService>(() => TeacherDashboardService());
    Get.lazyPut<TeacherDashboardController>(() => TeacherDashboardController());
  }
}
