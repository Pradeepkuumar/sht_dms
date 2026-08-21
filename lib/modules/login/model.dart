class LoginData {
  String? token;
  UserData? userData;

  LoginData({this.token, this.userData});

  LoginData.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    userData = json['userData'] != null
        ? new UserData.fromJson(json['userData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['token'] = this.token;
    if (this.userData != null) {
      data['userData'] = this.userData!.toJson();
    }
    return data;
  }
}

class UserData {
  String? usersName;
  String? emailId;
  int? branchId;
  String? branchName;
  String? branchCode;
  String? controllingBranch;
  bool? deliveryEnable;
  String? roleName;
  String? userId;
  String? mobile;
  String? controllingBranchID;

  UserData(
      {this.usersName,
      this.emailId,
      this.branchId,
      this.branchName,
      this.branchCode,
      this.controllingBranch,
      this.deliveryEnable,
      this.roleName,
      this.userId,
      this.mobile,
      this.controllingBranchID});

  UserData.fromJson(Map<String, dynamic> json) {
    usersName = json['Users_Name'];
    emailId = json['Email_Id'];
    branchId = json['BranchId'];
    branchName = json['Branch_Name'];
    branchCode = json['BranchCode'];
    controllingBranch = json['Controlling_Branch'];
    deliveryEnable = json['DeliveryEnable'];
    roleName = json['RoleName'];
    userId = json['UserId'];
    mobile = json['Mobile'];
    controllingBranchID = json['Controlling_Branch_ID'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Users_Name'] = this.usersName;
    data['Email_Id'] = this.emailId;
    data['BranchId'] = this.branchId;
    data['Branch_Name'] = this.branchName;
    data['BranchCode'] = this.branchCode;
    data['Controlling_Branch'] = this.controllingBranch;
    data['DeliveryEnable'] = this.deliveryEnable;
    data['RoleName'] = this.roleName;
    data['UserId'] = this.userId;
    data['Mobile'] = this.mobile;
    data['Controlling_Branch_ID'] = this.controllingBranchID;
    return data;
  }
}


