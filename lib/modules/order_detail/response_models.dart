//OTP Response Data
class VerifyOTPData {
  String? oTP;
  String? rESPONSE;
  String? mESSAGE;

  VerifyOTPData({this.oTP, this.rESPONSE, this.mESSAGE});

  VerifyOTPData.fromJson(Map<String, dynamic> json) {
    oTP = json['OTP'];
    rESPONSE = json['RESPONSE'];
    mESSAGE = json['MESSAGE'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['OTP'] = this.oTP;
    data['RESPONSE'] = this.rESPONSE;
    data['MESSAGE'] = this.mESSAGE;
    return data;
  }
}

//Qr payment verification data
class QrPaymentVerificationData {
  String? generatedRazorpayOrderId;
  String? response;
  String? receivedAmount;

  QrPaymentVerificationData(
      {this.generatedRazorpayOrderId, this.response, this.receivedAmount});

  QrPaymentVerificationData.fromJson(Map<String, dynamic> json) {
    generatedRazorpayOrderId = json['generated_razorpay_order_id'];
    response = json['response'];
    receivedAmount = json['receivedAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['generated_razorpay_order_id'] = this.generatedRazorpayOrderId;
    data['response'] = this.response;
    data['receivedAmount'] = this.receivedAmount;
    return data;
  }
}


// Undelivered Reasons Data
class UndeliveredReasonsData {
  List<Items>? items;

  UndeliveredReasonsData({this.items});

  UndeliveredReasonsData.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(new Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.items != null) {
      data['items'] = this.items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Items {
  int? statusCodeId;
  int? statusCode;
  String? message;
  String? statusType;

  Items({this.statusCodeId, this.statusCode, this.message, this.statusType});

  Items.fromJson(Map<String, dynamic> json) {
    statusCodeId = json['StatusCodeId'];
    statusCode = json['StatusCode'];
    message = json['Message'];
    statusType = json['StatusType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['StatusCodeId'] = this.statusCodeId;
    data['StatusCode'] = this.statusCode;
    data['Message'] = this.message;
    data['StatusType'] = this.statusType;
    return data;
  }
}




