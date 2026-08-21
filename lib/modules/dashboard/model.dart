


///Dashboard Data model
class DashboardData {
  String? emailID;
  int? total;
  int? pending;
  int? succesful;
  int? failed;

  DashboardData(
      {this.emailID, this.total, this.pending, this.succesful, this.failed});

  DashboardData.fromJson(Map<String, dynamic> json) {
    emailID = json['EmailID'];
    total = json['Total'];
    pending = json['Pending'];
    succesful = json['Succesful'];
    failed = json['Failed'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['EmailID'] = this.emailID;
    data['Total'] = this.total;
    data['Pending'] = this.pending;
    data['Succesful'] = this.succesful;
    data['Failed'] = this.failed;
    return data;
  }
}

//collected cash/payment data
class CodPaymentData {
  List<Items>? items;

  CodPaymentData({this.items});

  CodPaymentData.fromJson(Map<String, dynamic> json) {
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
  int? rESPONSE;
  String? totalPayment;
  String? cashPayments;
  String? onlinePayments;

  Items(
      {this.rESPONSE,
      this.totalPayment,
      this.cashPayments,
      this.onlinePayments});

  Items.fromJson(Map<String, dynamic> json) {
    rESPONSE = json['RESPONSE'];
    totalPayment = json['TotalPayment'];
    cashPayments = json['CashPayments'];
    onlinePayments = json['OnlinePayments'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['RESPONSE'] = this.rESPONSE;
    data['TotalPayment'] = this.totalPayment;
    data['CashPayments'] = this.cashPayments;
    data['OnlinePayments'] = this.onlinePayments;
    return data;
  }
}

