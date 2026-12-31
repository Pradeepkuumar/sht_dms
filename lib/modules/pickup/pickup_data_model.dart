/// Data for collecting orders at a client's warehouse.
/// This is not a customer's return pickup (that is Orders.isPickup).
library;

// ─────────────────────────────────────────────
//  Small helpers
// ─────────────────────────────────────────────

int _toInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

String _toText(dynamic value) => value?.toString() ?? '';

List<String> _toTextList(dynamic value) {
  if (value is! List) return [];
  return value.map((item) => _toText(item)).toList();
}

List<Map<String, dynamic>> _toMapList(dynamic value) {
  if (value is! List) return [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

/// Codes are compared without looking at spaces or small/capital letters.
bool isSameCode(String a, String b) {
  return a.trim().toUpperCase() == b.trim().toUpperCase();
}

/// "1 order", "3 orders"
String countText(int count, String one, String many) {
  return '$count ${count == 1 ? one : many}';
}

String ordersText(int count) => countText(count, 'order', 'orders');

String boxesText(int count) => countText(count, 'box', 'boxes');

/// "03" from "LEG00001234-03"
String shortBoxNo(String boxNo) => boxNo.split('-').last;

int totalBoxes(List<PickupOrder> orders) {
  int total = 0;
  for (final order in orders) {
    total += order.boxCount;
  }
  return total;
}

/// Indian time in the format the server expects: 2026-12-31T10:42:08+05:30
String formatPickupTime(DateTime time) {
  final indianTime = time.toUtc().add(const Duration(hours: 5, minutes: 30));
  return '${indianTime.toIso8601String().substring(0, 19)}+05:30';
}

// ─────────────────────────────────────────────
//  Orders and boxes
// ─────────────────────────────────────────────

class PickupBox {
  String boxNo;
  bool isScanned;

  PickupBox({required this.boxNo, this.isScanned = false});

  PickupBox.fromJson(Map<String, dynamic> json)
      : boxNo = _toText(json['box_no']),
        isScanned = _toInt(json['scan_status']) == 1;

  Map<String, dynamic> toJson() {
    return {'box_no': boxNo, 'scan_status': isScanned ? 1 : 0};
  }
}

class PickupOrder {
  String awbNumber;
  String orderNumber;

  /// false for an extra order that was not on the client's list.
  bool isExpected;

  /// Empty when the order has no box labels. Then its AWB number is scanned once.
  List<PickupBox> boxes;
  bool _isAwbScanned;

  PickupOrder.fromJson(Map<String, dynamic> json)
      : awbNumber = _toText(json['awbNumber']),
        orderNumber = _toText(json['orderNumber']),
        isExpected = json['expected'] != false,
        boxes = _toMapList(json['boxes'])
            .map((box) => PickupBox.fromJson(box))
            .toList(),
        _isAwbScanned = _toInt(json['scan_status']) == 1;

  Map<String, dynamic> toJson() {
    return {
      'awbNumber': awbNumber,
      'orderNumber': orderNumber,
      'expected': isExpected,
      'scan_status': isComplete ? 1 : 0,
      'boxes': boxes.map((box) => box.toJson()).toList(),
    };
  }

  bool get hasBoxes => boxes.isNotEmpty;

  int get boxCount => hasBoxes ? boxes.length : 1;

  int get scannedCount {
    if (hasBoxes) return scannedBoxes.length;
    return _isAwbScanned ? 1 : 0;
  }

  bool get isStarted => scannedCount > 0;
  bool get isComplete => scannedCount == boxCount;
  bool get isPartlyScanned => isStarted && !isComplete;

  List<String> get scannedBoxes =>
      boxes.where((box) => box.isScanned).map((box) => box.boxNo).toList();

  List<String> get missingBoxes =>
      boxes.where((box) => !box.isScanned).map((box) => box.boxNo).toList();

  /// The codes the rider can scan for this order.
  List<String> get codes =>
      hasBoxes ? boxes.map((box) => box.boxNo).toList() : [awbNumber];

  List<String> get scannedCodes => codes.where(isCodeScanned).toList();

  bool hasCode(String code) => codes.any((item) => isSameCode(item, code));

  bool isCodeScanned(String code) {
    if (!hasBoxes) return _isAwbScanned && isSameCode(awbNumber, code);
    return scannedBoxes.any((boxNo) => isSameCode(boxNo, code));
  }

  void setScanned(String code, bool isScanned) {
    if (!hasBoxes) {
      if (isSameCode(awbNumber, code)) _isAwbScanned = isScanned;
      return;
    }
    for (final box in boxes) {
      if (isSameCode(box.boxNo, code)) box.isScanned = isScanned;
    }
  }
}

/// An order that was cancelled or moved, so it can no longer be collected.
class RemovedOrder {
  String awbNumber;
  String message;

  RemovedOrder.fromJson(Map<String, dynamic> json)
      : awbNumber = _toText(json['awbNumber']),
        message = _toText(json['message']);

  Map<String, dynamic> toJson() {
    return {'awbNumber': awbNumber, 'message': message};
  }

  /// Also true for the order's box numbers, e.g. LEG00001234-02.
  bool hasCode(String code) {
    return isSameCode(awbNumber, code) ||
        code.toUpperCase().startsWith('${awbNumber.toUpperCase()}-');
  }
}

// ─────────────────────────────────────────────
//  Work that still has to be sent
// ─────────────────────────────────────────────

class PendingScan {
  String code;
  String scannedAt;

  /// true: the order is saved on the phone, so the box is already ticked.
  /// false: only the server can tell. The rider must not take the parcel yet.
  bool isKnown;

  /// true when sending failed at least once, so the rider may have moved on.
  bool isDelayed;

  PendingScan({
    required this.code,
    required this.scannedAt,
    required this.isKnown,
    this.isDelayed = false,
  });

  PendingScan.fromJson(Map<String, dynamic> json)
      : code = _toText(json['code']),
        scannedAt = _toText(json['scannedAt']),
        isKnown = json['isKnown'] == true,
        isDelayed = json['isDelayed'] == true;

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'scannedAt': scannedAt,
      'isKnown': isKnown,
      'isDelayed': isDelayed,
    };
  }
}

