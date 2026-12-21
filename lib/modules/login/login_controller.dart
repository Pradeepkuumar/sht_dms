import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/core/network/base_api_response.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/modules/login/model.dart';
import '../../core/network/base_api_provider.dart';
import '../../routes/app_pages.dart';

class LoginController extends GetxController {
  late ApiProvider api;

  LoginController();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final passwordVisibility = true.obs;
  var loginData = LoginData().obs;
  var emailError = "".obs;
  var passwordError = "".obs;
  final clientCode = "".obs;

  @override
  void onInit() {
    super.onInit();
    api = Get.find<ApiProvider>();
    clientCode.value = AppStorage.getClientCode() ?? "";
  }

  void changeClient() {
    AppStorage.clearClientConfig();
    Get.offAllNamed(Routes.CLIENT_CODE);
  }

  Future<void> login() async {
    emailError.value = "";
    passwordError.value = "";
    
    if (emailController.text.isEmpty || !GetUtils.isEmail(emailController.text)) {
      emailError.value = "Please enter a valid email";
      return;
    }
    if (passwordController.text.isEmpty) {
      passwordError.value = "Password cannot be empty";
      return;
    }
    utils.showLoadingDialog("Logging in...");
    isLoading.value = true;
    try{
      var model = {
          apiKeys.userName: emailController.text,
          apiKeys.password: passwordController.text,
      };
    
      var response = await api.postRequest(apiEndPoints.DMS+apiEndPoints.login, model,  null);
      var result = BaseApiResponse.fromJson(response);
      if (result.data != null) {
        utils.closeLoadingDialog();
        loginData.value = LoginData.fromJson(result.data);
        AppStorage.saveUser(loginData.value);
        Get.offAllNamed(Routes.DASHBOARD);
      isLoading.value = false;
      } else {
        utils.closeLoadingDialog();
        isLoading.value = false;
        utils.errorDialog("Please enter valid credentials");
      }
    }catch(e){
       isLoading.value = false;
       utils.closeLoadingDialog();
       utils.errorDialog("something went wrong please try again after sometime");
     }
  }


    
}
