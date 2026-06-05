import 'package:get/get.dart';
import '../services/driver_service.dart';
import '../controllers/driver_controller.dart';

class DriverBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverService>(() => DriverService());
    Get.lazyPut<DriverController>(() => DriverController());
  }
}
