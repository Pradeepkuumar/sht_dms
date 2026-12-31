import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:dms_app/core/scanner/handheld_scanner.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_detail_controller.dart';
import 'pickup_result_view.dart';
import 'pickup_service.dart';
import 'pickup_widgets.dart';

/// One pickup: its orders, and scanning them on the same screen with the
/// handheld button or the camera.
class PickupDetailView extends StatefulWidget {
  final String pickupKey;

  const PickupDetailView({super.key, required this.pickupKey});

  @override
  State<PickupDetailView> createState() => _PickupDetailViewState();
}

class _PickupDetailViewState extends State<PickupDetailView> {
  late final PickupDetailController controller;
  late final Worker _messageListener;
  late final StreamSubscription<String> _handheld;
  AudioPool? _beepPool;
  AudioPool? _errorPool;

  @override
  void initState() {
    super.initState();
    // A new controller every time, not a binding: while the last pickup is still
    // closing, a binding would give us its controller and scans would go there.
    controller = Get.put(
      PickupDetailController(widget.pickupKey),
      tag: UniqueKey().toString(),
    );
    _loadSounds();
    _messageListener =
        ever(controller.service.lastScanMessage, _playMessageSound);
    _handheld = HandheldScanner.codes.listen(_onHandheldCode);
  }

  @override
  void dispose() {
    _messageListener.dispose();
    _handheld.cancel();
    _beepPool?.dispose();
    _errorPool?.dispose();
    super.dispose();
  }

  void _onHandheldCode(String code) {
    // the camera or the check screen may be on top
    final isOnTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (isOnTop) controller.scanCode(code);
  }

  // ─────────────────────────────────────────────
  //  Sounds (same as the delivery box scan)
  // ─────────────────────────────────────────────

  Future<void> _loadSounds() async {
    try {
      _beepPool = await _createPool('sounds/beep.wav', maxPlayers: 4);
      _errorPool = await _createPool('sounds/error.wav', maxPlayers: 2);
    } catch (e) {
      debugPrint('Scan sound load error: $e');
    }
    // the screen was closed while the sounds were loading
    if (!mounted) {
      _beepPool?.dispose();
      _errorPool?.dispose();
    }
  }

  Future<AudioPool> _createPool(String file, {required int maxPlayers}) {
    return AudioPool.create(
      source: AssetSource(file),
      maxPlayers: maxPlayers,
      // don't pause the rider's music
      audioContext:
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build(),
    );
  }

  void _playMessageSound(ScanMessage? message) {
    if (message == null || message.pickupKey != controller.pickupKey) return;
    switch (message.type) {
      case MessageType.success:
        HapticFeedback.mediumImpact();
        _play(_beepPool);
        break;
      case MessageType.error:
        HapticFeedback.heavyImpact();
        _play(_errorPool);
        break;
      case MessageType.info:
        HapticFeedback.selectionClick();
        break;
    }
  }

  void _play(AudioPool? pool) {
    if (pool == null) {
      // sounds not loaded (yet): fall back to the system click
      SystemSound.play(SystemSoundType.click);
      return;
    }
    pool.start().catchError((Object e) {
      debugPrint('Scan sound error: $e');
      return () async {};
    });
  }

  // ─────────────────────────────────────────────
  //  Screen
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pickup = controller.pickup;
      if (pickup == null) return const PickupClosedView();
      if (pickup.isFinished) return PickupResultView(pickupKey: pickup.key);

