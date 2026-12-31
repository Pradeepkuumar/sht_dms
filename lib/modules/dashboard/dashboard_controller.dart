import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/modules/dashboard/model.dart';
import 'package:dms_app/modules/login/model.dart';
import 'package:dms_app/modules/pickup/pickup_service.dart';

import '../../core/network/base_api_provider.dart';
import '../../core/network/base_api_response.dart';


class DashboardController extends GetxController {
  DashboardController();
  late ApiProvider api;

  final stats = <String, int>{}.obs;
  final isLoading = true.obs;
  var user = LoginData();
  var dashBoardData = DashboardData().obs;
  var collectedPaymentData = CodAmountData().obs;
  // warehouse pickups: the dashboard tile shows how many are open
  final pickupService = Get.find<PickupService>();
  var isB2COrder = false.obs;
  var isC2COrder = false.obs;


  // Showcase keys
  final GlobalKey locationKey = GlobalKey();
  final GlobalKey orderCountKey = GlobalKey();
  final GlobalKey logoutKey = GlobalKey();
  final GlobalKey createOrderKey = GlobalKey();
  AppUpdateInfo? _updateInfo;
  


  @override
  void onInit() {
    api = Get.find<ApiProvider>();
    user = AppStorage.getUser() ?? LoginData();
    super.onInit();
  }


  @override
  void onReady() async {
    super.onReady();
    checkAppUpdate();
    await getDashBoardData(); 
    await fetchCollectedPaymentData();
    await pickupService.fetchPickups();
  }


  checkAppUpdate() async {
    /// Android
    if (Platform.isAndroid) {
      try {
        _updateInfo = await InAppUpdate.checkForUpdate();
        if (_updateInfo?.updateAvailability ==
            UpdateAvailability.updateAvailable) {
          await InAppUpdate.performImmediateUpdate();
        }
      } catch (e) {
        print("Failed to check for updates: $e");
      }
    }
  }

 

  Future<void> getDashBoardData() async {
    isLoading.value = true;
    try{
      var model = {
          apiKeys.email: user.userData?.emailId.toString(),
      };
     var response = await api.postRequest(
          apiEndPoints.DMS+apiEndPoints.dashboardData, {},model);
      var result = BaseApiResponse.fromJson(response);
      if (result.data != null) {
        dashBoardData.value = DashboardData.fromJson(result.data);
        isLoading.value = false;
        if (!AppStorage.isDashboardTutorialShown()) {
          AppStorage.setDashboardTutorialShown();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ShowcaseView.get().startShowCase(
              [locationKey, logoutKey, orderCountKey, createOrderKey],
            );
          });
        }
      } else {
        isLoading.value = false;
        utils.errorDialog("Failed to fetch dashboard data");
      }
    }catch(e){
       isLoading.value = false;
       utils.errorDialog("something went wrong please try again after sometime");
    }
  }
  
  Future<void> fetchCollectedPaymentData() async {
    isLoading.value = true;
    try{
      var model = {
          apiKeys.email: user.userData?.emailId.toString(),
          apiKeys.par: "1",
      };
     var response = await api.postRequest(
          apiEndPoints.DMS+apiEndPoints.codAmount, {},model);
      var result = BaseApiResponse.fromJson(response);
      if (result.data != null) {
        collectedPaymentData.value = CodAmountData.fromJson(result.data);
        isLoading.value = false;
        
      } else {
        isLoading.value = false;
        utils.errorDialog("Failed to fetch dashboard data");
      }
    }catch(e){
       isLoading.value = false;
       utils.errorDialog("something went wrong please try again after sometime");
     }
  }


}
