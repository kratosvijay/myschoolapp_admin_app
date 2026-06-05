import 'package:get/get.dart';
import '../services/vice_principal_service.dart';
import '../controllers/vice_principal_controller.dart';

class VicePrincipalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VicePrincipalService>(() => VicePrincipalService());
    Get.lazyPut<VicePrincipalController>(() => VicePrincipalController());
  }
}
