import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/appConstants/appConstants.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/core/network/base_api_response.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/modules/login/model.dart';
import 'package:dms_app/modules/order_detail/box_scan_view.dart';
import 'package:dms_app/modules/order_detail/qr_payment_data_model.dart';
import 'package:dms_app/modules/order_list/order_data_model.dart';
import 'package:dms_app/modules/order_detail/response_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:signature/signature.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';


LatLng? _googleGeocodingParse(String body) {
  try {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final status = data['status'] as String?;
    if (status != 'OK') return null;

    final results = data['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;

    final geometry = (results.first as Map<String, dynamic>)['geometry']
        as Map<String, dynamic>?;
    final loc = geometry?['location'] as Map<String, dynamic>?;
    if (loc == null) return null;

    final lat = (loc['lat'] as num).toDouble();
    final lng = (loc['lng'] as num).toDouble();
    return LatLng(lat, lng);
  } catch (_) {
    return null;
  }
}

List<LatLng> _osrmRouteParse(String body) {
  try {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final routes = data['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return <LatLng>[];

    final geometry = routes.first['geometry'] as Map<String, dynamic>?;
    final coords = geometry?['coordinates'] as List<dynamic>?;
    if (coords == null) return <LatLng>[];

    return coords
        .map((point) => point as List<dynamic>)
        .where((point) => point.length >= 2)
        .map((point) => LatLng(
              (point[1] as num).toDouble(),
              (point[0] as num).toDouble(),
            ))
        .toList();
  } catch (_) {
    return <LatLng>[];
  }
}

class OrderDetailController extends GetxController  {

  Future<Uint8List> _rotateResizeSignaturePng(Uint8List pngBytes) async {
    try {
      final decoded = img.decodeImage(pngBytes);
      if (decoded == null) return pngBytes;
     // final rotated = img.copyRotate(decoded, angle: 90);
      final resized = img.copyResize(decoded, width: 500, height: 500);

      final encoded = img.encodePng(resized);
      return Uint8List.fromList(encoded);
    } catch (_) {
      return pngBytes;
    }
  }

  final isLoading = true.obs;
  late ApiProvider api;
  var user = LoginData();
  var order = Orders().obs;
  final qrPaymentData = QrPaymentData().obs;
  final isOtpVerified = false.obs;
  final showOtpView = false.obs;
  final otpCode = ''.obs;
  final deliveredTo = 'Self'.obs;
  final deliveredToName = TextEditingController();
  final collectedAmount = TextEditingController();
  final podImage = Rx<File?>(null);
  final podImageBase64 = "".obs;
  final signature = Rx<Uint8List?>(null);
  final signatureBase64 = "".obs;
  final currentLocation = Rxn<LatLng>();
  final deliveryLocation = Rxn<LatLng>();
  final routePoints = <LatLng>[].obs;
  final isRouteLoading = false.obs;
  final isShowMapView = false.obs;
  final routeError = ''.obs;
  final isMapReady = false.obs;
  var undeliveredReasonsData = <Items>[].obs;
  var paymentVerificationData = QrPaymentVerificationData().obs;
  var isOnlinePaymentVerified = false.obs;
  var paymentMode = "".obs;
  var undeliveredReason = Items().obs;
  var orderType = "".obs;
  // return pickup: one PASS tick per QC_LIST question
  final qcPass = <bool>[].obs;

  // box scan: a working copy of order.boxes; empty → no box scan, delivery works as before
  final boxes = <BoxItem>[].obs;
  final manualBoxNo = TextEditingController();
  final boxScanMessage = ''.obs;
  final boxScanMessageOk = true.obs;
  bool _boxRequestBusy = false;
  bool get isBoxRequestBusy => _boxRequestBusy;

  bool get isPickup => order.value.isPickup;
  bool get allQcPassed => qcPass.every((pass) => pass);
  bool get hasBoxes => boxes.isNotEmpty;
  int get scannedBoxCount => boxes.where((b) => b.isScanned).length;
  List<BoxItem> get boxesNotScanned => boxes.where((b) => !b.isScanned).toList();

  Completer<void>? _mapReadyCompleter;
  late Position position;
  var mapsKEy = "";

  Future<LatLng?> _parseGoogleGeocodingIsolate(String body) async {
    return compute(_googleGeocodingParse, body);
  }

  Future<List<LatLng>> _parseOsrmRouteIsolate(String body) async {
    isShowMapView.value = true;
    return compute(_osrmRouteParse, body);
  }

  @override
  void onInit() {
    mapsKEy = dotenv.get('MAPS_KEY');
     var arguments = Get.arguments ;
     order.value = arguments["order"];
     orderType.value = arguments["type"];
     qcPass.value = List<bool>.filled(order.value.qcList.length, false);
     boxes.value = order.value.boxes
         .map((b) => BoxItem(boxNo: b.boxNo, scanStatus: b.scanStatus))
         .toList();
    api = Get.find<ApiProvider>();
    user = AppStorage.getUser() ?? LoginData();
    isLoading.value = false;
    super.onInit();
  }

  @override
  void onClose() {
    manualBoxNo.dispose();
    super.onClose();
  }

  @override
  void onReady() async {
    await getCurrentLocation();
    collectedAmount.text = order.value.cOLLECTABLEVALUE ?? "";
    deliveredTo.value == 'Self'  ? deliveredToName.text = order.value.cONSIGNEE ?? "" :  "" ;
    getUndeliveredReasons();
    super.onReady();
  }

  Future<bool> _handleLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      utils.errorSnackBar(
        'Location Disabled',
        'Please enable location services to continue.',
      );
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        utils.errorSnackBar(
          'Permission denied',
          'Location permission is required to fetch your current location.',
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      utils.errorSnackBar(
        'Permission permanently denied',
        'Please enable location permission from app settings.',
      );
      return false;
    }
    return true;
  }

  Future<void> getCurrentLocation() async {
    if (!await _handleLocationPermission()) {
      return;
    }

    position = await Geolocator.getCurrentPosition(
      locationSettings:
          const LocationSettings(accuracy: LocationAccuracy.high),
    );
    currentLocation.value = LatLng(position.latitude, position.longitude);
  }

  String get deliveryAddress {
    final addressParts = <String?>[
      order.value.cONSIGNEEADDRESS1,
      order.value.pINCODE,
    ];
    return addressParts
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(', ');
  }

  Future<void> loadDeliveryLocation() async {
    final query = deliveryAddress.trim();

    utils.showLoadingDialog("Loading Route Details...");

    if (query.isEmpty) {
      routeError.value = 'Delivery address is not available.';
      utils.closeLoadingDialog();
      return;
    }

    isRouteLoading.value = true;
    routeError.value = '';
    routePoints.clear();

    try {
      _mapReadyCompleter ??= Completer<void>();

      final bool success = await _fetchFromGoogleGeocoding(query);

      if (!success) {
        routeError.value = 'Unable to fetch delivery location.';
        return;
      }
      await _loadRoutePolyline();
      if (!(_mapReadyCompleter?.isCompleted ?? true)) {
        await _mapReadyCompleter?.future
            .timeout(const Duration(seconds: 5), onTimeout: () {
          utils.closeLoadingDialog();
        });
      }
    } catch (e) {
      routeError.value = 'Failed to load delivery location.';
      debugPrint('Location Error: $e');
    } finally {
      isRouteLoading.value = false;
      utils.closeLoadingDialog();
    }
  }

  void markMapReady() {
    if (isMapReady.value) return;
    isMapReady.value = true;
    if (_mapReadyCompleter != null && !(_mapReadyCompleter?.isCompleted ?? true)) {
      _mapReadyCompleter?.complete();
    
    }
  }

  /// ===============================
  /// GOOGLE GEOCODING API
  /// ===============================
  Future<bool> _fetchFromGoogleGeocoding(String query) async {
    final apiKey = mapsKEy;

    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/geocode/json',
        {
          'address': query,
          'key': apiKey,
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        debugPrint('Google Geocoding HTTP error: ${response.statusCode}');
        return false;
      }

      final parsed = await _parseGoogleGeocodingIsolate(response.body);
      if (parsed == null) return false;

      deliveryLocation.value = parsed;
      debugPrint('Location loaded from Google Geocoding: ${parsed.latitude}, ${parsed.longitude}');
      return true;
    } catch (e) {
      debugPrint('Google Geocoding Error: $e');
      return false;
    }
  }

  Future<void> _loadRoutePolyline() async {
    final current = currentLocation.value;
    final delivery = deliveryLocation.value;
    if (current == null || delivery == null) return;

    try {
      final uri = Uri.https(
        'router.project-osrm.org',
        '/route/v1/driving/${current.longitude},${current.latitude};${delivery.longitude},${delivery.latitude}',
        {'overview': 'full', 'geometries': 'geojson'},
      );

      final response = await http.get(uri, headers: {
        'User-Agent': 'app_dms/1.0',
      });

      if (response.statusCode != 200) return;

      final points = await _parseOsrmRouteIsolate(response.body);
      routePoints.value = points;
    } catch (_) {
      // ignore route fetch errors; fallback to address text
    }
  }

  Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'DELIVERED':
        return const Color(0xFF10B981);
      case 'OFD':
        return const Color(0xFF3B82F6);
      case 'UNDELIVERED':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Future<void> getPaymentQr() async {
    isLoading.value = true;
    utils.showLoadingDialog("Generating Qr Please wait...");
    try {
      final model = {
        apiKeys.email: user.userData?.emailId.toString(),
        apiKeys.awbNo: order.value.aWBNUMBER.toString(),
      };

      final response = await api.postRequest(
        apiEndPoints.DMS + apiEndPoints.getPaymentQr,
        model,
        null,
      );

      final result = BaseApiResponse.fromJson(response);
      if (result.data != null) {
        qrPaymentData.value = QrPaymentData.fromJson(result.data);
        utils.closeLoadingDialog();
      }
    } catch (e) {
      utils.errorDialog('something went wrong please try again after sometime');
      utils.closeLoadingDialog();
    } finally {
      isLoading.value = false;
      utils.closeLoadingDialog();
    }
  }

  Future<void> getUndeliveredReasons() async {
    isLoading.value = true;
    try {
      final model = {
        apiKeys.statusCodeID: "0",
        // pickups use the reverse (Not Picked) reasons
        "Type": isPickup ? "REVERSE" : "forward"
      };

      final response = await api.postRequest(
        apiEndPoints.DMS + apiEndPoints.getStatusCode,
        model,
        null,
      );

      if (response is List) {
        undeliveredReasonsData.value =
            response.map((e) => Items.fromJson(e)).toList();
      }
    } catch (e) {
      utils.errorDialog('something went wrong please try again after sometime');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkOnlinePaymentStatus() async {
    isLoading.value = true;
    utils.showLoadingDialog("Checking Payment Status...");
    try {

      final model = {
        apiKeys.awbNo: order.value.aWBNUMBER,
      };

      final response = await api.postRequest(
        apiEndPoints.DMS + apiEndPoints.verifyQRPayment,
        model,
        null,
      );

      final result = BaseApiResponse.fromJson(response);
      if (result.data != null) {
        paymentVerificationData.value = QrPaymentVerificationData.fromJson(result.data);
        if(paymentVerificationData.value.response == "1"){
          isOnlinePaymentVerified.value = true;
        } else {
          utils.errorSnackBar("Error", result.message ?? "");
        }
      }
      utils.closeLoadingDialog();
    } catch (e) {
      utils.errorSnackBar("",'something went wrong please try again after sometime');
      utils.closeLoadingDialog();
    } 
  }
  

  Future<void> showPaymentQrFullScreen() async {
    await getPaymentQr();

    final url = qrPaymentData.value.imageUrl;
    if (url == null || url.trim().isEmpty) {
      utils.errorSnackBar(
        'QR not available',
        'Payment QR image url is missing from the API response.',
      );
      return;
    }
  }

  Future<void> reSendOtp() async {
    isLoading.value = true;
    utils.showLoadingDialog("Sending OTP ...");
    try {
      final model = {
        apiKeys.awb_no: order.value.aWBNUMBER.toString(),
      };

      final response = await api.postRequest(
        apiEndPoints.DMS + apiEndPoints.resendOTP,
        model,
        null,
      );

      final result = BaseApiResponse.fromJson(response);
      utils.closeLoadingDialog();
      if (result.success == true) {

        utils.successSnackBar(
          'OTP Sent',
          'An OTP has been sent to your registered mobile number.',
        );
      }
    } catch (e) {
      utils.errorDialog('something went wrong please try again after sometime');
      utils.closeLoadingDialog();
    }
  }

  Future<void> verifyOtp() async {
    isLoading.value = true;
    utils.showLoadingDialog("verifying OTP ...");
    try {
      final model = {
        apiKeys.otp: otpCode.value,
        apiKeys.awb_no: order.value.aWBNUMBER.toString(),
      };

      final response = await api.postRequest(
        apiEndPoints.DMS + apiEndPoints.verifyOTP,
        model,
        null,
      );

      final result = BaseApiResponse.fromJson(response);
      var otpData = VerifyOTPData.fromJson(result.data);
      if (otpData.rESPONSE == "1") {
        utils.closeLoadingDialog();
        isOtpVerified.value = true;
        utils.successSnackBar('OTP Verified', 'OTP verified successfully.');
      } else {
        utils.closeLoadingDialog();
        utils.errorSnackBar("", otpData.mESSAGE.toString());
      }
    } catch (e) {
      utils.errorDialog('something went wrong please try again after sometime');
      utils.closeLoadingDialog();
    }
  }

  /// Makes sure we have the driver's location before saving. If it is missing,
  /// asks for it (permission prompt included) and waits, so the save carries on
  /// afterwards instead of stopping at the prompt.
  Future<bool> _ensureLocation() async {
    if (currentLocation.value != null) return true;
    try {
      await getCurrentLocation();
    } catch (e) {
      debugPrint('Location Error: $e');
    }
    if (currentLocation.value == null) {
      utils.errorSnackBar("Warning", "please enable location");
      return false;
    }
    return true;
  }

  Future<void> markOrderDeliverUnDeliver(String type) async {
    if (!await _ensureLocation()) return;

    if(type == DELIVERED){
      if(order.value.isOTP == "1" && !isOtpVerified.value){
        utils.errorSnackBar("Error", "Please verify customer OTP");
        return;
      }
      if(deliveredToName.text.isEmpty){
          utils.errorSnackBar("Error", "Please enter delivered to name");
          return;
      }
      if(order.value.pRODUCT == "COD" && collectedAmount.text.isEmpty){
         utils.errorSnackBar("Error", "Please enter COD amount");
         return;
      }
      // if(podImage.value == null){
      //   utils.errorSnackBar("Error", "Please upload proof of delivery");
      //    return;
      // }
      // if(signature.value == null){
      //   utils.errorSnackBar("Error", "Please upload customer signature");
      //    return;
      // }
      if(order.value.pRODUCT == "COD" && paymentMode.value.isEmpty){
         utils.errorSnackBar("Error", "Please select order payment mode");
         return;
      }
      if(paymentMode.value == "Online" && !isOnlinePaymentVerified.value){
         utils.errorSnackBar("Error", "Please Verify Online Payment Status");
         return;
      }
      // Boxes not scanned: ask first; proceeding marks them missing (scan_box status 2)
      if (hasBoxes && boxesNotScanned.isNotEmpty) {
        final carryOn = await _confirmBoxesNotScanned();
        if (!carryOn) return;
      }

    }else{
      if(undeliveredReason.value.statusCode == null){
        utils.errorSnackBar("Error", "Please select a un-delivered reason");
        return;
      }
    }

    isLoading.value = true;
    utils.showLoadingDialog("Updating Order Please wait ...");
    try {
      final model = {
        apiKeys.emailID: user.userData?.emailId.toString(),
        apiKeys.awbNumber: order.value.aWBNUMBER.toString(),
        apiKeys.orderId: order.value.oRDERNUMBER.toString(),
        apiKeys.relation: deliveredTo.value,
        apiKeys.name: deliveredToName.text,
        apiKeys.latitude: currentLocation.value?.latitude.toString(),
        apiKeys.longitude: currentLocation.value?.longitude.toString(),
        apiKeys.signature: signatureBase64.value,
        apiKeys.image: podImageBase64.value,
        apiKeys.CodAmountFe: collectedAmount.text,
        apiKeys.deliveryStatus: type == DELIVERED ? DELIVERED : UNDELIVERED,
        apiKeys.DeliveredCode: type == DELIVERED ? "999" : undeliveredReason.value.statusCode,
        apiKeys.PaymentCollectedType: type == DELIVERED ? paymentMode.value : "",
        apiKeys.product: order.value.pRODUCT,
        // boxes scanned on this order, comma separated; the backend marks the others missing
        if (type == DELIVERED && hasBoxes)
          apiKeys.scannedBoxes: boxes.where((b) => b.isScanned).map((b) => b.boxNo).join(','),

      };
      final response = await api.postRequest(
        apiEndPoints.DMS+apiEndPoints.markOrderDeliverUnDeliver,
        model,
        null,
      );

      final result = BaseApiResponse.fromJson(response);
      utils.closeLoadingDialog();
      if (result.success == true) {
        utils.dialogSuccess("Order Status Updated Successfully", (){
            Get.back();
            Get.back();
        });
      }else {
        utils.errorDialog(result.message);
      }
    } catch (e) {
      utils.errorDialog('something went wrong please try again after sometime');
      utils.closeLoadingDialog();
    }
  }

  // ─────────────────────────────────────────────
  //  Box scan
  // ─────────────────────────────────────────────

  void openBoxScanner() {
    boxScanMessage.value = '';
    Get.to(() => const BoxScanView());
  }

  /// Sends box numbers to scan_box with [status] (BoxItem.scanned, 1, for each scan).
  /// Returns null on success, else the message to show.
  Future<String?> _sendBoxStatus(List<String> boxNos, int status) async {
    try {
      final model = {
        apiKeys.status: status,
        apiKeys.boxNo: boxNos[0],
        apiKeys.awbNumber: order.value.aWBNUMBER.toString(),
        apiKeys.emailID: user.userData?.emailId.toString(),
      };
      final response = await api.postRequestKeepErrorBody(
        apiEndPoints.DMS + apiEndPoints.scanBox,
        model,
      );
      if (response is! Map<String, dynamic>) return 'Box update failed. Please try again.';
      final result = BaseApiResponse.fromJson(response);
      if (result.success == true) return null;
      return (result.message ?? '').isNotEmpty ? result.message : 'Box update failed. Please try again.';
    } catch (e) {
      debugPrint('Scan box error: $e');
      return 'something went wrong please try again after sometime';
    }
  }

  /// A box number from the camera or typed with Add: both do the same thing.
  Future<void> onBoxCode(String raw) async {
    final code = raw.trim();
    if (code.isEmpty || _boxRequestBusy) return;

    final index = boxes.indexWhere((b) => b.boxNo.toUpperCase() == code.toUpperCase());
    if (index == -1) {
      _setBoxMessage('$code is not in this order', false);
      return;
    }
    final box = boxes[index];
    if (box.isScanned) {
      _setBoxMessage('${box.boxNo} already scanned', true);
      return;
    }

    _boxRequestBusy = true;
    _setBoxMessage('Saving ${box.boxNo} ...', true);
    final error = await _sendBoxStatus([box.boxNo], BoxItem.scanned);
    _boxRequestBusy = false;

    if (error != null) {
      _setBoxMessage(error, false);
      return;
    }
    box.scanStatus = BoxItem.scanned;
    boxes.refresh();
    manualBoxNo.clear();
    _setBoxMessage('${box.boxNo} scanned · saved', true);
  }

  void _setBoxMessage(String message, bool ok) {
    boxScanMessage.value = message;
    boxScanMessageOk.value = ok;
  }

  /// Shown when Deliver is tapped with boxes not scanned. "Yes, proceed" returns true
  /// (the delivery is saved and the backend marks the unscanned boxes missing);
  /// "Scan remaining boxes" opens the scanner.
  Future<bool> _confirmBoxesNotScanned() async {
    final pending = boxesNotScanned;
    final choice = await Get.bottomSheet<String>(
      BoxesNotScannedSheet(
        pending: pending,
        scannedCount: scannedBoxCount,
        totalCount: boxes.length,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );

    if (choice == 'scan') {
      openBoxScanner();
      return false;
    }
    // proceed: the save call sends only the scanned boxes (scannedBoxes);
    // the backend marks the rest missing
    return choice == 'proceed';
  }

  // ─────────────────────────────────────────────
  //  Return pickup
  // ─────────────────────────────────────────────

  void toggleQcPass(int index, bool value) {
    if (index < 0 || index >= qcPass.length) return;
    qcPass[index] = value;
  }

  /// "Picked" when every check has PASS ticked; otherwise asks the driver to
  /// confirm the item doesn't match, then sends QC_FAILED.
  Future<void> onPickedOrQcFailed() async {
    if (allQcPassed) {
      await submitPickup(PICKED);
      return;
    }
    final confirmed = await _showQcFailedSheet();
    if (confirmed == true) {
      await submitPickup(QC_FAILED);
    }
  }

  /// Bottom sheet asking the driver to confirm QC Failed. Shows every check as a
  /// card (label, full-width expected value, PASS / Not matching pill).
  /// Returns true on "Yes, mark QC Failed".
  Future<bool?> _showQcFailedSheet() {
    const failColor = Color(0xFFC2410C);
    const failText = Color(0xFF9A3412);
    final qcList = order.value.qcList;

    Widget pill(bool pass) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: pass ? const Color(0xFFE8F5E9) : const Color(0xFFFFEDD5),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            pass ? 'PASS' : 'Not matching',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: pass ? const Color(0xFF1B5E20) : failText,
            ),
          ),
        );

    Widget checkCard(int i) {
      final pass = qcPass[i];
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: pass ? AppColors.white : const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: pass ? AppColors.grey200 : const Color(0xFFFDBA74),
            width: pass ? 1 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    qcList[i].name.toUpperCase(),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: AppColors.grey600),
                  ),
                ),
                pill(pass),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              qcList[i].value,
              style: const TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w600, color: AppColors.black),
            ),
          ],
        ),
      );
    }

    // Failing checks first, so the reason is visible without scrolling.
    final displayOrder = [
      for (var i = 0; i < qcList.length; i++) if (!qcPass[i]) i,
      for (var i = 0; i < qcList.length; i++) if (qcPass[i]) i,
    ];

    return Get.bottomSheet<bool>(
      SafeArea(
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.85),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.grey300, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 56, height: 56,
                          decoration: const BoxDecoration(color: Color(0xFFFFEDD5), shape: BoxShape.circle),
                          child: const Icon(Icons.warning_amber_rounded, color: failColor, size: 28),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('Mark as QC Failed?',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black)),
                      const SizedBox(height: 4),
                      const Text("Don't pick up. The item stays with the customer.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, height: 1.45, color: AppColors.grey600)),
                      const SizedBox(height: 18),
                      const Text('CHECK RESULTS',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: AppColors.grey600)),
                      const SizedBox(height: 8),
                      for (final i in displayOrder) ...[
                        checkCard(i),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, size: 18, color: AppColors.secondColor),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text('Missed a tick? Go back and mark it PASS.',
                                style: TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF1F2A44))),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: failColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Yes, mark QC Failed',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Get.back(result: false),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.mainColor, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Go back',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.mainColor)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// Sends the pickup result to rvpPickup. [result] is PICKED, QC_FAILED or NOT_PICKED.
  Future<void> submitPickup(String result) async {
    if (result == NOT_PICKED && undeliveredReason.value.statusCode == null) {
      utils.errorSnackBar("Error", "Please select a not picked reason");
      return;
    }
    if (!await _ensureLocation()) return;

    final qc = result == NOT_PICKED
        ? <Map<String, dynamic>>[]
        : [
            for (var i = 0; i < order.value.qcList.length; i++)
              {
                'name': order.value.qcList[i].name,
                'value': order.value.qcList[i].value,
                'pass': qcPass[i],
              }
          ];

    isLoading.value = true;
    utils.showLoadingDialog("Updating Pickup Please wait ...");
    try {
      final model = {
        apiKeys.emailID: user.userData?.emailId.toString(),
        apiKeys.awbNumber: order.value.aWBNUMBER.toString(),
        apiKeys.result: result,
        apiKeys.reasonCode: result == NOT_PICKED ? undeliveredReason.value.statusCode : 0,
        apiKeys.qc: qc,
        apiKeys.latitude: currentLocation.value?.latitude.toString(),
        apiKeys.longitude: currentLocation.value?.longitude.toString(),
        apiKeys.photo: result == NOT_PICKED ? "" : podImageBase64.value,
      };

      final response = await api.postRequestKeepErrorBody(
        apiEndPoints.DMS + apiEndPoints.rvpPickup,
        model,
      );

      utils.closeLoadingDialog();
      if (response is! Map<String, dynamic>) {
        utils.fullMessageDialog("Pickup not saved", null);
        return;
      }
      final apiResult = BaseApiResponse.fromJson(response);
      if (apiResult.success == true) {
        utils.dialogSuccess("Pickup Updated Successfully", () {
          Get.back();
          Get.back();
        });
      } else {
        utils.fullMessageDialog("Pickup not saved", apiResult.message);
      }
    } catch (e) {
      debugPrint('Pickup Error: $e');
      utils.fullMessageDialog("Pickup not saved", 'something went wrong please try again after sometime');
    } finally {
      isLoading.value = false;
    }
  }

  showProofOfDeliveryDialog() {
    return utils.showCustomDialog(
      title: "Need your action",
      middleText: "Please Choose method for POD",
      buttons: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () =>{ capturePodImage(),
                Get.back()
                },
                icon: const Icon(Icons.camera_alt, color: AppColors.mainColor),
                label: const Text('Camera', style: TextStyle(color: AppColors.mainColor)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.mainColor),
                  backgroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => { pickPodImage(),
                Get.back() },
                icon: const Icon(Icons.photo_library, color: AppColors.mainColor),
                label: const Text('Gallery', style: TextStyle(color: AppColors.mainColor)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.mainColor),
                  backgroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> capturePodImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera,imageQuality: 70);
    if (image != null) {
      File imageFile = File(image.path);
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      podImage.value = imageFile;
      podImageBase64.value = base64Image;
    }
  }

  Future<void> pickPodImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery,imageQuality: 50);
    if (image != null) {
     File imageFile = File(image.path);
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      podImage.value = imageFile;
      podImageBase64.value = base64Image;
    }
  }

  Future<void> captureSignature(BuildContext context) async {
    final signaturePad = Signature(
      controller: SignatureController(),
      height: 300,
      width:  280,
      backgroundColor: Colors.white,
    );
    
    await Get.dialog(
      Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   const Text('Sign Here',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                       InkWell(
                        onTap: (){
                          Get.back();
                        },
                        child: const Icon(Icons.cancel,color: AppColors.red400,))
                 ],
               ),
              const SizedBox(height: 16),
              signaturePad,
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => signaturePad.controller.clear(),
                    child: const Text('Clear', style: TextStyle(color: AppColors.red400)),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () async {
                      final data = await signaturePad.controller.toPngBytes();
                      if (data != null) {
                        
                        final Uint8List rotatedResized = await _rotateResizeSignaturePng(data);

                        signature.value = rotatedResized;
                        signatureBase64.value = base64Encode(rotatedResized);
                        Get.back();
                      }
                    },
                    child: const Text('Save', style: TextStyle(color: AppColors.green900)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }


}

