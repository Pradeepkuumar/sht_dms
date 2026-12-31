import 'dart:async';

import 'package:dms_app/modules/pickup/pickup_api.dart';
import 'package:dms_app/modules/pickup/pickup_data_model.dart';
import 'package:dms_app/modules/pickup/pickup_service.dart';
import 'package:dms_app/modules/pickup/pickup_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_pickup_api.dart';

class MemoryStorage implements PickupStorage {
  final saved = <String, String>{};
  @override
  String? riderKey = 'rider1';
  @override
  String? read(String key) => saved[key];
  @override
  Future<void> write(String key, String value) async => saved[key] = value;
}

/// The fake server, with signal that can be cut and replies that can be forced.
class TestApi implements PickupApi {
  final server = FakePickupApi(delay: const Duration(milliseconds: 5));
  bool offline = false;
  bool loseAnswers = false;
  final calls = <String>[];
  final finishes = <(String, Map<String, dynamic>)>[];
  final forced = <String, PickupResponse>{};
  Completer<void>? holdScan;

  Future<PickupResponse> _go(
      String name, Future<PickupResponse> Function() call) async {
    if (offline) return const PickupResponse();
    calls.add(name);
    final f = forced.remove(name);
    if (f != null) return f;
    final reply = await call();
    return loseAnswers ? const PickupResponse() : reply;
  }

  @override
  Future<PickupResponse> getPickups() => _go('list', server.getPickups);
  @override
  Future<PickupResponse> getDetails(Map<String, dynamic> b) =>
      _go('details', () => server.getDetails(b));
  @override
  Future<PickupResponse> sendArrival(Map<String, dynamic> b) =>
      _go('arrived', () => server.sendArrival(b));
  @override
  Future<PickupResponse> sendScan(Map<String, dynamic> b) async {
    await holdScan?.future;
    return _go('scan ${b['scannedCode']}', () => server.sendScan(b));
  }

  @override
  Future<PickupResponse> sendFinish(Map<String, dynamic> b, String key) {
    if (!offline) finishes.add((key, b));
    return _go('finish', () => server.sendFinish(b, key));
  }
}

const okhla = '90031-90412';
Future<void> settle() => Future.delayed(const Duration(milliseconds: 150));

