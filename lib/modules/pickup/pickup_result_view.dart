import 'package:dms_app/routes/app_pages.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_service.dart';
import 'pickup_widgets.dart';

/// Shown after the rider finished a pickup: saved, waiting to send, or refused.
class PickupResultView extends GetView<PickupService> {
  final String pickupKey;

  const PickupResultView({super.key, required this.pickupKey});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final result = controller.results[pickupKey];
      final pickup = controller.pickups[pickupKey];

      if (result != null) return _buildSaved(result);
      if (pickup == null) return const PickupClosedView();
      if (pickup.isFinished) return _buildWaiting(pickup);
      return _buildRefused(pickup);
    });
  }

  Widget _buildSaved(PickupResult result) {
    return PickupScaffold(
      title: 'Pickup finished',
      body: ListView(
        padding: EdgeInsets.all(16.capR()),
        children: [
          const PickupMessage(text: 'Saved', type: MessageType.success),
          ..._buildResult(result),
          if (result.checkAtBranch.isNotEmpty)
            PickupMessage(
              text: 'Check ${result.checkAtBranch.join(', ')} '
                  'with the branch staff.',
              type: MessageType.error,
            ),
        ],
      ),
      buttons: const [
        PickupButton(label: 'Back to pickups', onTap: backToPickupList),
      ],
    );
  }

  Widget _buildWaiting(Pickup pickup) {
    final text = controller.isOffline.value
        ? 'Waiting to send. It goes by itself when the signal is back.'
        : 'Sending...';
    return PickupScaffold(
      title: 'Waiting to send',
      body: ListView(
        padding: EdgeInsets.all(16.capR()),
        children: [
          PickupMessage(text: text, type: MessageType.info),
          ..._buildResult(PickupResult.fromPickup(pickup)),
          for (final code in pickup.uncheckedCodes)
            _buildLeftCard('$code, not checked'),
        ],
      ),
      buttons: const [
        PickupButton(label: 'Back to pickups', onTap: backToPickupList),
      ],
    );
  }

  Widget _buildRefused(Pickup pickup) {
    return PickupScaffold(
      title: 'Pickup not finished',
      body: ListView(
        padding: EdgeInsets.all(16.capR()),
        children: [
          for (final notice in pickup.notices)
            PickupMessage(text: notice, type: MessageType.error),
          Text(
            'Your scans are saved. Check the pickup, then finish it again.',
            style: pickupTextStyle(14),
          ),
        ],
      ),
      buttons: [
        PickupButton(label: 'Check the pickup', onTap: _openPickupAgain),
      ],
    );
  }

  void _openPickupAgain() {
    backToPickupList();
    Get.toNamed(Routes.PICKUP_DETAIL, arguments: pickupKey);
  }

  List<Widget> _buildResult(PickupResult result) {
    return [
      _buildCollectedCard(result),
      for (final order in result.leftOrders) _buildLeftCard(_leftText(order)),
    ];
  }

  Widget _buildCollectedCard(PickupResult result) {
    final orderWord = result.collectedOrders == 1 ? 'order' : 'orders';
    return PickupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Collected', style: pickupTextStyle(12, color: pickupGrey)),
          Text(
            '${result.collectedOrders}',
            style: pickupTextStyle(44, weight: FontWeight.w800),
          ),
          Text(
            '$orderWord, ${boxesText(result.collectedBoxes)}',
            style: pickupTextStyle(14),
          ),
          if (result.extraOrders > 0)
            Text(
              'Includes ${countText(result.extraOrders, 'extra order', 'extra orders')}',
              style: pickupTextStyle(12, color: pickupGrey),
            ),
        ],
      ),
    );
  }

  Widget _buildLeftCard(String text) {
    return PickupCard(
      child: PickupHeading(title: 'Left at the warehouse', subtitle: text),
    );
  }

  String _leftText(LeftOrder order) {
    if (order.missingBoxes.isEmpty) return order.awbNumber;
    final missing = order.missingBoxes.map(shortBoxNo).join(', ');
    return '${order.awbNumber}, box $missing missing';
  }
}
