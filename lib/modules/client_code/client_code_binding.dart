import 'package:get/get.dart';
import 'client_code_controller.dart';

class ClientCodeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClientCodeController>(() => ClientCodeController());
  }
}
