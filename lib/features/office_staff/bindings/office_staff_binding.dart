import 'package:get/get.dart';
import '../services/office_staff_service.dart';
import '../controllers/office_staff_controller.dart';

class OfficeStaffBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OfficeStaffService>(() => OfficeStaffService());
    Get.lazyPut<OfficeStaffController>(() => OfficeStaffController());
  }
}