class PendingFinish {
  /// Stays the same on every retry, so the server never finishes a pickup twice.
  String idempotencyKey;
  Map<String, dynamic> body;
  bool isDelayed;

  PendingFinish({
    required this.idempotencyKey,
    required this.body,
    this.isDelayed = false,
  });

  PendingFinish.fromJson(Map<String, dynamic> json)
      : idempotencyKey = _toText(json['idempotencyKey']),
        body = Map<String, dynamic>.from(json['body']),
        isDelayed = json['isDelayed'] == true;

  Map<String, dynamic> toJson() {
    return {
      'idempotencyKey': idempotencyKey,
      'body': body,
      'isDelayed': isDelayed,
    };
  }
}

// ─────────────────────────────────────────────
//  Pickup
// ─────────────────────────────────────────────

/// One card of the pickup list, as the server sends it.
class PickupSummary {
  int prsId;
  int scheduledPrsId;
  String prsCode;
  String clientName;
  String locationName;
  String address;
  String pincode;
  String openFrom;
  String openTo;
  String? arrivedAt;
  int expectedOrders;
  int expectedBoxes;
  int completeOrders;

  PickupSummary.fromJson(Map<String, dynamic> json)
      : prsId = _toInt(json['prsId']),
        scheduledPrsId = _toInt(json['scheduledPrsId']),
        prsCode = _toText(json['prsCode']),
        clientName = _toText(json['clientName']),
        locationName = _toText(json['locationName']),
        address = _toText(json['address']),
        pincode = _toText(json['pincode']),
        openFrom = _toText(json['openFrom']),
        openTo = _toText(json['openTo']),
        arrivedAt = json['arrivedAt']?.toString(),
        expectedOrders = _toInt(json['expectedOrders']),
        expectedBoxes = _toInt(json['expectedBoxes']),
        completeOrders = _toInt(json['completeOrders']);

  Map<String, dynamic> toJson() {
    return {
      'prsId': prsId,
      'scheduledPrsId': scheduledPrsId,
      'prsCode': prsCode,
      'clientName': clientName,
      'locationName': locationName,
      'address': address,
      'pincode': pincode,
      'openFrom': openFrom,
      'openTo': openTo,
      'arrivedAt': arrivedAt,
      'expectedOrders': expectedOrders,
      'expectedBoxes': expectedBoxes,
      'completeOrders': completeOrders,
    };
  }

  /// Both ids together name one pickup.
  String get key => '$prsId-$scheduledPrsId';

