import 'package:get/get.dart';
import 'package:school_core/school_core.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    Get.put<FcmService>(FcmService(), permanent: true);
    Get.put<RemoteConfigService>(RemoteConfigService(), permanent: true);
  }
}
