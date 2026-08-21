class OrdersData {
  List<Orders>? orders;

  OrdersData({this.orders});

  OrdersData.fromJson(Map<String, dynamic> json) {
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(new Orders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.orders != null) {
      data['orders'] = this.orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Orders {
  String? rESULTFE;
  String? dELIVERYSTATUS;
  String? emailId;
  String? aWBNUMBER;
  String? cONSIGNEEADDRESS1;
  String? cONSIGNEEADDRESS2;
  String? cONSIGNEEADDRESS3;
  String? cONSIGNEE;
  String? pINCODE;
  String? tELEPHONE;
  String? mOBILE;
  String? aCTUALWEIGHT;
  String? pRODUCT;
  String? cOLLECTABLEVALUE;
  String? cOLLECTEDCODAMOUNT;
  String? oRDERNUMBER;
  String? iTEMDESCRIPTION;
  int? customerId;
  Null? rTOSTATUS;
  String? isOTP;
  Null? helpDeskNo;

  Orders(
      {this.rESULTFE,
      this.dELIVERYSTATUS,
      this.emailId,
      this.aWBNUMBER,
      this.cONSIGNEEADDRESS1,
      this.cONSIGNEEADDRESS2,
      this.cONSIGNEEADDRESS3,
      this.cONSIGNEE,
      this.pINCODE,
      this.tELEPHONE,
      this.mOBILE,
      this.aCTUALWEIGHT,
      this.pRODUCT,
      this.cOLLECTABLEVALUE,
      this.cOLLECTEDCODAMOUNT,
      this.oRDERNUMBER,
      this.iTEMDESCRIPTION,
      this.customerId,
      this.rTOSTATUS,
      this.isOTP,
      this.helpDeskNo});

  Orders.fromJson(Map<String, dynamic> json) {
    rESULTFE = json['RESULT_FE'];
    dELIVERYSTATUS = json['DELIVERY_STATUS'];
    emailId = json['Email_Id'];
    aWBNUMBER = json['AWB_NUMBER'];
    cONSIGNEEADDRESS1 = json['CONSIGNEE_ADDRESS1'];
    cONSIGNEEADDRESS2 = json['CONSIGNEE_ADDRESS2'];
    cONSIGNEEADDRESS3 = json['CONSIGNEE_ADDRESS3'];
    cONSIGNEE = json['CONSIGNEE'];
    pINCODE = json['PINCODE'];
    tELEPHONE = json['TELEPHONE'];
    mOBILE = json['MOBILE'];
    aCTUALWEIGHT = json['ACTUAL_WEIGHT'];
    pRODUCT = json['PRODUCT'];
    cOLLECTABLEVALUE = json['COLLECTABLE_VALUE'];
    cOLLECTEDCODAMOUNT = json['COLLECTED_COD_AMOUNT'];
    oRDERNUMBER = json['ORDER_NUMBER'];
    iTEMDESCRIPTION = json['ITEM_DESCRIPTION'];
    customerId = json['CustomerId'];
    rTOSTATUS = json['RTO_STATUS'];
    isOTP = json['IsOTP'];
    helpDeskNo = json['HelpDeskNo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['RESULT_FE'] = this.rESULTFE;
    data['DELIVERY_STATUS'] = this.dELIVERYSTATUS;
    data['Email_Id'] = this.emailId;
    data['AWB_NUMBER'] = this.aWBNUMBER;
    data['CONSIGNEE_ADDRESS1'] = this.cONSIGNEEADDRESS1;
    data['CONSIGNEE_ADDRESS2'] = this.cONSIGNEEADDRESS2;
    data['CONSIGNEE_ADDRESS3'] = this.cONSIGNEEADDRESS3;
    data['CONSIGNEE'] = this.cONSIGNEE;
    data['PINCODE'] = this.pINCODE;
    data['TELEPHONE'] = this.tELEPHONE;
    data['MOBILE'] = this.mOBILE;
    data['ACTUAL_WEIGHT'] = this.aCTUALWEIGHT;
    data['PRODUCT'] = this.pRODUCT;
    data['COLLECTABLE_VALUE'] = this.cOLLECTABLEVALUE;
    data['COLLECTED_COD_AMOUNT'] = this.cOLLECTEDCODAMOUNT;
    data['ORDER_NUMBER'] = this.oRDERNUMBER;
    data['ITEM_DESCRIPTION'] = this.iTEMDESCRIPTION;
    data['CustomerId'] = this.customerId;
    data['RTO_STATUS'] = this.rTOSTATUS;
    data['IsOTP'] = this.isOTP;
    data['HelpDeskNo'] = this.helpDeskNo;
    return data;
  }
}
