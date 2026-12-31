import 'package:get/get.dart';
import 'pickup_list_controller.dart';

class PickupListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PickupListController>(() => PickupListController());
  }
}
