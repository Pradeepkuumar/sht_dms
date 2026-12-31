import 'package:dms_app/modules/pickup/pickup_api.dart';
import 'package:dms_app/modules/pickup/pickup_data_model.dart';

/// Plays the server in the tests, with the orders from the pickup contract.
/// LEG00001300 is an extra order.
class FakePickupApi implements PickupApi {
  FakePickupApi({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  static const _extraAwb = 'LEG00001300';

  final _pickups = <int, Map<String, dynamic>>{
    90412: {
      'prsId': 90031,
      'scheduledPrsId': 90412,
      'prsCode': 'PRS-VAK-090031',
      'clientName': 'Sample Client',
      'locationName': 'Okhla Warehouse',
      'address': 'Plot 12, Sample Road, New Delhi',
      'pincode': '110020',
      'openFrom': '10:00',
      'openTo': '18:00',
      'arrivedAt': null,
    },
    90413: {
      'prsId': 90031,
      'scheduledPrsId': 90413,
      'prsCode': 'PRS-VAK-090031',
      'clientName': 'Second Client',
      'locationName': 'Saket Store',
      'address': 'Shop 4, Example Market, New Delhi',
      'pincode': '110017',
      'openFrom': '12:00',
      'openTo': '20:00',
      'arrivedAt': null,
    },
  };

  final _orders = <int, List<PickupOrder>>{
    90412: [
      _createOrder('LEG00001234', 'SC-5001', boxCount: 4),
      _createOrder('LEG00001250', 'SC-5002'),
      _createOrder('LEG00001261', 'SC-5003', boxCount: 2),
      _createOrder('LEG00001277', 'SC-5004'),
    ],
    90413: [
      _createOrder('LEG00001402', 'SC-7001'),
      _createOrder('LEG00001403', 'SC-7002'),
    ],
  };

  static PickupOrder _createOrder(
    String awbNumber,
    String orderNumber, {
    int boxCount = 0,
    bool isExpected = true,
  }) {
    return PickupOrder.fromJson({
      'awbNumber': awbNumber,
      'orderNumber': orderNumber,
      'expected': isExpected,
      'scan_status': 0,
      'boxes': [
        for (int i = 1; i <= boxCount; i++)
          {'box_no': '$awbNumber-0$i', 'scan_status': 0},
      ],
    });
  }

  @override
  Future<PickupResponse> getPickups() {
    final list = [];
    _pickups.forEach((id, pickup) {
      final orders = _orders[id]!;
      final expected = orders.where((order) => order.isExpected).toList();
      list.add({
        ...pickup,
        'expectedOrders': expected.length,
        'expectedBoxes': totalBoxes(expected),
        'completeOrders': orders.where((order) => order.isComplete).length,
      });
    });
    return _accept(
      'OK',
      countText(list.length, 'pickup', 'pickups'),
      {'pickups': list},
    );
  }

  @override
  Future<PickupResponse> getDetails(Map<String, dynamic> model) {
    final id = model['scheduledPrsId'];
    final pickup = _pickups[id];
    if (pickup == null) return _refuseNotYours();

    final orders = _orders[id]!;
    return _accept('OK', ordersText(orders.length), {
      ...pickup,
      'awbPrefix': 'LEG',
      'reasons': [
        'WAREHOUSE CLOSED',
        'PARCELS NOT READY',
        'NOBODY TO HAND OVER',
      ],
      'orders': orders.map((order) => order.toJson()).toList(),
      'removed': [],
    });
  }

  @override
  Future<PickupResponse> sendArrival(Map<String, dynamic> model) {
    final pickup = _pickups[model['scheduledPrsId']];
    if (pickup == null) return _refuseNotYours();

    pickup['arrivedAt'] ??= model['arrivedAt'];
    return _accept(
      'ARRIVED',
      'Arrival saved',
      {'arrivedAt': pickup['arrivedAt']},
    );
  }

  @override
  Future<PickupResponse> sendScan(Map<String, dynamic> model) {
    final id = model['scheduledPrsId'];
    final pickup = _pickups[id];
    if (pickup == null) return _refuseNotYours();

    final orders = _orders[id]!;
    final code = model['scannedCode'].toString().trim().toUpperCase();
    final awbNumber = code.split('-').first;

    if (!code.startsWith('LEG')) {
      return _refuse(
        'NOT_OUR_NUMBER',
        'This number does not belong to Legendaire.',
      );
    }

    var order = _findOrder(orders, awbNumber);
    final isNewExtra = order == null && code == _extraAwb;
    if (isNewExtra) {
      order = _createOrder(awbNumber, 'SC-5009', isExpected: false);
      orders.add(order);
    }
    if (order == null) {
      return _refuse(
        'NOT_BOOKED',
        '$awbNumber is not booked yet. Ask the client to book it, then scan it again.',
      );
    }
    if (!order.hasCode(code)) {
      final boxes = 'This order has ${boxesText(order.boxCount)}.';
      if (code == awbNumber) {
        return _refuse('SCAN_EACH_BOX', "$boxes Scan each box's label.");
      }
      return _refuse('NO_SUCH_BOX', '$boxes That box is not one of them.');
    }

    final wasScanned = order.isCodeScanned(code);
    order.setScanned(code, true);
    pickup['arrivedAt'] ??= model['scannedAt'];

    final data = {'awbNumber': awbNumber, 'order': order.toJson()};
    if (isNewExtra) {
      return _accept(
        'EXTRA_ORDER',
        '$awbNumber is not on the expected list. Added as an extra order.',
        data,
      );
    }
    return _accept(
      wasScanned ? 'ALREADY_SCANNED' : 'SCANNED',
      '$code scanned',
      data,
    );
  }

  @override
  Future<PickupResponse> sendFinish(
      Map<String, dynamic> model, String idempotencyKey) {
    final id = model['scheduledPrsId'];
    if (_pickups.remove(id) == null) {
      return _refuse(
        'PICKUP_CLOSED',
        'This pickup location is no longer open.',
      );
    }

    final orders = _orders[id]!;
    final complete = orders.where((order) => order.isComplete).toList();
    final left = orders.where((order) => order.isPartlyScanned).toList();
    return _accept(
      'FINISHED',
      'Pickup finished. ${ordersText(complete.length)} collected, '
          '${left.length} left at the warehouse.',
      {
        'collectedOrders': complete.length,
        'collectedBoxes': totalBoxes(complete),
        'extraOrders': complete.where((order) => !order.isExpected).length,
        'left': [
          for (final order in left)
            {
              'awbNumber': order.awbNumber,
              'missingBoxes': order.missingBoxes,
            },
        ],
        'checkAtBranch': [],
      },
    );
  }

  PickupOrder? _findOrder(List<PickupOrder> orders, String awbNumber) {
    for (final order in orders) {
      if (order.awbNumber == awbNumber) return order;
    }
    return null;
  }

  Future<PickupResponse> _accept(
      String code, String message, Map<String, dynamic> data) async {
    await Future.delayed(delay);
    return PickupResponse(
      statusCode: 200,
      success: true,
      code: code,
      message: message,
      data: data,
    );
  }

  Future<PickupResponse> _refuse(String code, String message) async {
    await Future.delayed(delay);
    return PickupResponse(statusCode: 200, code: code, message: message);
  }

  Future<PickupResponse> _refuseNotYours() {
    return _refuse('NOT_YOURS', 'This pickup is not on your list.');
  }
}