  String get fullAddress =>
      [address, pincode].where((text) => text.isNotEmpty).join(', ');

  String get openHours {
    if (openFrom.isEmpty && openTo.isEmpty) return '';
    if (openTo.isEmpty) return 'Opens $openFrom';
    if (openFrom.isEmpty) return 'Open until $openTo';
    return 'Open $openFrom to $openTo';
  }
}

/// Everything the phone keeps for one pickup. It is saved after every change.
class Pickup {
  PickupSummary summary;

  /// true after the orders were loaded once. Scanning needs them.
  bool isLoaded = false;

  /// Our AWB numbers start with this, e.g. "LEG".
  String awbPrefix = '';

  /// Reasons to choose from when nothing is collected.
  List<String> reasons = [];
  List<PickupOrder> orders = [];
  List<RemovedOrder> removedOrders = [];

  String? arrivedAt;
  bool isArrivalPending = false;
  List<PendingScan> pendingScans = [];

  /// Set when the rider finished the pickup, until the server accepts it.
  PendingFinish? finish;

  /// Messages the rider must read, e.g. a scan that was refused later.
  List<String> notices = [];

  /// true after a refused finish: the next refresh uses the server's scans.
  bool useServerScans = false;

  Pickup(this.summary) : arrivedAt = summary.arrivedAt;

  Pickup.fromJson(Map<String, dynamic> json)
      : summary =
            PickupSummary.fromJson(Map<String, dynamic>.from(json['summary'])),
        isLoaded = json['isLoaded'] == true,
        awbPrefix = _toText(json['awbPrefix']),
        reasons = _toTextList(json['reasons']),
        orders = _toMapList(json['orders'])
            .map((order) => PickupOrder.fromJson(order))
            .toList(),
        removedOrders = _toMapList(json['removedOrders'])
            .map((order) => RemovedOrder.fromJson(order))
            .toList(),
        arrivedAt = json['arrivedAt']?.toString(),
        isArrivalPending = json['isArrivalPending'] == true,
        pendingScans = _toMapList(json['pendingScans'])
            .map((scan) => PendingScan.fromJson(scan))
            .toList(),
        notices = _toTextList(json['notices']),
        useServerScans = json['useServerScans'] == true {
    if (json['finish'] != null) {
      finish =
          PendingFinish.fromJson(Map<String, dynamic>.from(json['finish']));
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary.toJson(),
      'isLoaded': isLoaded,
      'awbPrefix': awbPrefix,
      'reasons': reasons,
      'orders': orders.map((order) => order.toJson()).toList(),
      'removedOrders': removedOrders.map((order) => order.toJson()).toList(),
      'arrivedAt': arrivedAt,
      'isArrivalPending': isArrivalPending,
      'pendingScans': pendingScans.map((scan) => scan.toJson()).toList(),
      'finish': finish?.toJson(),
      'notices': notices,
      'useServerScans': useServerScans,
    };
  }

  String get key => summary.key;
  bool get isFinished => finish != null;

  /// Something still has to be sent, or read by the rider.
  bool get hasPendingWork =>
      isFinished ||
      isArrivalPending ||
      pendingScans.isNotEmpty ||
      notices.isNotEmpty;

  List<PickupOrder> get expectedOrders =>
      orders.where((order) => order.isExpected).toList();

  List<PickupOrder> get extraOrders =>
      orders.where((order) => !order.isExpected).toList();

  List<PickupOrder> get completeOrders =>
      orders.where((order) => order.isComplete).toList();

  List<PickupOrder> get partlyScannedOrders =>
      orders.where((order) => order.isPartlyScanned).toList();

  List<PickupOrder> get notScannedOrders =>
      orders.where((order) => !order.isStarted).toList();

  /// Numbers the server has not checked yet ("Needs signal").
  List<String> get uncheckedCodes => pendingScans
      .where((scan) => !scan.isKnown)
      .map((scan) => scan.code)
      .toList();

  bool get isEverythingScanned =>
      orders.isNotEmpty &&
      completeOrders.length == orders.length &&
      uncheckedCodes.isEmpty;

  PickupOrder? findOrderByCode(String code) {
    for (final order in orders) {
      if (order.hasCode(code)) return order;
    }
    return null;
  }

