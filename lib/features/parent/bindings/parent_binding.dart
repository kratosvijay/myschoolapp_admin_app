import 'package:get/get.dart';
import '../services/parent_service.dart';
import '../controllers/parent_controller.dart';

class ParentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParentService>(() => ParentService());
    Get.lazyPut<ParentController>(() => ParentController());
  }
}
