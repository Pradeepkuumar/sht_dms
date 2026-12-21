import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/core/realtimeDb/realtime_db_provider.dart';
import 'package:dms_app/global.dart';
import '../../routes/app_pages.dart';

class ClientCodeController extends GetxController {
  late ApiProvider api;
  late RealtimeDbProvider realtimeDb;

  final codeController = TextEditingController();
  final isLoading = false.obs;
  final codeError = "".obs;

  @override
  void onInit() {
    super.onInit();
    api = Get.find<ApiProvider>();
    realtimeDb = Get.find<RealtimeDbProvider>();
  }

  @override
  void onClose() {
    codeController.dispose();
    super.onClose();
  }

  Future<void> submitClientCode() async {
    codeError.value = "";
    final code = codeController.text.trim();

    if (code.isEmpty) {
      codeError.value = "Please enter your client code";
      return;
    }

    isLoading.value = true;
    try {
      final resolvedBaseUrl = await realtimeDb.getBaseUrlForClientCode(code);
      if (resolvedBaseUrl == null || resolvedBaseUrl.isEmpty) {
        codeError.value = "Invalid client code. Please check with your admin.";
        return;
      }

      api.updateBaseUrl(resolvedBaseUrl);
      AppStorage.saveClientConfig(code, resolvedBaseUrl);
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      utils.errorDialog("Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }
}
