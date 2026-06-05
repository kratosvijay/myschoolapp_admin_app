import 'package:get/get.dart';
import '../services/gate_keeper_service.dart';
import '../controllers/gate_keeper_controller.dart';

class GateKeeperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GateKeeperService>(() => GateKeeperService());
    Get.lazyPut<GateKeeperController>(() => GateKeeperController());
  }
}
