import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dms_app/global.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'pickup_api.dart';
import 'pickup_data_model.dart';
import 'pickup_storage.dart';

enum MessageType { success, info, error }

/// What the rider sees and hears after a scan.
class ScanMessage {
  final String pickupKey;
  final String text;
  final MessageType type;

  ScanMessage(this.pickupKey, this.text, this.type);
}

enum SendResult { done, retryLater, signedOut }

/// Keeps the rider's pickups for the whole app, also without signal.
///
/// Every action is first saved on the phone and then sent in the background:
/// the arrival, then the scans one by one, then the finish.
class PickupService extends GetxService with WidgetsBindingObserver {
  PickupService(this.api, this.storage);

  final PickupApi api;
  final PickupStorage storage;

  final pickups = <String, Pickup>{}.obs;

  /// Results of the pickups finished since the app was opened.
  final results = <String, PickupResult>{}.obs;

  /// Messages about pickups that already left the list.
  final notices = <String>[].obs;
  final lastScanMessage = Rxn<ScanMessage>();
  final isLoading = false.obs;
  final isOffline = false.obs;
  final errorMessage = ''.obs;
  final _isListLoaded = false.obs;

  String? _riderKey;

  // sending
  bool _isSending = false;
  bool _sendAgain = false;
  int _failedAttempts = 0;
  Timer? _retryTimer;

  // counts up, to know if a pickup was closed while the list was still loading
  int _stepNo = 0;
  final _closedAtStep = <String, int>{};

