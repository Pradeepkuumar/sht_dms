// QR code scan result model (Razorpay UPI QR response)

class QrPaymentData {
  String? id;
  String? entity;
  int? createdAt;
  String? name;
  String? usage;
  String? type;
  String? imageUrl;
  int? paymentAmount;
  String? status;
  String? description;
  bool? fixedAmount;
  int? paymentsAmountReceived;
  int? paymentsCountReceived;
  Notes? notes;
  String? customerId;
  int? closeBy;

  QrPaymentData({
    this.id,
    this.entity,
    this.createdAt,
    this.name,
    this.usage,
    this.type,
    this.imageUrl,
    this.paymentAmount,
    this.status,
    this.description,
    this.fixedAmount,
    this.paymentsAmountReceived,
    this.paymentsCountReceived,
    this.notes,
    this.customerId,
    this.closeBy,
  });

  QrPaymentData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    entity = json['entity'];
    createdAt = json['created_at'];
    name = json['name'];
    usage = json['usage'];
    type = json['type'];
    imageUrl = json['image_url'];
    paymentAmount = json['payment_amount'];
    status = json['status'];
    description = json['description'];
    fixedAmount = json['fixed_amount'];
    paymentsAmountReceived = json['payments_amount_received'];
    paymentsCountReceived = json['payments_count_received'];
    notes = json['notes'] != null ? Notes.fromJson(json['notes']) : null;
    customerId = json['customer_id'];
    closeBy = json['close_by'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['entity'] = entity;
    data['created_at'] = createdAt;
    data['name'] = name;
    data['usage'] = usage;
    data['type'] = type;
    data['image_url'] = imageUrl;
    data['payment_amount'] = paymentAmount;
    data['status'] = status;
    data['description'] = description;
    data['fixed_amount'] = fixedAmount;
    data['payments_amount_received'] = paymentsAmountReceived;
    data['payments_count_received'] = paymentsCountReceived;
    if (notes != null) {
      data['notes'] = notes!.toJson();
    }
    data['customer_id'] = customerId;
    data['close_by'] = closeBy;
    return data;
  }
}

class Notes {
  String? purpose;

  Notes({this.purpose});

  Notes.fromJson(Map<String, dynamic> json) {
    purpose = json['purpose'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['purpose'] = purpose;
    return data;
  }
}

