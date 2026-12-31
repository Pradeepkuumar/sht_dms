import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/global.dart';

/// The server's answer to a pickup call.
class PickupResponse {
  /// HTTP status. null when no answer came, e.g. no signal.
  final int? statusCode;
  final bool success;

  /// e.g. SCANNED, NOT_BOOKED, PICKUP_CLOSED
  final String code;
  final String message;
  final Map<String, dynamic> data;

  const PickupResponse({
    this.statusCode,
    this.success = false,
    this.code = '',
    this.message = '',
    this.data = const {},
  });

  factory PickupResponse.fromJson(int? statusCode, dynamic json) {
    if (json is! Map) {
      // 200 without our JSON is not our server, e.g. a Wi-Fi sign-in page
      return PickupResponse(statusCode: statusCode == 200 ? null : statusCode);
    }
    final data = json['data'];
    return PickupResponse(
      statusCode: statusCode,
      success: statusCode == 200 && json['success'] == true,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: data is Map ? Map<String, dynamic>.from(data) : const {},
    );
  }

  bool get isNoSignal => statusCode == null;
  bool get isSignedOut => statusCode == 401;

  /// The server said no. Sending the same request again will not help.
  bool get isRefused =>
      !success && (statusCode == 200 || statusCode == 400 || statusCode == 413);

  /// The pickup was closed, or given to another rider.
  bool get isPickupClosed =>
      isRefused && (code == 'PICKUP_CLOSED' || code == 'NOT_YOURS');

  String messageOr(String fallback) => message.isNotEmpty ? message : fallback;
}

/// The five warehouse pickup calls.
class PickupApi {
  final ApiProvider _api;

  PickupApi(this._api);

  Future<PickupResponse> getPickups() {
    return _post(apiEndPoints.pickupList, {});
  }

  Future<PickupResponse> getDetails(Map<String, dynamic> model) {
    return _post(apiEndPoints.pickupDetails, model);
  }

  Future<PickupResponse> sendArrival(Map<String, dynamic> model) {
    return _post(apiEndPoints.pickupArrived, model);
  }

  Future<PickupResponse> sendScan(Map<String, dynamic> model) {
    return _post(apiEndPoints.pickupScan, model);
  }

  Future<PickupResponse> sendFinish(
      Map<String, dynamic> model, String idempotencyKey) {
    return _post(
      apiEndPoints.pickupFinish,
      model,
      headers: {'Idempotency-Key': idempotencyKey},
    );
  }

  Future<PickupResponse> _post(
    String endpoint,
    Map<String, dynamic> model, {
    Map<String, dynamic>? headers,
  }) async {
    final response = await _api.postForReply(
      apiEndPoints.DMS + endpoint,
      model,
      headers: headers,
    );
    return PickupResponse.fromJson(response.status, response.body);
  }
}
