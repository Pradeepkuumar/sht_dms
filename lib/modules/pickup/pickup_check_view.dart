import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_detail_controller.dart';
import 'pickup_service.dart';
import 'pickup_widgets.dart';

/// Shown before finishing when something is missing or not scanned.
class PickupCheckView extends StatelessWidget {
  final PickupDetailController controller;

  const PickupCheckView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pickup = controller.pickup;
      if (pickup == null) return const PickupClosedView();

      final nothingCollected = pickup.completeOrders.isEmpty;
      final needsReason = nothingCollected && controller.reason.value.isEmpty;

      return PickupScaffold(
        title: 'Finish this pickup?',
        body: ListView(
          padding: EdgeInsets.all(16.capR()),
          children: [
            if (!nothingCollected) _buildReadyOrders(pickup.completeOrders),
            for (final order in pickup.partlyScannedOrders)
              _buildPartlyScannedOrder(order),
            for (final order in pickup.notScannedOrders)
              _buildCard(
                title: order.awbNumber,
                pill: const PickupPill.grey('Not scanned'),
                text: 'We expected this order. Scan it if it is here.',
              ),
            for (final code in pickup.uncheckedCodes)
              _buildCard(
                title: code,
                pill: const PickupPill.waiting('Needs signal'),
                text: 'We could not check this number. Leave this parcel here.',
              ),
            if (nothingCollected) _buildReasons(pickup.reasons),
          ],
        ),
        buttons: [
          PickupButton(
            label: 'Keep scanning',
            onTap: () => Get.back(),
            isOutlined: true,
          ),
          PickupButton(
            label: 'Finish',
            onTap: needsReason ? null : controller.finishPickup,
            color: AppColors.red700,
          ),
        ],
      );
    });
  }

  Widget _buildReadyOrders(List<PickupOrder> orders) {
    return PickupMessage(
      text: '${ordersText(orders.length)} ready to take, '
          '${boxesText(totalBoxes(orders))}',
      type: MessageType.success,
    );
  }

  Widget _buildPartlyScannedOrder(PickupOrder order) {
    final missing = order.missingBoxes.map(shortBoxNo).join(', ');
    return _buildCard(
      title: order.awbNumber,
      pill: PickupPill.red('${order.scannedCount} of ${order.boxCount}'),
      text: 'Missing: box $missing. All ${order.boxCount} boxes stay here, '
          'including the ${order.scannedCount} you scanned.',
    );
  }

  Widget _buildCard({
    required String title,
    required Widget pill,
    required String text,
  }) {
    return PickupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PickupHeading(title: title, trailing: pill),
          SizedBox(height: 6.capH()),
          Text(text, style: pickupTextStyle(13, color: pickupDarkGrey)),
        ],
      ),
    );
  }

  Widget _buildReasons(List<String> reasons) {
    return PickupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why is nothing collected?',
            style: pickupTextStyle(14, weight: FontWeight.w700),
          ),
          SizedBox(height: 6.capH()),
          if (reasons.isEmpty)
            _buildReasonField()
          else
            for (final reason in reasons) _buildReasonOption(reason),
        ],
      ),
    );
  }

  Widget _buildReasonField() {
    return TextField(
      controller: controller.manualReason,
      maxLength: 100,
      onChanged: (text) => controller.reason.value = text.trim(),
      style: pickupTextStyle(13),
      decoration: const InputDecoration(hintText: 'Type the reason'),
    );
  }

  Widget _buildReasonOption(String reason) {
    final isSelected = controller.reason.value == reason;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      selected: isSelected,
      onTap: () => controller.reason.value = reason,
      leading: Icon(
        isSelected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_off_rounded,
        color: isSelected ? pickupPurple : pickupGrey,
      ),
      title: Text(reason, style: pickupTextStyle(13)),
    );
  }
}
