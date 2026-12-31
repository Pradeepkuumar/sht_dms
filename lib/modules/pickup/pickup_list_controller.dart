import 'package:dms_app/routes/app_pages.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_result_view.dart';
import 'pickup_service.dart';

class PickupListController extends GetxController {
  final service = Get.find<PickupService>();

  List<Pickup> get pickups => service.pickups.values.toList();

  @override
  void onReady() {
    super.onReady();
    service.fetchPickups();
  }

  void openPickup(Pickup pickup) {
    if (pickup.isFinished) {
      Get.to(() => PickupResultView(pickupKey: pickup.key));
      return;
    }
    Get.toNamed(Routes.PICKUP_DETAIL, arguments: pickup.key);
  }
}
