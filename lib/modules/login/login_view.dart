import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/appConstants/appConstants.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/utils/customtextfield/customtextfield.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import '../../appColors/appColors.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppColors.mainColor,
      body: SafeArea(
        child: Column(
          children: [
            Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                      vertical: keyboardOpen ? 10.capH() : 28.capH()),
                  child: keyboardOpen
                      ? utils.tvCustom(
                          'DMS',
                          AppColors.white,
                          18,
                          fontWeight: FontWeight.bold,
                          maxLines: 1,
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(14.capR()),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius:
                                    BorderRadius.circular(24.capR()),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 16.capR(),
                                    offset: Offset(0, 8.capR()),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                appicon,
                                height: 56.capR(),
                                width: 56.capR(),
                              ),
                            ),
                            SizedBox(height: 14.capH()),
                            Text(
                              'DMS',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 26.capSp(),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            SizedBox(height: 4.capH()),
                            Text(
                              'Delivery Management System',
                              style: TextStyle(
                                color: AppColors.white.withOpacity(0.85),
                                fontSize: 14.capSp(),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                ),
                Positioned(
                  top: 8.capH(),
                  right: 12.capW(),
                  child: Obx(() => controller.clientCode.value.isEmpty
                      ? const SizedBox.shrink()
                      : _ClientPill(
                          clientCode: controller.clientCode.value,
                          onTap: () => _confirmChangeClient(context),
                        )),
                ),
              ],
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(28.capR())),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      24.capR(), 32.capR(), 24.capR(), 24.capR()),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to DMS',
                            style: TextStyle(
                              fontSize: 22.capSp(),
                              fontWeight: FontWeight.bold,
                              color: AppColors.mainColor,
                            ),
                          ),
                          SizedBox(height: 4.capH()),
                          Text(
                            'Sign in to continue',
                            style: TextStyle(
                              fontSize: 13.capSp(),
                              color: AppColors.grey800,
                            ),
                          ),
                          SizedBox(height: 28.capH()),
                          Obx(() => CustomTextField(
                                controller: controller.emailController,
                                labelText: "Enter your email",
                                prefixIcon: const Icon(Icons.person_outline),
                                hintText: 'Enter your email',
                                obscureText: false,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                errorText: controller.emailError.value != ""
                                    ? controller.emailError.value
                                    : null,
                                onChanged: (value) {
                                  controller.emailController.text = value;
                                  controller.emailError.value = "";
                                },
                              )),
                          SizedBox(height: 16.capH()),
                          Obx(() => CustomTextField(
                                controller: controller.passwordController,
                                labelText: "Password",
                                prefixIcon: const Icon(Icons.lock_outline),
                                hintText: 'Enter your password',
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                errorText: controller.passwordError.value != ""
                                    ? controller.passwordError.value
                                    : null,
                                onChanged: (value) {
                                  controller.passwordController.text = value;
                                  controller.passwordError.value = "";
                                },
                                onSubmitted: (_) => controller.login(),
                              )),
                          SizedBox(height: 28.capH()),
                          SizedBox(
                            width: double.infinity,
                            height: 50.capR(),
                            child: Obx(() => ElevatedButton(
                                  onPressed: controller.isLoading.value
                                      ? null
                                      : () {
                                          controller.login();
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.mainColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.capR()),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: utils.tvCustom(
                                    "Login",
                                    AppColors.white,
                                    16,
                                  ),
                                )),
                          ),
                          SizedBox(height: 12.capH()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmChangeClient(BuildContext context) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.capR()),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.capR()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.capR(),
                height: 56.capR(),
                decoration: BoxDecoration(
                  color: AppColors.mainColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.swap_horiz_rounded,
                    color: AppColors.mainColor, size: 28.capR()),
              ),
              SizedBox(height: 16.capH()),
              utils.tvCustom(
                'Change Client?',
                AppColors.mainColor,
                18,
                fontWeight: FontWeight.bold,
                maxLines: 1,
              ),
              SizedBox(height: 8.capH()),
              utils.tvCustom(
                "You'll need to enter the client code again to continue.",
                AppColors.grey600,
                13,
                maxLines: 2,
              ),
              SizedBox(height: 24.capH()),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.grey300),
                        padding: EdgeInsets.symmetric(vertical: 12.capH()),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.capR()),
                        ),
                      ),
                      child: utils.tvCustom(
                        'Cancel',
                        AppColors.grey800,
                        14,
                        fontWeight: FontWeight.w600,
                        maxLines: 1,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.capW()),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.changeClient();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainColor,
                        padding: EdgeInsets.symmetric(vertical: 12.capH()),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.capR()),
                        ),
                        elevation: 0,
                      ),
                      child: utils.tvCustom(
                        'Change',
                        AppColors.white,
                        14,
                        fontWeight: FontWeight.w600,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientPill extends StatelessWidget {
  final String clientCode;
  final VoidCallback onTap;

  const _ClientPill({required this.clientCode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20.capR()),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: 10.capW(), vertical: 6.capH()),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(20.capR()),
            border: Border.all(color: AppColors.white.withOpacity(0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                clientCode,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 12.capSp(),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(width: 4.capW()),
              Icon(Icons.expand_more_rounded,
                  color: AppColors.white, size: 16.capR()),
            ],
          ),
        ),
      ),
    );
  }
}