      return PickupScaffold(
        title: pickup.summary.locationName,
        body: Column(
          children: [
            // stays in view while the orders scroll
            if (pickup.isLoaded) _buildScanMessage(),
            Expanded(child: _buildList(pickup)),
          ],
        ),
        buttons: pickup.isLoaded ? _buildButtons() : [],
      );
    });
  }

  Widget _buildList(Pickup pickup) {
    return RefreshIndicator(
      onRefresh: controller.fetchDetails,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.capR()),
        children: [
          PickupNotices(
            notices: pickup.notices,
            onClear: controller.clearNotices,
          ),
          if (pickup.isLoaded) ..._buildOrders(pickup) else _buildNotLoaded(),
        ],
      ),
    );
  }

  Widget _buildNotLoaded() {
    final error = controller.errorMessage.value;
    if (error.isEmpty) return const PickupLoader();
    return PickupEmptyState(
      icon: Icons.cloud_off_rounded,
      title: 'Not loaded yet',
      text: '$error Pull down to try again.',
    );
  }

  List<Widget> _buildOrders(Pickup pickup) {
    final error = controller.errorMessage.value;
    // without signal the strip at the top already explains it
    final showError = error.isNotEmpty && !controller.service.isOffline.value;

    return [
      if (showError) PickupMessage(text: error, type: MessageType.error),
      _buildSummaryCard(pickup),
      for (final order in pickup.removedOrders) _buildRemovedOrder(order),
      if (pickup.uncheckedCodes.isNotEmpty) ...[
        const PickupSectionTitle('Needs signal'),
        for (final code in pickup.uncheckedCodes) _buildUncheckedCode(code),
      ],
      if (pickup.extraOrders.isNotEmpty) ...[
        const PickupSectionTitle('Extra orders'),
        for (final order in pickup.extraOrders)
          PickupOrderCard(order: order, showBoxes: true),
      ],
      if (pickup.expectedOrders.isNotEmpty) ...[
        const PickupSectionTitle('Expected orders'),
        for (final order in pickup.expectedOrders)
          PickupOrderCard(order: order, showBoxes: true),
      ],
    ];
  }

  Widget _buildScanMessage() {
    String text =
        'Press the scan button on your device, or scan with the camera.';
    MessageType type = MessageType.info;

    final message = controller.service.lastScanMessage.value;
    if (message != null && message.pickupKey == controller.pickupKey) {
      text = message.text;
      type = message.type;
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16.capR(), 12.capR(), 16.capR(), 0),
      child: PickupMessage(text: text, type: type),
    );
  }

  Widget _buildUncheckedCode(String code) {
    return PickupCard(
      child: PickupHeading(
        title: code,
        subtitle: 'Not checked yet',
        trailing: const PickupPill.waiting('Do not take'),
      ),
    );
  }

  Widget _buildSummaryCard(Pickup pickup) {
    final expected = pickup.expectedOrders;
    final completeCount = pickup.completeOrders.length;
    final address = pickup.summary.fullAddress;
    final arrivedAt = pickup.arrivedAt;

    String title = 'No expected orders';
    String subtitle = 'Scan what you are given.';
    if (expected.isNotEmpty) {
      title = '${ordersText(expected.length)} expected';
      subtitle = '${pickup.summary.clientName}, '
          '${boxesText(totalBoxes(expected))}. $completeCount complete';
    }

    return PickupCard(
      showTopLine: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PickupHeading(
            title: title,
            subtitle: subtitle,
            trailing: arrivedAt == null
                ? null
                : PickupPill.green('Arrived ${_hourAndMinute(arrivedAt)}'),
          ),
          PickupProgress(done: completeCount, total: pickup.orders.length),
          if (address.isNotEmpty)
            PickupInfoRow(icon: Icons.location_on_rounded, text: address),
          if (arrivedAt == null) ...[
            SizedBox(height: 12.capH()),
            PickupButton(
              label: 'I have arrived',
              onTap: controller.markArrived,
              isOutlined: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRemovedOrder(RemovedOrder order) {
    final text = order.message.isNotEmpty
        ? order.message
        : '${order.awbNumber} can no longer be collected.';
    return PickupMessage(text: text, type: MessageType.error);
  }

  List<Widget> _buildButtons() {
    return [
      PickupButton(
        label: 'Scan with camera',
        onTap: controller.openCamera,
        isOutlined: true,
      ),
      PickupButton(label: 'Finish pickup', onTap: controller.onFinishTap),
    ];
  }

  /// "10:40" from "2026-12-31T10:40:00+05:30"
  String _hourAndMinute(String time) {
    return time.length >= 16 ? time.substring(11, 16) : '';
  }
}
