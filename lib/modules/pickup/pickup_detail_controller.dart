import 'package:dms_app/appColors/appColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pickup_camera_view.dart';
import 'pickup_check_view.dart';
import 'pickup_data_model.dart';
import 'pickup_result_view.dart';
import 'pickup_service.dart';
import 'pickup_widgets.dart';

/// Used by the detail and check screens of one pickup.
class PickupDetailController extends GetxController {
  PickupDetailController(this.pickupKey);

  final String pickupKey;
  final service = Get.find<PickupService>();
  final errorMessage = ''.obs;

  // check screen: why nothing is collected
  final manualReason = TextEditingController();
  final reason = ''.obs;

  /// null when the pickup was closed while it was open here.
  Pickup? get pickup => service.pickups[pickupKey];

  @override
  void onReady() {
    super.onReady();
    fetchDetails();
  }

  @override
  void onClose() {
    manualReason.dispose();
    super.onClose();
  }

  Future<void> fetchDetails() async {
    errorMessage.value = await service.fetchDetails(pickupKey) ?? '';
  }

  void markArrived() => service.markArrived(pickupKey);

  void clearNotices() => service.clearPickupNotices(pickupKey);

  // ─────────────────────────────────────────────
  //  Scan
  // ─────────────────────────────────────────────

  /// Opens the camera for one code; nothing happens when the rider closes it.
  Future<void> openCamera() async {
    final code = await Get.to<String>(() => const PickupCameraView());
    if (code != null) scanCode(code);
  }

  void scanCode(String code) => service.scanCode(pickupKey, code);

  // ─────────────────────────────────────────────
  //  Finish
  // ─────────────────────────────────────────────

  /// Everything scanned: a short question. Otherwise the check screen, which
  /// shows what is missing.
  Future<void> onFinishTap() async {
    final pickup = this.pickup;
    if (pickup == null) return;

    if (!pickup.isEverythingScanned) {
      reason.value = '';
      manualReason.clear();
      Get.to(() => PickupCheckView(controller: this));
      return;
    }
    final confirmed = await _confirmFinish(pickup);
    if (confirmed == true) finishPickup();
  }

  Future<bool?> _confirmFinish(Pickup pickup) {
    final orders = pickup.completeOrders;
    return Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Finish this pickup?',
          style: pickupTextStyle(17, weight: FontWeight.w700),
        ),
        content: Text(
          'You take ${ordersText(orders.length)}, ${boxesText(totalBoxes(orders))}.',
          style: pickupTextStyle(14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Keep scanning',
              style: pickupTextStyle(14, weight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'Finish',
              style: pickupTextStyle(
                14,
                weight: FontWeight.w700,
                color: AppColors.red700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void finishPickup() {
    final key = pickupKey;
    service.finishPickup(key, reason: reason.value);
    backToPickupList();
    Get.to(() => PickupResultView(pickupKey: key));
  }
}
