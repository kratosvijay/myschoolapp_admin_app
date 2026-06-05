import 'package:get/get.dart';
import '../services/super_admin_service.dart';
import '../controllers/super_admin_controller.dart';

class SuperAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SuperAdminService>(() => SuperAdminService());
    Get.lazyPut<SuperAdminController>(() => SuperAdminController());
  }
}