  PickupOrder? findOrderByAwb(String awbNumber) {
    for (final order in orders) {
      if (isSameCode(order.awbNumber, awbNumber)) return order;
    }
    return null;
  }

  /// Adds the order, or replaces it but keeps the boxes ticked on this phone.
  void addOrUpdateOrder(PickupOrder newOrder) {
    final oldOrder = findOrderByAwb(newOrder.awbNumber);
    if (oldOrder == null) {
      orders.add(newOrder);
      return;
    }
    for (final code in oldOrder.scannedCodes) {
      newOrder.setScanned(code, true);
    }
    orders[orders.indexOf(oldOrder)] = newOrder;
  }

  /// Takes over the server's pickupDetails without losing scans made on this phone.
  void updateFromDetails(Map<String, dynamic> json) {
    awbPrefix = _toText(json['awbPrefix']);
    reasons = _toTextList(json['reasons']);
    arrivedAt = json['arrivedAt']?.toString() ?? arrivedAt;
    removedOrders = _toMapList(json['removed'])
        .map((order) => RemovedOrder.fromJson(order))
        .toList();

    // 1. Forget the orders and scans that can no longer be collected
    orders.removeWhere((order) => _isRemoved(order.awbNumber));
    pendingScans.removeWhere((scan) => _isRemoved(scan.code));

    // 2. Remember what is ticked on this phone
    final oldOrders = orders;
    final tickedCodes = _codesToKeepTicked();

    // 3. Take the server's orders, plus our scanned orders it did not send
    orders = _toMapList(json['orders'])
        .map((order) => PickupOrder.fromJson(order))
        .toList();
    for (final oldOrder in oldOrders) {
      final isMissing = findOrderByAwb(oldOrder.awbNumber) == null;
      if (isMissing && tickedCodes.any(oldOrder.hasCode)) orders.add(oldOrder);
    }

    // 4. Tick them again
    for (final code in tickedCodes) {
      findOrderByCode(code)?.setScanned(code, true);
    }

    // 5. The server already accepted these numbers, only its answer got lost
    pendingScans.removeWhere((scan) {
      final order = findOrderByCode(scan.code);
      return !scan.isKnown && order != null && order.isCodeScanned(scan.code);
    });

    useServerScans = false;
    isLoaded = true;
  }

  bool _isRemoved(String code) =>
      removedOrders.any((order) => order.hasCode(code));

  List<String> _codesToKeepTicked() {
    final codes = <String>[];
    if (!useServerScans) {
      for (final order in orders) {
        codes.addAll(order.scannedCodes);
      }
    }
    for (final scan in pendingScans) {
      if (scan.isKnown) codes.add(scan.code);
    }
    return codes;
  }
}

// ─────────────────────────────────────────────
//  Result
// ─────────────────────────────────────────────

/// An order that stays at the warehouse because boxes are missing.
class LeftOrder {
  String awbNumber;
  List<String> missingBoxes;

  LeftOrder({required this.awbNumber, required this.missingBoxes});

  LeftOrder.fromJson(Map<String, dynamic> json)
      : awbNumber = _toText(json['awbNumber']),
        missingBoxes = _toTextList(json['missingBoxes']);
}

class PickupResult {
  int collectedOrders;
  int collectedBoxes;
  int extraOrders;
  List<LeftOrder> leftOrders;
  List<String> checkAtBranch;

  /// The server's answer to pickupFinish.
  PickupResult.fromJson(Map<String, dynamic> json)
      : collectedOrders = _toInt(json['collectedOrders']),
        collectedBoxes = _toInt(json['collectedBoxes']),
        extraOrders = _toInt(json['extraOrders']),
        leftOrders = _toMapList(json['left'])
            .map((order) => LeftOrder.fromJson(order))
            .toList(),
        checkAtBranch = _toTextList(json['checkAtBranch']);

  /// Counted on the phone while the finish is waiting to be sent.
  PickupResult.fromPickup(Pickup pickup)
      : collectedOrders = pickup.completeOrders.length,
        collectedBoxes = totalBoxes(pickup.completeOrders),
        extraOrders =
            pickup.completeOrders.where((order) => !order.isExpected).length,
        leftOrders = pickup.partlyScannedOrders
            .map((order) => LeftOrder(
                  awbNumber: order.awbNumber,
                  missingBoxes: order.missingBoxes,
                ))
            .toList(),
        checkAtBranch = [];
}
