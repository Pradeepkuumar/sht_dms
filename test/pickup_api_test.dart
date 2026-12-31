import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/modules/pickup/pickup_api.dart';
import 'package:dms_app/modules/pickup/pickup_service.dart';
import 'package:dms_app/modules/pickup/pickup_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_pickup_api.dart';

/// Records the requests and answers them with the fake server.
class RecordingProvider extends ApiProvider {
  final fake = FakePickupApi(delay: Duration.zero);
  final requests = <String, Map<String, dynamic>>{};
  Map<String, dynamic>? finishHeaders;

  @override
  Future<({int? status, dynamic body})> postForReply(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, dynamic>? headers,
  }) async {
    requests[endpoint] = body;
    final PickupResponse response;
    switch (endpoint) {
      case 'DMS/DELHOLI/pickupList':
        response = await fake.getPickups();
        break;
      case 'DMS/DELHOLI/pickupDetails':
        response = await fake.getDetails(body);
        break;
      case 'DMS/DELHOLI/pickupArrived':
        response = await fake.sendArrival(body);
        break;
      case 'DMS/DELHOLI/pickupScan':
        response = await fake.sendScan(body);
        break;
      case 'DMS/DELHOLI/pickupFinish':
        finishHeaders = headers;
        response = await fake.sendFinish(body, '');
        break;
      default:
        return (status: 404, body: null);
    }
    return (
      status: 200,
      body: {
        'success': response.success,
        'code': response.code,
        'message': response.message,
        'data': response.success ? response.data : null,
      },
    );
  }
}

class MemoryStorage implements PickupStorage {
  String? saved;
  @override
  String? get riderKey => 'rider';
  @override
  String? read(String key) => saved;
  @override
  Future<void> write(String key, String value) async => saved = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every call has the address and fields of the contract', () async {
    const key = '90031-90412';
    const ids = {'prsId': 90031, 'scheduledPrsId': 90412};
    final time = matches(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\+05:30$');
    final provider = RecordingProvider();
    final service = PickupService(PickupApi(provider), MemoryStorage());
    Future<void> settle() => Future.delayed(const Duration(milliseconds: 50));

    await service.fetchPickups();
    await service.fetchDetails(key);
    await service.markArrived(key);
    await settle();
    await service.scanCode(key, 'LEG00001234-01');
    await settle();
    final scan = provider.requests['DMS/DELHOLI/pickupScan'];
    await service.scanCode(key, 'LEG00001250');
    await settle();
    await service.finishPickup(key);
    await settle();

    expect(provider.requests['DMS/DELHOLI/pickupList'], isEmpty);
    expect(provider.requests['DMS/DELHOLI/pickupDetails'], ids);
    expect(
      provider.requests['DMS/DELHOLI/pickupArrived'],
      {...ids, 'arrivedAt': time},
    );
    expect(
      scan,
      {...ids, 'scannedCode': 'LEG00001234-01', 'scannedAt': time},
    );
    expect(provider.requests['DMS/DELHOLI/pickupFinish'], {
      ...ids,
      'finishedAt': time,
      'reason': null,
      'orders': [
        {
          'awbNumber': 'LEG00001234',
          'result': 'LEFT',
          'scannedBoxes': ['LEG00001234-01'],
          'missingBoxes': [
            'LEG00001234-02',
            'LEG00001234-03',
            'LEG00001234-04',
          ],
        },
        {
          'awbNumber': 'LEG00001250',
          'result': 'COLLECTED',
          'scannedBoxes': [],
          'missingBoxes': [],
        },
      ],
      'uncheckedCodes': [],
    });
    expect(provider.finishHeaders!['Idempotency-Key'], hasLength(36));
    expect(service.results[key]!.collectedOrders, 1);
    service.onClose();
  });

  test('a call that is not on the server yet shows an error, not a crash',
      () async {
    final service =
        PickupService(PickupApi(NotLiveProvider()), MemoryStorage());
    await service.fetchPickups();
    expect(service.errorMessage.value,
        'Pickups could not be loaded. Please try again.');
    expect(service.openCount, isNull);
    service.onClose();
  });
}

class NotLiveProvider extends ApiProvider {
  @override
  Future<({int? status, dynamic body})> postForReply(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, dynamic>? headers,
  }) async {
    return (status: 404, body: '<html>Not found</html>');
  }
}