void main() {
  late TestApi api;
  late MemoryStorage storage;
  late PickupService service;
  final made = <PickupService>[];

  PickupService start() {
    final service = PickupService(api, storage);
    made.add(service);
    return service;
  }

  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);
  setUp(() async {
    api = TestApi();
    storage = MemoryStorage();
    service = start();
    await service.fetchPickups();
  });
  tearDown(() {
    for (final service in made) {
      service.onClose();
    }
    made.clear();
  });

  Pickup pickup() => service.pickups[okhla]!;
  PickupOrder order(String awb) =>
      pickup().orders.firstWhere((o) => o.awbNumber == awb);

  test('the list opens every pickup once, so all can be scanned without signal',
      () {
    expect(service.openCount, 2);
    expect(service.pickups.values.every((pickup) => pickup.isLoaded), isTrue);
  });

  test(
      'missing box: order is LEFT, extra is COLLECTED, unscanned order is not sent',
      () async {
    for (final c in [
      'LEG00001234-01',
      'leg00001234-02 ',
      'LEG00001234-04',
      'LEG00001250',
      'LEG00001261-01',
      'LEG00001261-02',
      'LEG00001300'
    ]) {
      await service.scanCode(okhla, c);
    }
    await settle();
    expect(pickup().extraOrders.single.awbNumber, 'LEG00001300');
    await service.finishPickup(okhla);
    await settle();
    final orders = api.finishes.single.$2['orders'] as List;
    expect({
      for (final o in orders) o['awbNumber']: o['result']
    }, {
      'LEG00001234': 'LEFT',
      'LEG00001250': 'COLLECTED',
      'LEG00001261': 'COLLECTED',
      'LEG00001300': 'COLLECTED',
    });
    expect(orders.first['missingBoxes'], ['LEG00001234-03']);
    expect(service.results[okhla]!.collectedOrders, 3);
    expect(service.openCount, 1);
  });

  test(
      'order number of a multi-box order and foreign codes are refused, repeats not resent',
      () async {
    await service.scanCode(okhla, 'LEG00001234');
    expect(service.lastScanMessage.value!.type, MessageType.error);
    await service.scanCode(okhla, '8901234567890');
    expect(service.lastScanMessage.value!.type, MessageType.error);
    await service.scanCode(okhla, 'LEG00001250');
    await service.scanCode(okhla, 'LEG00001250');
    await settle();
    expect(api.calls.where((c) => c.startsWith('scan')), ['scan LEG00001250']);
  });

  test(
      'no signal: work survives a restart and is sent once, in order, with one key',
      () async {
    api.offline = true;
    await service.markArrived(okhla);
    await service.scanCode(okhla, 'LEG00001250');
    await service.scanCode(okhla, 'LEG00001300');
    expect(pickup().uncheckedCodes, ['LEG00001300']);
    await service.finishPickup(okhla);
    await settle();
    final key = pickup().finish!.idempotencyKey;

    service.onClose();
    service = start();
    api
      ..offline = false
      ..calls.clear();
    await service.sendPendingWork();
    expect(api.calls, ['arrived', 'scan LEG00001250', 'finish']);
    expect(api.finishes.single.$1, key);
    expect(api.finishes.single.$2['uncheckedCodes'], ['LEG00001300']);
    expect(service.pickups.containsKey(okhla), isFalse);
    expect(service.notices, isNotEmpty);
  });

  test(
      'an unchecked number is accepted when the signal returns before the finish',
      () async {
    api.offline = true;
    await service.scanCode(okhla, 'LEG00001300');
    await settle();
    expect(service.lastScanMessage.value!.type, MessageType.error);
    api.offline = false;
    await service.sendPendingWork();
    expect(pickup().uncheckedCodes, isEmpty);
    expect(pickup().extraOrders.single.isComplete, isTrue);
  });

  test('a lost finish answer is retried with the same key and body', () async {
    await service.scanCode(okhla, 'LEG00001250');
    await settle();
    api.forced['finish'] = const PickupResponse();
    await service.finishPickup(okhla);
    await settle();
    expect(pickup().finish, isNotNull);
    await service.sendPendingWork();
    expect(api.finishes.length, 2);
    expect(api.finishes[0].$1, api.finishes[1].$1);
    expect(api.finishes[0].$2, api.finishes[1].$2);
    expect(service.results[okhla]!.collectedOrders, 1);
  });

  test(
      'a refused finish keeps the pickup open, takes the server scans and makes a new key',
      () async {
    await service.scanCode(okhla, 'LEG00001250');
    await settle();
    await api.server
        .sendScan({'scheduledPrsId': 90412, 'scannedCode': 'LEG00001277'});
    api.forced['finish'] = const PickupResponse(
        statusCode: 200, code: 'SCANS_DIFFER', message: 'Scans have changed');
    await service.finishPickup(okhla);
    await settle();
    expect(pickup().finish, isNull);
    expect(pickup().notices, ['Scans have changed']);
    expect(order('LEG00001277').isComplete, isTrue);
    await service.finishPickup(okhla);
    await settle();
    expect(api.finishes[0].$1, isNot(api.finishes[1].$1));
    expect(service.results[okhla]!.collectedOrders, 2);
  });

  test(
      'a known scan refused late is unticked, and the saved finish is not sent',
      () async {
    api.offline = true;
    await service.scanCode(okhla, 'LEG00001250');
    await service.finishPickup(okhla);
    await settle();
    api
      ..offline = false
      ..forced['scan LEG00001250'] = const PickupResponse(
          statusCode: 200,
          code: 'NOT_FOR_PICKUP',
          message: 'It was cancelled.');
    await service.sendPendingWork();
    expect(api.finishes, isEmpty);
    expect(pickup().finish, isNull);
    expect(order('LEG00001250').isStarted, isFalse);
    expect(pickup().notices.single, contains('branch staff'));
  });

  test('a number still on its way when the rider confirms stays unchecked',
      () async {
    api.holdScan = Completer();
    await service.scanCode(okhla, 'LEG00001300');
    await service.finishPickup(okhla, reason: 'PARCELS NOT READY');
    api.holdScan!.complete();
    await settle();
    final body = api.finishes.single.$2;
    expect(body['uncheckedCodes'], ['LEG00001300']);
    expect(body['orders'], isEmpty);
    expect(body['reason'], 'PARCELS NOT READY');
  });

  test('a pickup closed by the branch leaves the list with a message',
      () async {
    api.forced['scan LEG00001250'] = const PickupResponse(
        statusCode: 200, code: 'PICKUP_CLOSED', message: 'No longer open.');
    await service.scanCode(okhla, 'LEG00001250');
    await settle();
    expect(service.pickups.containsKey(okhla), isFalse);
    expect(service.notices.single, contains('branch staff'));
  });

  test('a refresh keeps ticks that were not sent yet', () async {
    api.forced['scan LEG00001250'] = const PickupResponse(statusCode: 500);
    await service.scanCode(okhla, 'LEG00001250');
    await Future.delayed(const Duration(milliseconds: 50));
    await service.fetchDetails(okhla);
    expect(order('LEG00001250').isComplete, isTrue);
  });

  test('401 keeps the scans, and another rider never sees or sends them',
      () async {
    api.forced['scan LEG00001250'] = const PickupResponse(statusCode: 401);
    await service.scanCode(okhla, 'LEG00001250');
    await settle();
    storage.riderKey = 'rider2';
    api.calls.clear();
    await service.sendPendingWork();
    expect(service.pickups, isEmpty);
    expect(api.calls, isEmpty);
    storage.riderKey = 'rider1';
    await service.sendPendingWork();
    expect(api.calls, ['scan LEG00001250']);
    expect(order('LEG00001250').isComplete, isTrue);
  });

  test('times and keys have the contract format', () async {
    expect(formatPickupTime(DateTime.utc(2026, 12, 31, 5, 12, 8)),
        '2026-12-31T10:42:08+05:30');
    api.offline = true;
    await service.finishPickup(okhla, reason: 'WAREHOUSE CLOSED');
    expect(
        pickup().finish!.idempotencyKey,
        matches(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'));
  });

  test('a 200 that is not our reply counts as no signal', () {
    final reply = PickupResponse.fromJson(200, '<html>Wi-Fi sign in</html>');
    expect(reply.statusCode, isNull);
    expect(reply.isRefused, isFalse);
  });
}
