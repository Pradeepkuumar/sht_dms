import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_list_controller.dart';
import 'pickup_service.dart';
import 'pickup_widgets.dart';

class PickupListView extends GetView<PickupListController> {
  const PickupListView({super.key});

  @override
  Widget build(BuildContext context) {
    return PickupScaffold(
      title: 'Pickups',
      body: RefreshIndicator(
        onRefresh: controller.service.fetchPickups,
        child: Obx(() => _buildList()),
      ),
    );
  }

  Widget _buildList() {
    final service = controller.service;
    final pickups = controller.pickups;
    final error = service.errorMessage.value;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.capR()),
      children: [
        PickupNotices(
          notices: service.notices.toList(),
          onClear: service.clearNotices,
        ),
        if (pickups.isEmpty)
          _buildEmptyState(error)
        else ...[
          if (error.isNotEmpty)
            PickupMessage(text: error, type: MessageType.error),
          _buildOpenCount(),
          for (final pickup in pickups) _buildPickupCard(pickup),
        ],
      ],
    );
  }

  Widget _buildEmptyState(String error) {
    if (controller.service.isLoading.value) return const PickupLoader();
    if (error.isNotEmpty) {
      return PickupEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Pickups not loaded',
        text: '$error Pull down to try again.',
      );
    }
    return const PickupEmptyState(
      icon: Icons.inbox_outlined,
      title: 'No pickups',
      text: 'Pull down to refresh.',
    );
  }

  Widget _buildOpenCount() {
    final openCount =
        controller.pickups.where((pickup) => !pickup.isFinished).length;
    if (openCount == 0) return const SizedBox.shrink();
    return PickupSectionTitle(
      '${countText(openCount, 'warehouse', 'warehouses')} to visit',
    );
  }

  Widget _buildPickupCard(Pickup pickup) {
    final summary = pickup.summary;
    return PickupCard(
      showTopLine: true,
      onTap: () => controller.openPickup(pickup),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PickupHeading(
            title: summary.locationName,
            subtitle: summary.clientName,
            trailing:
                const Icon(Icons.chevron_right_rounded, color: pickupGrey),
          ),
          if (summary.fullAddress.isNotEmpty)
            PickupInfoRow(
              icon: Icons.location_on_rounded,
              text: summary.fullAddress,
            ),
          if (summary.openHours.isNotEmpty)
            PickupInfoRow(
              icon: Icons.schedule_rounded,
              text: summary.openHours,
            ),
          SizedBox(height: 12.capH()),
          Wrap(
            spacing: 8.capW(),
            runSpacing: 6.capH(),
            children: _buildPills(pickup),
          ),
          SizedBox(height: 10.capH()),
          Text(
            summary.prsCode,
            style: pickupTextStyle(11, color: pickupGrey),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPills(Pickup pickup) {
    if (pickup.isFinished) {
      return const [PickupPill.waiting('Waiting to send')];
    }

    int orderCount = pickup.summary.expectedOrders;
    int boxCount = pickup.summary.expectedBoxes;
    int completeCount = pickup.summary.completeOrders;
    if (pickup.isLoaded) {
      // the orders saved on the phone are newer than the counts in the list
      orderCount = pickup.expectedOrders.length;
      boxCount = totalBoxes(pickup.expectedOrders);
      completeCount = pickup.completeOrders.length;
    }

    return [
      PickupPill.purple('${ordersText(orderCount)} expected'),
      PickupPill.grey(boxesText(boxCount)),
      if (completeCount > 0) PickupPill.green('$completeCount complete'),
      if (pickup.arrivedAt != null) const PickupPill.green('Arrived'),
      if (pickup.notices.isNotEmpty) const PickupPill.red('Needs a check'),
    ];
  }
}
