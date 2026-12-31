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
  String? rTOSTATUS;
  String? isOTP;
  String? helpDeskNo;
  // "PICKUP" or "DELIVERY"
  String? tASK;
  // item-check questions for a return pickup; empty when there are none
  List<QcItem> qcList = [];
  // boxes to scan before delivery; empty when the order has none (then no box scan)
  List<BoxItem> boxes = [];

  /// A return order on its pickup trip (customer's house), not the warehouse delivery trip.
  bool get isPickup => pRODUCT == "REV" && tASK == "PICKUP";

  bool get hasBoxes => boxes.isNotEmpty;
  int get scannedBoxCount => boxes.where((b) => b.isScanned).length;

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
      this.helpDeskNo,
      this.tASK,
      List<QcItem>? qcList,
      List<BoxItem>? boxes})
      : qcList = qcList ?? [],
        boxes = boxes ?? [];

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
    tASK = json['TASK'];
    final qc = json['QC_LIST'];
    qcList = qc is List
        ? qc.whereType<Map>().map((e) => QcItem.fromJson(Map<String, dynamic>.from(e))).toList()
        : [];
    final boxList = json['BOXES'];
    boxes = boxList is List
        ? boxList.whereType<Map>().map((e) => BoxItem.fromJson(Map<String, dynamic>.from(e))).toList()
        : [];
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
    data['TASK'] = this.tASK;
    data['QC_LIST'] = this.qcList.map((v) => v.toJson()).toList();
    data['BOXES'] = this.boxes.map((v) => v.toJson()).toList();
    return data;
  }
}

/// One box of an order, e.g. { "box_no": "LEG00001234-01", "scan_status": 0 }.
/// scan_status: 0 = not scanned, 1 = scanned, 2 = missing.
class BoxItem {
  static const int notScanned = 0;
  static const int scanned = 1;
  static const int missing = 2;

  String boxNo;
  int scanStatus;

  BoxItem({required this.boxNo, this.scanStatus = notScanned});

  bool get isScanned => scanStatus == scanned;
  bool get isMissing => scanStatus == missing;

  BoxItem.fromJson(Map<String, dynamic> json)
      : boxNo = json['box_no']?.toString() ?? '',
        scanStatus = int.tryParse(json['scan_status']?.toString() ?? '') ?? notScanned;

  Map<String, dynamic> toJson() => {'box_no': boxNo, 'scan_status': scanStatus};
}

/// One item-check question of a return pickup, e.g. { "name": "Colour", "value": "Blue" }.
class QcItem {
  String name;
  String value;

  QcItem({required this.name, required this.value});

  QcItem.fromJson(Map<String, dynamic> json)
      : name = json['name']?.toString() ?? '',
        value = json['value']?.toString() ?? '';

  Map<String, dynamic> toJson() => {'name': name, 'value': value};
}
