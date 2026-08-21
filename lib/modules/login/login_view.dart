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
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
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
                            borderRadius: BorderRadius.circular(24.capR()),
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
}
