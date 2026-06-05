import 'package:get/get.dart';
import '../services/principal_service.dart';
import '../controllers/principal_controller.dart';

class PrincipalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PrincipalService>(() => PrincipalService());
    Get.lazyPut<PrincipalController>(() => PrincipalController());
  }
}
