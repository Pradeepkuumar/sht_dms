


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
class CodAmountData {
  List<CodAmountItem>? items;

  CodAmountData({
    this.items,
  });

  CodAmountData.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <CodAmountItem>[];

      json['items'].forEach((v) {
        items!.add(CodAmountItem.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items?.map((v) => v.toJson()).toList(),
    };
  }
}


class CodAmountItem {
  int? response;
  String? totalPayment;
  String? cashPayments;
  String? onlinePayments;

  CodAmountItem({
    this.response,
    this.totalPayment,
    this.cashPayments,
    this.onlinePayments,
  });

  CodAmountItem.fromJson(Map<String, dynamic> json) {
    response = json['RESPONSE'];
    totalPayment = json['TotalPayment']?.toString() ?? "";
    cashPayments = json['CashPayments']?.toString() ?? "";
    onlinePayments = json['OnlinePayments']?.toString() ?? "";
  }

  Map<String, dynamic> toJson() {
    return {
      'RESPONSE': response,
      'TotalPayment': totalPayment,
      'CashPayments': cashPayments,
      'OnlinePayments': onlinePayments,
    };
  }
}

