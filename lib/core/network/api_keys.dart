class ApiKeys {

  final String feCode = "fe_code";
  final String password = "Password";
  final String status = "status";
  final String deviceToken = "device_token";
  final String apiToken = "api_token";
  final String userID = "user_id";
  final String markAttendance = "mark_attendance";
  final String latitude = "latitude";
  final String longitude = "longitude";
  final String driverCurrentLocation = "driver/current-location";
  final String awbNo = "AWB_NUMBER";
  final String awbNumber = "awbNumber";
  final String awb_no = "AWB_NO";
  final String otp = "OTP";
  final String fcmToken = "fcm_token";
  final String email = "Email";
  final String emailID = "EmailId";
  final String statusCodeID = "StatusCodeId";
  final String par = "par";
  final String locations = "locations";
  final String merchantId = "merchant_id";
  final String locationId = "location_id";
  final String filter = "filter";
  final String days = "days";
  final String userName = "UserName";
  final String orderId = "orderId";
  final String relation = "relation";
  final String name = "name";
  final String product = "product";
  final String signature = "signature";
  final String image = "image";
  final String CodAmountFe = "CodAmountFe";
  final String deliveryStatus = "deliveryStatus";
  final String DeliveredCode = "DeliveredCode";
  final String PaymentCollectedType = "PaymentCollectedType";
  // return pickup (rvpPickup)
  final String result = "result";
  final String reasonCode = "reasonCode";
  final String qc = "qc";
  final String photo = "photo";

}

class ApiEndpoints {
  final String DMS = "DMS";
  final String api = "api";
  final String login = "/DELHOLI/apploginV2";
  final String dashboardData = "/DELHOLI/dashboard";
  //getAll Orders assigned to rider
  final String activeOrders = "/DELHOLI/getAll";
  final String getPaymentQr = "/DELHOLI/QRPayments";
  final String verifyOTP = "/DELHOLI/VerifyOTP";
  final String resendOTP = "/DELHOLI/ResendOTP";
  //fetch driver collected amount
  final String codAmount = "/DELHOLI/CODAmount";

  final String verifyQRPayment = "/DELHOLI/VerifyQRPayment";
  //get Undelivered Reasons
  final String getStatusCode = "/DELHOLI/GetStatusCode";
  // mark Order Delivered/Undelivered
  final String markOrderDeliverUnDeliver = "/DELHOLI/save";
  // return pickup result: PICKED / QC_FAILED / NOT_PICKED (name may change when finalised)
  final String rvpPickup = "/DELHOLI/rvpPickup";
}