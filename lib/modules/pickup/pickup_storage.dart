import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/global.dart';

/// Saves the pickups on the phone. Tests replace this class with a simple map.
class PickupStorage {
  /// One key per rider and server, so riders who share a phone never see each
  /// other's scans. null when nobody is logged in.
  String? get riderKey {
    final token = AppStorage.token ?? '';
    final userId = AppStorage.getUser()?.userData?.userId ?? '';
    if (token.isEmpty || userId.isEmpty) return null;
    return 'warehouse_pickups_${AppStorage.getBaseUrl() ?? ''}_$userId';
  }

  String? read(String key) => box.read(key);

  Future<void> write(String key, String value) => box.write(key, value);
}