  /// Number on the dashboard tile. null until the list was loaded once.
  int? get openCount {
    if (!_isListLoaded.value) return null;
    return pickups.values.where((pickup) => !pickup.isFinished).length;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    sendPendingWork();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _retryTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) sendPendingWork();
  }

  // ─────────────────────────────────────────────
  //  Saving on the phone
  // ─────────────────────────────────────────────

  /// Loads the saved pickups when another rider logged in.
  /// Returns false when nobody is logged in.
  bool _loadCurrentRider() {
    final riderKey = storage.riderKey;
    if (riderKey != _riderKey) {
      _riderKey = riderKey;
      _clearEverything();
      if (riderKey != null) _readSavedPickups(riderKey);
    }
    return riderKey != null;
  }

  void _clearEverything() {
    pickups.clear();
    results.clear();
    notices.clear();
    _closedAtStep.clear();
    lastScanMessage.value = null;
    errorMessage.value = '';
    _isListLoaded.value = false;
  }

  void _readSavedPickups(String riderKey) {
    final saved = storage.read(riderKey);
    if (saved == null) return;
    try {
      final json = jsonDecode(saved);
      for (final item in json['pickups']) {
        final pickup = Pickup.fromJson(item);
        pickups[pickup.key] = pickup;
      }
      notices.addAll(List<String>.from(json['notices']));
      _isListLoaded.value = true;
    } catch (e) {
      debugPrint('Saved pickups could not be read: $e');
    }
  }

  /// Updates the screens and saves everything on the phone.
  Future<void> _save() async {
    pickups.refresh();
    final riderKey = _riderKey;
    if (riderKey == null) return;
    final json = {
      'pickups': pickups.values.map((pickup) => pickup.toJson()).toList(),
      'notices': notices.toList(),
    };
    await storage.write(riderKey, jsonEncode(json));
  }

  // ─────────────────────────────────────────────
  //  Loading from the server
  // ─────────────────────────────────────────────

  Future<void> fetchPickups() async {
    if (!_loadCurrentRider()) return;
    final riderKey = _riderKey;
    final startStep = ++_stepNo;

    isLoading.value = true;
    final response = await api.getPickups();
    isLoading.value = false;

    if (riderKey != _riderKey) return; // another rider logged in meanwhile
    isOffline.value = response.isNoSignal;
    if (!response.success) {
      errorMessage.value = response.isNoSignal
          ? 'No signal. Check your connection and try again.'
          : response
              .messageOr('Pickups could not be loaded. Please try again.');
      return;
    }

    errorMessage.value = '';
    _updateList(response.data['pickups'], startStep);
    _isListLoaded.value = true;
    await _save();
    sendPendingWork();
    await _fetchMissingDetails();
  }

  void _updateList(dynamic json, int startStep) {
    final newPickups = <String, Pickup>{};
    for (final item in json is List ? json : []) {
      final summary = PickupSummary.fromJson(Map<String, dynamic>.from(item));
      final closedAtStep = _closedAtStep[summary.key] ?? 0;
      if (closedAtStep > startStep) continue; // finished while the list loaded

      final pickup = pickups[summary.key] ?? Pickup(summary);
      pickup.summary = summary;
      newPickups[pickup.key] = pickup;
    }
    // keep pickups that left the server's list but still have work to send
    for (final pickup in pickups.values) {
      if (pickup.hasPendingWork) newPickups[pickup.key] = pickup;
    }
    pickups.assignAll(newPickups);
  }

  /// Loads the orders of every new pickup now, so the rider can scan them later
  /// without signal.
  Future<void> _fetchMissingDetails() async {
    final riderKey = _riderKey;
    for (final pickup in pickups.values.toList()) {
      if (riderKey != _riderKey) return;
      if (!pickup.isLoaded) await fetchDetails(pickup.key);
    }
  }

  /// Returns null when it worked, else the message to show.
  Future<String?> fetchDetails(String pickupKey) async {
    final pickup = pickups[pickupKey];
    if (pickup == null || pickup.isFinished) return null;

    final response = await api.getDetails(_pickupIds(pickup));

    // closed or finished while we waited
    if (!_isStillOpen(pickup) || pickup.isFinished) return null;
    isOffline.value = response.isNoSignal;

    if (response.isPickupClosed) {
      await _closePickup(pickup, response.message);
      return null;
    }
    if (response.isNoSignal) {
      return 'This pickup needs signal the first time you open it.';
    }
    if (!response.success) {
      return response.messageOr('This pickup could not be loaded.');
    }
    pickup.updateFromDetails(response.data);
    await _save();
    return null;
  }

  Map<String, dynamic> _pickupIds(Pickup pickup) {
    return {
      apiKeys.prsId: pickup.summary.prsId,
      apiKeys.scheduledPrsId: pickup.summary.scheduledPrsId,
    };
  }

  // ─────────────────────────────────────────────
  //  Rider actions
  // ─────────────────────────────────────────────

  Future<void> markArrived(String pickupKey) async {
    final pickup = pickups[pickupKey];
    if (pickup == null || pickup.arrivedAt != null) return;

    pickup.arrivedAt = formatPickupTime(DateTime.now());
    pickup.isArrivalPending = true;
    await _save();
    sendPendingWork();
  }

  /// A code from the camera, a scanner gun or the keyboard.
  Future<void> scanCode(String pickupKey, String scannedText) async {
    final code = scannedText.trim();
    final pickup = pickups[pickupKey];
    if (code.isEmpty || pickup == null) return;
    if (!pickup.isLoaded || pickup.isFinished) return;

    final order = pickup.findOrderByCode(code);
    if (order != null) {
      await _scanKnownCode(pickup, order, code);
      return;
    }
    final refusal = _whyNotAllowed(pickup, code);
    if (refusal != null) {
      _showScanMessage(pickup, refusal, MessageType.error);
      return;
    }
    await _scanUnknownCode(pickup, code);
  }

  /// The order is saved on the phone: tick it now and tell the server later.
  Future<void> _scanKnownCode(
      Pickup pickup, PickupOrder order, String code) async {
    if (order.isCodeScanned(code)) {
      _showScanMessage(
          pickup, '$code is already scanned.', MessageType.success);
      return;
    }
    final now = formatPickupTime(DateTime.now());
    order.setScanned(code, true);
    pickup.arrivedAt ??= now;
    // it may still wait as "Needs signal" from before the order was loaded
    pickup.pendingScans.removeWhere((scan) => isSameCode(scan.code, code));
    pickup.pendingScans
        .add(PendingScan(code: code, scannedAt: now, isKnown: true));

    final text = order.hasBoxes
        ? '${order.awbNumber}: ${order.scannedCount} of ${order.boxCount} scanned'
        : '${order.awbNumber} scanned';
    _showScanMessage(pickup, text, MessageType.success);
    await _save();
    sendPendingWork();
  }

  /// Returns the reason when the phone alone can refuse the code, else null.
  String? _whyNotAllowed(Pickup pickup, String code) {
    final order = pickup.findOrderByAwb(code);
    if (order != null) {
      return "This order has ${boxesText(order.boxCount)}. Scan each box's label.";
    }
    if (!code.toUpperCase().startsWith(pickup.awbPrefix.toUpperCase())) {
      return '$code is not one of our numbers.';
    }
    return null;
  }

  /// Not one of the saved orders: only the server can say if it may be taken.
  Future<void> _scanUnknownCode(Pickup pickup, String code) async {
    final isWaiting =
        pickup.pendingScans.any((scan) => isSameCode(scan.code, code));
    if (!isWaiting) {
      final now = formatPickupTime(DateTime.now());
      pickup.pendingScans
          .add(PendingScan(code: code, scannedAt: now, isKnown: false));
    }
    _showScanMessage(
        pickup, 'Checking $code. Do not take it yet.', MessageType.info);
    await _save();
    sendPendingWork();
  }

  /// [reason] is needed only when no order is complete.
  Future<void> finishPickup(String pickupKey, {String? reason}) async {
    final pickup = pickups[pickupKey];
    if (pickup == null || pickup.isFinished) return;

    pickup.finish = PendingFinish(
      idempotencyKey: _createUuid(),
      body: _finishModel(pickup, reason),
    );
    pickup.notices = [];
    results.remove(pickupKey);
    await _save();
    sendPendingWork();
  }

  Map<String, dynamic> _finishModel(Pickup pickup, String? reason) {
    final startedOrders = pickup.orders.where((order) => order.isStarted);
    return {
      ..._pickupIds(pickup),
      apiKeys.finishedAt: formatPickupTime(DateTime.now()),
      apiKeys.reason: pickup.completeOrders.isEmpty ? reason : null,
      apiKeys.orders: startedOrders
          .map((order) => {
                apiKeys.awbNumber: order.awbNumber,
                apiKeys.result: order.isComplete ? 'COLLECTED' : 'LEFT',
                apiKeys.scannedBoxes: order.scannedBoxes,
                apiKeys.missingBoxes: order.missingBoxes,
              })
          .toList(),
      apiKeys.uncheckedCodes: pickup.uncheckedCodes,
    };
  }

  void clearPickupNotices(String pickupKey) {
    pickups[pickupKey]?.notices = [];
    _save();
  }

  void clearNotices() {
    notices.clear();
    _save();
  }

  void _showScanMessage(Pickup pickup, String text, MessageType type) {
    lastScanMessage.value = ScanMessage(pickup.key, text, type);
  }

  /// A random id (UUID version 4).
  String _createUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // standard variant
    final hex =
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  // ─────────────────────────────────────────────
  //  Sending saved work
  // ─────────────────────────────────────────────

  /// Sends everything that waits on the phone. Safe to call at any time.
  Future<void> sendPendingWork() async {
    if (_isSending) {
      _sendAgain = true; // new work was added: go round once more
      return;
    }
    if (!_loadCurrentRider()) return;

    _isSending = true;
    _retryTimer?.cancel();
    var result = SendResult.done;
    try {
      do {
        _sendAgain = false;
        result = await _sendAllPickups();
      } while (_sendAgain && result == SendResult.done);
    } finally {
      _isSending = false;
    }

    if (result == SendResult.done) _failedAttempts = 0;
    if (result == SendResult.retryLater) _startRetryTimer();
    // signed out: the work stays saved until the same rider logs in again
  }

  /// Waits 2, 4, 8, 16, 32 and then always 60 seconds. The random part keeps
  /// all phones from calling the server at the same moment.
  void _startRetryTimer() {
    const waitSeconds = [2, 4, 8, 16, 32, 60];
    final index = min(_failedAttempts, waitSeconds.length - 1);
    _failedAttempts++;
    final wait = Duration(
      seconds: waitSeconds[index],
      milliseconds: Random().nextInt(1000),
    );
    _retryTimer = Timer(wait, sendPendingWork);
  }

  Future<SendResult> _sendAllPickups() async {
    var allResult = SendResult.done;
    for (final pickup in pickups.values.toList()) {
      final result = await _sendPickup(pickup);
      if (result == SendResult.signedOut) return result;
      if (result == SendResult.retryLater) {
        allResult = result;
        await _markFinishDelayed(pickup);
        if (isOffline.value) break; // the other pickups would fail too
      }
    }
    return allResult;
  }

  /// A delayed finish gives the rider a notice when it is accepted later.
  Future<void> _markFinishDelayed(Pickup pickup) async {
    final finish = pickup.finish;
    if (finish == null || finish.isDelayed) return;
    finish.isDelayed = true;
    await _save();
  }

  /// Arrival, then scans, then finish. Stops at the first step that fails.
  Future<SendResult> _sendPickup(Pickup pickup) async {
    if (!_isStillOpen(pickup)) return SendResult.done;

    if (pickup.isArrivalPending) {
      final result = await _sendArrival(pickup);
      if (result != SendResult.done) return result;
    }

    var scan = _nextScanToSend(pickup);
    while (scan != null) {
      final result = await _sendScan(pickup, scan);
      if (result != SendResult.done) return result;
      scan = _nextScanToSend(pickup);
    }

    final finish = pickup.finish;
    if (finish == null || !_isStillOpen(pickup)) return SendResult.done;
    return _sendFinish(pickup, finish);
  }

  /// false when the rider changed or the pickup was closed while we waited.
  bool _isStillOpen(Pickup pickup) {
    return storage.riderKey == _riderKey && pickups[pickup.key] == pickup;
  }

  /// null when the server gave a clear yes or no, else what to do next.
  SendResult? _whyNotAnswered(PickupResponse response) {
    isOffline.value = response.isNoSignal;
    if (response.success || response.isRefused) return null;
    if (response.isSignedOut) return SendResult.signedOut;
    return SendResult.retryLater;
  }

  // ── Arrival ──

  Future<SendResult> _sendArrival(Pickup pickup) async {
    final response = await api.sendArrival({
      ..._pickupIds(pickup),
      apiKeys.arrivedAt: pickup.arrivedAt,
    });
    if (!_isStillOpen(pickup)) return SendResult.done;

    final notAnswered = _whyNotAnswered(response);
    if (notAnswered != null) return notAnswered;

    if (response.isPickupClosed) {
      await _closePickup(pickup, response.message);
      return SendResult.done;
    }
    final serverTime = response.data['arrivedAt']?.toString();
    if (serverTime != null) {
      pickup.arrivedAt = serverTime;
    } else if (!response.success) {
      pickup.arrivedAt = null;
    }
    pickup.isArrivalPending = false;
    await _save();
    return SendResult.done;
  }

  // ── Scans ──

  PendingScan? _nextScanToSend(Pickup pickup) {
    if (!_isStillOpen(pickup)) return null;
    for (final scan in pickup.pendingScans) {
      // after the finish, unchecked numbers go out with the finish itself
      if (scan.isKnown || !pickup.isFinished) return scan;
    }
    return null;
  }

  Future<SendResult> _sendScan(Pickup pickup, PendingScan scan) async {
    final response = await api.sendScan({
      ..._pickupIds(pickup),
      apiKeys.scannedCode: scan.code,
      apiKeys.scannedAt: scan.scannedAt,
    });
    if (!_isStillOpen(pickup)) return SendResult.done;

    final notAnswered = _whyNotAnswered(response);
    if (notAnswered != null) {
      await _onScanNotAnswered(pickup, scan);
      return notAnswered;
    }
    if (response.isPickupClosed) {
      await _closePickup(pickup, response.message);
      return SendResult.done;
    }
    // finished while this number was on its way: the finish lists it as unchecked
    if (!scan.isKnown && pickup.isFinished) return SendResult.done;

    pickup.pendingScans.remove(scan);
    if (response.success) {
      _onScanAccepted(pickup, scan, response);
    } else {
      await _onScanRefused(pickup, scan, response);
    }
    await _save();
    return SendResult.done;
  }

  Future<void> _onScanNotAnswered(Pickup pickup, PendingScan scan) async {
    if (!scan.isKnown && !scan.isDelayed && !pickup.isFinished) {
      _showScanMessage(
        pickup,
        '${scan.code} needs signal. Do not take this parcel yet.',
        MessageType.error,
      );
    }
    scan.isDelayed = true;
    await _save();
  }

  void _onScanAccepted(
      Pickup pickup, PendingScan scan, PickupResponse response) {
    final orderJson = response.data['order'];
    if (orderJson is Map) {
      final order = PickupOrder.fromJson(Map<String, dynamic>.from(orderJson));
      pickup.addOrUpdateOrder(order);
    }
    pickup.findOrderByCode(scan.code)?.setScanned(scan.code, true);
    pickup.arrivedAt ??= scan.scannedAt;
    // a known scan already showed its message when it was ticked
    if (!scan.isKnown) {
      _showScanMessage(pickup, response.message, MessageType.success);
    }
  }

  Future<void> _onScanRefused(
      Pickup pickup, PendingScan scan, PickupResponse response) async {
    final text = response.messageOr('${scan.code} was not accepted.');
    _showScanMessage(pickup, text, MessageType.error);

    if (!scan.isKnown) {
      if (scan.isDelayed) {
        pickup.notices.add('${scan.code}: $text Do not take this parcel.');
      }
      return;
    }

    // it was ticked already, so the rider may have the parcel
    pickup.findOrderByCode(scan.code)?.setScanned(scan.code, false);
    pickup.notices.add('${scan.code}: $text Take this parcel out. If you have '
        'left the warehouse, give it to the branch staff.');
    pickup.finish = null; // a finish with this parcel in it would be wrong
    await _save();
    await fetchDetails(pickup.key);
  }

  // ── Finish ──

  Future<SendResult> _sendFinish(Pickup pickup, PendingFinish finish) async {
    final response = await api.sendFinish(finish.body, finish.idempotencyKey);
    if (!_isStillOpen(pickup)) return SendResult.done;

    final notAnswered = _whyNotAnswered(response);
    if (notAnswered != null) return notAnswered;

    if (response.success) {
      await _onFinishAccepted(pickup, finish, response);
    } else if (response.isPickupClosed) {
      await _closePickup(pickup, response.message);
    } else {
      await _onFinishRefused(pickup, response);
    }
    return SendResult.done;
  }

  Future<void> _onFinishAccepted(
      Pickup pickup, PendingFinish finish, PickupResponse response) async {
    final result = PickupResult.fromJson(response.data);
    results[pickup.key] = result;
    if (finish.isDelayed) {
      notices.add('${pickup.summary.locationName}: ${response.message}');
    }
    if (result.checkAtBranch.isNotEmpty) {
      notices.add(
          'Check ${result.checkAtBranch.join(', ')} with the branch staff.');
    }
    _removeFromList(pickup);
    await _save();
  }

  /// Opens the pickup again with the server's scans, so the rider can check it
  /// and finish once more.
  Future<void> _onFinishRefused(Pickup pickup, PickupResponse response) async {
    pickup.finish = null;
    pickup.useServerScans = true;
    pickup.notices.add(
        response.messageOr('The pickup was not finished. Please check it.'));
    await _save();
    await fetchDetails(pickup.key);
  }

  // ── Closing ──

  /// The branch or another phone closed it, or another rider got it.
  Future<void> _closePickup(Pickup pickup, String message) async {
    final reason = message.isNotEmpty ? message : 'This pickup is closed.';
    var notice = '${pickup.summary.locationName}: $reason';
    final hasParcels =
        pickup.isFinished || pickup.orders.any((order) => order.isStarted);
    if (hasParcels) notice += ' Give any parcels to the branch staff.';

    notices.add(notice);
    _removeFromList(pickup);
    await _save();
  }

  void _removeFromList(Pickup pickup) {
    pickups.remove(pickup.key);
    _closedAtStep[pickup.key] = ++_stepNo;
  }
}
