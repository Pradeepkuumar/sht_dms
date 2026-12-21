import 'dart:io';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'appColors/appColors.dart';
import 'utils/responsive_extensions.dart';

typedef OnDropdownItemSelected = void Function(String);

class Utils extends GetxController {
  BuildContext? context = Get.context;

  // final RoundedLoadingButtonController _btnController = RoundedLoadingButtonController();

  double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  bool isMobileScreen(BuildContext context) {
    return getScreenWidth(context) < 600;
  }

  bool isTabletScreen(BuildContext context) {
    return getScreenWidth(context) >= 600 && getScreenWidth(context) < 1024;
  }

  bool isLargeScreen(BuildContext context) {
    return getScreenWidth(context) >= 1024;
  }

  // success snackBar this requires title and message in return
  successSnackBar(String title, String message) {
    return Get.snackbar(title, message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        colorText: Colors.white);
  }

  bool _isSnackbarActive = false;

  void errorSnackBar(String title, String message) {
    if (!_isSnackbarActive) {
      _isSnackbarActive = true;
      Get.snackbar(title, message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color.fromARGB(255, 245, 86, 75),
          duration: const Duration(seconds: 2),
          colorText: Colors.white, snackbarStatus: (value) {
        if (value == SnackbarStatus.CLOSED) {
          _isSnackbarActive = false;
        }
      });
    }
  }

  customDialog(String title, Widget content) {
    return Get.defaultDialog(
        title: title,
        titleStyle: const TextStyle(fontSize: 15, color: Colors.black),
        content: content);
  }

  // // Animated  rounded Button
  // animatedRoundedButton(String? title, void Function() doSomething,
  //     RoundedLoadingButtonController) {
  //   return RoundedLoadingButton(
  //     child: Text(title!,
  //         style: TextStyle(
  //           color: Colors.white,
  //         )),
  //     color: AppColors.black,
  //     controller: RoundedLoadingButtonController,
  //     successColor: AppColors.green,
  //     onPressed: doSomething,
  //     errorColor: AppColors.red,
  //   );
  // }

  mainButton(String? title, void Function() onClick, Color color) {
    return SizedBox(
      height: 40,
      width: Get.width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          textStyle: TextStyle(
              fontSize: 15,
              fontStyle: FontStyle.normal,
              color: Get.isDarkMode ? AppColors.black : AppColors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onClick,
        child: Text(
          title!,
          style: TextStyle(
            color: Get.isDarkMode ? AppColors.black : AppColors.white,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  // Icon Button With Border
  Widget iconButton(String? title, void Function() onClick, IconData? icon,
      Color btnColor, Color textAndIconColor) {
    return InkWell(
      onTap: onClick,
      splashColor: AppColors.white,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 80,
          maxWidth: 100,
          maxHeight: Get.context!.isPhone ? 30 : 50,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: btnColor,
              borderRadius: const BorderRadius.all(Radius.circular(5))),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 18.0,
                  color: textAndIconColor,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    title.toString(),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: Get.context!.isPhone ? 12 : 15,
                        color: textAndIconColor),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Icon Button Without Border
  iconButtonWithoutBorder(
      String? title, void Function() onClick, IconData? icon, Color? color) {
    return InkWell(
        onTap: onClick,
        splashColor: Get.isDarkMode ? AppColors.white : color,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 18.0,
                color: Get.isDarkMode ? AppColors.white : color,
              ),
              const SizedBox(width: 5),
              Text(
                title.toString(),
                style: TextStyle(
                    fontSize: 10,
                    color: Get.isDarkMode ? AppColors.white : color),
              )
            ],
          ),
        ));
  }

  iconButtonWithoutBorderVertical(
      String? title, void Function() onClick, IconData? icon, Color? color) {
    return InkWell(
        onTap: onClick,
        splashColor: Get.isDarkMode ? AppColors.white : color,
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 30.0,
                color: Get.isDarkMode ? AppColors.white : color,
              ),
              const SizedBox(height: 5),
              Text(
                title.toString(),
                style: TextStyle(
                    fontSize: 10,
                    color: Get.isDarkMode ? AppColors.white : color),
              )
            ],
          ),
        ));
  }

  // Icon Button with Border
  iconButtonWithRoundedBorder(
      String? title,
      void Function() onClick,
      IconData? icon,
      Color borderColor,
      IconData? startIcon,
      double borderSize,
      Color iconsColor) {
    return InkWell(
      onTap: onClick,
      splashColor: AppColors.main200,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor, // Border color
            width: borderSize, // Border width (1px)
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                startIcon,
                size: 20.0,
                color: iconsColor,
              ),
              const SizedBox(width: 5),
              Flexible(
                flex: 1,
                child: Text(
                  title ?? "please select",
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: TextStyle(
                      color: iconsColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0),
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                icon,
                size: 20.0,
                color: iconsColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  dialogSuccess(String? title, void Function() clickListener) {
    return Get.defaultDialog(
        title: "Success",
        content: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: tvLarge(title, AppColors.black),
              ),
            )
          ],
        ),
        onConfirm: clickListener,
        buttonColor: AppColors.mainColor,
        barrierDismissible: false);
  }

  errorDialog(String? title) {
    closeLoadingDialog();
    return Get.defaultDialog(
      title: "Error !",
      titleStyle: const TextStyle(color: AppColors.red400, fontSize: 16),
      backgroundColor: Get.isDarkMode ? AppColors.grey400 : AppColors.white,
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: tvCustom(title, AppColors.red500, 15),
            ),
          )
        ],
      ),
      buttonColor: AppColors.main500,
    );
  }

  /// Shows a server message in full (no line limit, scrolls if long) until the user taps OK.
  fullMessageDialog(String title, String? message) {
    closeLoadingDialog();
    return Get.defaultDialog(
      title: title,
      titleStyle: const TextStyle(color: AppColors.red400, fontSize: 16),
      backgroundColor: Get.isDarkMode ? AppColors.grey400 : AppColors.white,
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: Get.height * 0.5),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(5),
          child: Text(
            (message == null || message.trim().isEmpty)
                ? 'Something went wrong. Please try again.'
                : message,
            softWrap: true,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.black, fontSize: 15),
          ),
        ),
      ),
      textConfirm: 'OK',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.mainColor,
      onConfirm: () => Get.back(),
    );
  }

  elevatedContainer(double height, double width, Color bgColor, String name,
      String count, void Function() onClick) {
    return InkWell(
      onTap: () {
        onClick();
      },
      child: Container(
        height: height,
        width: width,
        decoration: boxDecorationCustomColor(bgColor),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: BackdropFilter(
              filter: ImageFilter.blur(sigmaY: 1, sigmaX: 1),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    tvCustom(name, AppColors.white, 20),
                    tvCustom(count, AppColors.white, 15),
                  ],
                ),
              )),
        ),
      ),
    );
  }

  noDataFoundWidget(String msg) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: IntrinsicHeight(
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    height: 100,
                    width: 100,
                    child: Image.asset(
                      "",
                      color: Get.isDarkMode ? AppColors.main400 : null,
                    )),
                tvCustom(msg, AppColors.red400, 15),
                const SizedBox(
                  height: 25,
                ),
                IntrinsicWidth(
                  child: iconButton("Go Back", () {
                    Navigator.of(Get.context!).pop();
                  }, Icons.arrow_back_ios_new_outlined, AppColors.main500,
                      AppColors.white),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showLoadingDialog(String? message) {
    if (Get.isDialogOpen == false) {
      Get.dialog(
        Center(
          child: Scaffold(
            backgroundColor: AppColors.transparent,
            body: Container(
              height: Get.height,
              width: Get.width,
              color: AppColors.transparent,
              child: Center(
                child: Container(
                  height: 120,
                  width: 150,
                  alignment: Alignment.center,
                  decoration: boxDecorationWhite(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: SizedBox(
                          height: 50,
                          width: 50,
                          // child: Lottie.asset(ImageConstants.ANIM_LOADING_DOTS),
                          child: iosProgressIndicator(AppColors.main500),
                          // GetPlatform.isAndroid
                          //     ? CircularProgressIndicator(
                          //   color: AppColors.primaryThemeColor,
                          // )
                          //     : utils.iosProgressIndicator(AppColors.white),
                        ),
                      ),
                      tvCustom(message ?? "Loading...", AppColors.black, 10)
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        name: 'loadingDialog',
      );
    }
  }

  void closeLoadingDialog() {
    if (Get.isDialogOpen == true) {
      if (Navigator.of(Get.context!).canPop()) {
        Navigator.of(Get.context!).pop();
      }
    }
  }

  searchBox({required Null Function(dynamic value) onChanged}) {
    return TextField(
      onChanged: onChanged,
      decoration: const InputDecoration(
          labelText: "Search",
          hintText: "Search",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(5.0)))),
    );
  }

  backButton() {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context!);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(50),
        ),
        padding: const EdgeInsets.all(10),
        child: const Icon(
          Icons.arrow_back,
          color: Colors.black,
          size: 24,
        ),
      ),
    );
  }

  imageView(String imageString, int height, int width, Color? color) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Image.asset(
        imageString,
        height: height.capR(),
        width: width.capR(),
        alignment: Alignment.topCenter,
        fit: BoxFit.fill,
        color: color,
      ),
    );
  }

  clickableImageVertical(
      String name,
      Color textColor,
      Color iconColor,
      String imageString,
      double height,
      double width,
      void Function() onClick) {
    return InkWell(
      onTap: () {
        onClick();
      },
      child: Column(
        children: [
          Image.asset(imageString,
              height: height,
              width: width,
              alignment: Alignment.topCenter,
              fit: BoxFit.fill),
          tvRegular(name, textColor)
        ],
      ),
    );
  }

  boxDacorationGradient() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      // color: AppColors.mainColorTwo,
      gradient: const LinearGradient(
        begin: FractionalOffset(0.0, 0.0),
        end: FractionalOffset(0.0, 1.0),
        colors: [
          AppColors.main50,
          AppColors.main200,
          AppColors.main500, // White
        ],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color.fromARGB(156, 0, 0, 0),
          blurRadius: 3,
          offset: Offset(1, 1),
        )
      ],
    );
  }

  boxDecorationWhite() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: Get.isDarkMode ? AppColors.grey100 : Colors.white,
      boxShadow: const [
        BoxShadow(
          color: Color.fromARGB(103, 0, 0, 0),
          blurRadius: 3,
          offset: Offset(1, 1),
        )
      ],
    );
  }

  boxDecorationCustomColor(Color color) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: color,
      boxShadow: const [
        BoxShadow(
          color: Color.fromARGB(103, 0, 0, 0),
          blurRadius: 3,
          offset: Offset(1, 2),
        )
      ],
    );
  }

  BoxDecoration boxDecorationIOSGlass(Color color) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: color.withOpacity(0.25),
      border: Border.all(
        color: Colors.white.withOpacity(0.15),
        width: 1.2,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withOpacity(0.35),
          color.withOpacity(0.15),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.35),
          blurRadius: 12,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.05),
          blurRadius: 4,
          spreadRadius: 0,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  boxDecorationTransparent() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      color: Colors.white.withOpacity(0.5),
    );
  }

  boxDecorationBlack() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      color: Colors.black,
      boxShadow: const [
        BoxShadow(
          color: Color.fromARGB(156, 0, 0, 0),
          blurRadius: 3,
          offset: Offset(1, 1),
        )
      ],
    );
  }

  roundedBorder(Color borderColor, double borderRadius) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor,
        width: 1.0,
      ),
    );
  }

  boxDacorationVerticalGradient() {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: FractionalOffset(4.0, 1.0),
        end: FractionalOffset(1.0, 2.0),
        colors: [
          AppColors.main50,
          AppColors.main200,
          AppColors.main500,
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: Color.fromARGB(156, 0, 0, 0),
          blurRadius: 3,
          offset: Offset(1, 1),
        )
      ],
    );
  }

  mainBorder() {
    return BoxDecoration(
      border: Border.all(
        width: 2,
        color: AppColors.main500,
      ),
      borderRadius: const BorderRadius.all(Radius.circular(5)),
    );
  }

  textFieldBorder() {
    return OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: const BorderSide(color: AppColors.main500, width: 1));
  }

  mainButtonBackground() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      color: AppColors.main500,
      boxShadow: const [
        BoxShadow(
          color: Colors.grey,
          blurRadius: 1,
          offset: Offset(1, 2),
        )
      ],
    );
  }

  baseContainer(String iconData, String title, String count) {
    return Expanded(
      child: Container(
          decoration: BoxDecoration(boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 4,
              offset: Offset(1, 2),
            )
          ], borderRadius: BorderRadius.circular(10), color: AppColors.white
              // gradient: const LinearGradient(
              //   begin: FractionalOffset(-2.0, 1.0),
              //   end: FractionalOffset(1.0, 2.0),
              //   colors: [
              //     AppColors.mainColor,
              //     AppColors.mainColorTwo,
              //   ],
              // ),
              ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                child: SizedBox(
                  height: 60,
                  child: Image.asset(iconData),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 10.0),
                child: Text(
                  title,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.black,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  count,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.black,
                  ),
                ),
              )
            ],
          )),
    );
  }

  openDialPad(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      // Fallback: try using intent URL for Android
      try {
        await launchUrl(phoneUri);
      } catch (_) {
        throw "Could not open dial pad";
      }
    }
  }

//   openWhtsApp(String Number) {
//     launchUrl(Uri.parse('https://wa.me/$Number'),
//         mode: LaunchMode.externalApplication);
//   }

//   openEmailApp() {
//     launchUrl(Uri.parse('https://mail.google.com/mail/u/0/#inbox'),
//         mode: LaunchMode.externalApplication);
//   }

// // Instagram
//   openInstagram(String username) {
//     launchUrl(Uri.parse('https://instagram.com/$username'),
//         mode: LaunchMode.externalApplication);
//   }

// // Facebook
//   openFacebook(String username) {
//     launchUrl(Uri.parse('https://facebook.com/$username'),
//         mode: LaunchMode.externalApplication);
//   }

// // Twitter
//   openTwitter(String username) {
//     launchUrl(Uri.parse('https://twitter.com/$username'),
//         mode: LaunchMode.externalApplication);
//   }

// // LinkedIn
//   openLinkedIn(String username) {
//     launchUrl(Uri.parse('https://linkedin.com/in/$username'),
//         mode: LaunchMode.externalApplication);
//   }

  // openMaps(String Address) {
  //   launchUrl(Uri.parse('google.navigation:q=$Address'),
  //       mode: LaunchMode.externalApplication);
  // }

  Future<void> openMaps(String address) async {
    Uri uri;

    if (Platform.isIOS) {
      // Apple Maps
      uri = Uri.parse(
        'http://maps.apple.com/?q=${Uri.encodeComponent(address)}',
      );
    } else {
      // Universal Google Maps link: opens the Maps app if installed,
      // otherwise falls back to the browser. Avoids Android 11+ package
      // visibility issues that block the google.navigation: intent scheme.
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(address)}',
      );
    }

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> openUrlInBrowser(String url) async {
    final uri = Uri.parse(url);

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }
//   void openMapsFromLatLang(double latitude, double longitude) async {
//   final Uri uri = Uri.parse('google.navigation:q=$latitude,$longitude');

//   if (await canLaunchUrl(uri)) {
//     await launchUrl(uri, mode: LaunchMode.externalApplication);
//   } else {
//     throw 'Could not launch Google Maps';
//   }
// }

  getTodayDate() {
    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    final String formatted = formatter.format(now);
    return formatted;
  }

  Future<String?> showFutureDateTimePicker(
      BuildContext context, String dateFormat) async {
    // Pick the date first
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.mainColor,
              onPrimary: AppColors.white,
              onSurface: AppColors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.mainColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // Pick the time after picking the date
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.mainColor,
                onPrimary: AppColors.white,
                onSurface: AppColors.black,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        final DateTime finalDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        String formattedDateTime = DateFormat(dateFormat).format(finalDateTime);
        return formattedDateTime;
      }
    }
    return null;
  }

  String formatDate(String dateString, String format) {
    DateTime dateTime = DateTime.parse(dateString).toLocal();
    return DateFormat(format).format(dateTime);
  }

  // Future<String?> showFutureDateTimePicker(
  //     BuildContext context, String dateFormat) async {
  //   DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime(2100),
  //     builder: (context, child) {
  //       return Theme(
  //         data: Theme.of(context).copyWith(
  //           colorScheme: ColorScheme.light(
  //             primary: AppColors.primaryThemeColor,
  //             onPrimary: AppColors.white,
  //             onSurface: AppColors.black,
  //           ),
  //           textButtonTheme: TextButtonThemeData(
  //             style: TextButton.styleFrom(
  //               foregroundColor:
  //                   AppColors.primaryThemeColor, // button text color
  //             ),
  //           ),
  //         ),
  //         child: child!,
  //       );
  //     },
  //   );
  //
  //   if (pickedDate != null) {
  //     String formattedDate = DateFormat(dateFormat).format(pickedDate);
  //     return formattedDate;
  //   } else {
  //     return null;
  //   }
  // }

  //Dialog
  simpleDialog(String title, String middleText, void Function() clickListener,
      void Function() clickListenerCancelButton) {
    return Get.defaultDialog(
      title: title,
      middleText: middleText,
      buttonColor: AppColors.mainColor,
      onConfirm: clickListener,
      onCancel: clickListenerCancelButton,
      barrierDismissible: false,
    );
  }

  simpleDialogContent(
      String title,
      String middleText,
      void Function() clickListener,
      void Function() clickListenerCancelButton,
      Widget content) {
    return Get.defaultDialog(
        title: title,
        middleText: middleText,
        buttonColor: AppColors.mainColor,
        onConfirm: clickListener,
        onCancel: clickListenerCancelButton,
        barrierDismissible: false,
        content: content);
  }

  // void showCustomDialog({
  //   required String title,
  //   required String middleText,
  //   required List<Widget> buttons,
  // }) {
  //   Get.defaultDialog(
  //     title: title,
  //     middleText: middleText,
  //     barrierDismissible: false,
  //     contentPadding: const EdgeInsets.all(16),
  //     actions: buttons,
  //   );
  // }
  void showCustomDialog({
    required String title,
    required String middleText,
    required List<Widget> buttons,
  }) {
    Get.defaultDialog(
      title: "",
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      radius: 8,
      barrierDismissible: true,
      content: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  middleText,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ...buttons,
              ],
            ),
          ),
        ],
      ),
    );
  }

  //Bottom Sheet
  Future<T?> customBottomSheet<T>({
    required String title,
    required List<T> items,
    required String Function(T) itemLabel,
    bool Function(T item)? isSelected,
  }) {
    final RxList<T> filtered = items.obs;

    return Get.bottomSheet<T>(
      Container(
        decoration: BoxDecoration(
          color: Get.isDarkMode ? Colors.grey[900] : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.8,
          minHeight: Get.height * 0.4,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Get.isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(Get.context!).pop(),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search...".toUpperCase(),
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                onChanged: (value) {
                  final query = value.trim().toLowerCase();
                  if (query.isEmpty) {
                    filtered.assignAll(items);
                  } else {
                    filtered.assignAll(
                      items.where(
                        (e) =>
                            itemLabel(e).trim().toLowerCase().contains(query),
                      ),
                    );
                  }
                },
              ),
            ),

            // List
            Expanded(
              child: Obx(() {
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final bool selected = isSelected?.call(item) ?? false;
                    return Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(item),
                        child: Container(
                          decoration: boxDecorationCustomColor(selected
                              ? AppColors.green800
                              : AppColors.grey200),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              itemLabel(item).toUpperCase(),
                              style: TextStyle(
                                  color: selected
                                      ? AppColors.white
                                      : AppColors.black,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            // Cancel button
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Platform.isIOS
                      ? CupertinoButton(
                          child: Text('Cancel'.toUpperCase()),
                          onPressed: () => Navigator.of(Get.context!).pop(),
                        )
                      : TextButton(
                          child: Text(
                            'Cancel'.toUpperCase(),
                            selectionColor: AppColors.red400,
                          ),
                          onPressed: () => Navigator.of(Get.context!).pop(),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
    );
  }

  //Radio Button
  // simpleRadioButtonHorizontal(String title,
  //     String value,
  //     String selectedOption,
  //     void Function() clickListener,) {
  //   return Row(
  //     children: <Widget>[
  //       Radio(
  //         value: value,
  //         groupValue: selectedOption,
  //         activeColor: AppColors.green,
  //         onChanged: (value) {
  //           clickListener();
  //         },
  //       ),
  //       Text(
  //         title,
  //         style: const TextStyle(color: AppColors.primaryThemeColor),
  //       ),
  //     ],
  //   );
  // }

  // simpleRadioButtonVertical(String title,
  //     String value,
  //     String selectedOption,
  //     void Function() clickListener,) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.center,
  //     mainAxisAlignment: MainAxisAlignment.center,
  //     children: <Widget>[
  //       Radio(
  //         value: value,
  //         groupValue: selectedOption,
  //         activeColor: AppColors.green,
  //         onChanged: (value) {
  //           clickListener();
  //         },
  //       ),
  //       Text(
  //         title,
  //         style: const TextStyle(color: AppColors.primaryThemeColor),
  //       ),
  //     ],
  //   );
  // }

  // // dialog(String title, List<dynamic> list) {
  // //   return Get.defaultDialog(
  // //     title: title,
  // //     content: SizedBox(
  // //       height: 300,
  // //       width: Get.width,
  // //       child: ListView.builder(
  // //         itemCount: list.length,
  // //         itemBuilder: (BuildContext context, int index) {
  // //           return reasonsItem(list[index]);
  // //         },
  // //       ),
  // //     ),
  // //   );
  // // }

  void popUpWindow(
      String title, List<dynamic> list, Function(dynamic) onItemSelected) {
    Get.defaultDialog(
      title: title,
      content: SizedBox(
        height: 300,
        width: Get.width,
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (BuildContext context, int index) {
            final item = list[index];
            return ListTile(
              title: Text(item.toString()),
              onTap: () {
                onItemSelected(item);
                Navigator.of(Get.context!).pop();
              },
            );
          },
        ),
      ),
    );
  }

  dropDown() {
    return DropdownButton<dynamic>(
      items: <String>['A', 'B', 'C', 'D'].map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (_) {},
    );
  }

  whiteDivider() {
    return const Divider(
      thickness: 1,
      height: 5,
      color: AppColors.white,
    );
  }

  divider(double height) {
    return Divider(height: height, thickness: 1);
  }

  dividerBlack() {
    return const Divider(
      height: 2,
      thickness: 1,
      color: Colors.black,
    );
  }

  dottedIcon(Color? color, double? height) {
    return Image.asset(
      'assets/images/ic_dot.png',
      color: color,
      height: height,
    );
  }

  //ios circularProgressIndicator
  iosProgressIndicator(Color? color) {
    return CupertinoActivityIndicator(
        radius: 20.0, color: color ?? AppColors.white);
  }

  // tvMandatoryField(String? text, double fontSize, Color fontColor) {
  //   return Padding(
  //     padding: const EdgeInsets.only(top: 8.0, bottom: 2),
  //     child: Row(
  //       children: [
  //         Text(text!,
  //             softWrap: true,
  //             style: AppTextStyle.textPoppins14(AppColors.primaryThemeColor)),
  //         const Align(
  //           alignment: Alignment.topLeft,
  //           child: Text("*",
  //               style: TextStyle(
  //                 color: AppColors.red,
  //                 fontSize: 10,
  //               )),
  //         )
  //       ],
  //     ),
  //   );
  // }

  // tvCombinedField(String? text, String tralingText, double fontSize,
  //     Color fontColor) {
  //   return Padding(
  //     padding: const EdgeInsets.only(top: 2.0, bottom: 2),
  //     child: SizedBox(
  //       height: 22.sp,
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         children: [
  //           Text(text!,
  //               softWrap: true,
  //               style: AppTextStyle.textPoppins18()),
  //           Align(
  //             alignment: Alignment.bottomCenter,
  //             child: Text(tralingText,
  //                 style: TextStyle(
  //                   color: fontColor,
  //                   fontSize: 6,
  //                 )),
  //           )
  //         ],
  //       ),
  //     ),
  //   );
  // }

  tvRegular(String? text, Color textColor) {
    return Text(
      text!.tr,
      softWrap: true,
    );
  }

  // Common text widget for the whole app: pass text/color/size, optionally a
  // fontWeight, and a maxLines to cap it (long text past maxLines shows an
  // ellipsis instead of getting abruptly clipped). Leave maxLines unset for
  // text that should wrap freely across as many lines as it needs.
  tvCustom(
    String? text,
    Color textColor,
    double fontSize, {
    TextAlign textAlignment = TextAlign.center,
    FontWeight fontWeight = FontWeight.normal,
    int? maxLines,
    TextOverflow overflow = TextOverflow.ellipsis,
  }) {
    return Text(
      text ?? "",
      softWrap: true,
      textAlign: textAlignment,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        color: textColor,
        fontSize: fontSize.capSp(),
        fontWeight: fontWeight,
      ),
    );
  }

  label(String? text) {
    return Text(
      text ?? "",
      softWrap: true,
      style: GoogleFonts.urbanist(
          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.black),
      textAlign: TextAlign.start,
    );
  }

  tvMedium(String? text) {
    return Text(text!.tr,
        softWrap: true,
        style: TextStyle(
          color: Get.isDarkMode ? AppColors.white : Colors.black,
          fontSize: context!.isPhone ? 10 : 20,
        ));
  }

  tvLarge(String? text, Color color) {
    return Align(
      alignment: Alignment.center,
      child: Text(
        text!.tr,
        softWrap: true,
      ),
    );
  }

  tvHeading(String? text, Color color) {
    return Text(
      text!.tr,
      softWrap: true,
    );
  }

  // openMap(
  //   BuildContext context,
  //   void Function(LocationResult) onSelection,
  // ) async {
  //   PermissionStatus status =
  //       Platform.isIOS
  //           ? await Permission.locationWhenInUse.request()
  //           : await Permission.location.request();
  //   if (status.isGranted) {
  //     await Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder:
  //             (context) => PlacePicker(
  //               apiKey:
  //                   Platform.isAndroid
  //                       ? ""
  //                       : "",
  //               onPlacePicked: (LocationResult result) {
  //                 print("Place picked: ${result.formattedAddress}");
  //                 Navigator.of(context).pop();
  //                 onSelection(result);
  //               },
  //               enableNearbyPlaces: false,
  //               searchInputConfig: const SearchInputConfig(
  //                 padding: EdgeInsets.symmetric(
  //                   horizontal: 16.0,
  //                   vertical: 8.0,
  //                 ),
  //                 autofocus: false,
  //                 //textDirection: TextDirection.ltr,
  //               ),
  //               searchInputDecorationConfig: const SearchInputDecorationConfig(
  //                 hintText: "Search location",
  //               ),
  //             ),
  //       ),
  //     );
  //   } else if (status.isPermanentlyDenied) {
  //     print("Permission permanently denied.");
  //    // openAppSettings();
  //   } else {
  //     print("Permission denied or restricted.");
  //   }
  //   print('Location Permission Status: $status');
  //   if (status.isGranted) {

  //   } else {
  //     print("permission issue");
  //   }
  // }

//   Future<File> saveUiImageToFile(ui.Image image, String fileName) async {
//   final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//   final buffer = byteData!.buffer.asUint8List();
//   final directory = await getTemporaryDirectory();
//   final filePath = '${directory.path}/$fileName.png';
//   final file = File(filePath);
//   await file.writeAsBytes(buffer);

//   return file;
// }

//   Future<XFile?> pickImageFromGallery() async {
//     // Pick an Image From Memory.
//     final XFile? image =
//     await imagePicker.pickImage(source: ImageSource.gallery);
//     return image;
//   }

  // Future<XFile?> pickImageFromGallery() async {
  //   final ImagePicker picker = ImagePicker();
  //   final LostDataResponse response = await picker.retrieveLostData();
  //   if (!response.isEmpty) {
  //     final XFile? image =
  //         await imagePicker.pickImage(source: ImageSource.gallery);
  //     //final List<XFile>? files = response.files;
  //     if (image != null) {
  //       return image;
  //     } else {
  //       utils.errorSnackBar(response.exception!.message.toString(), "");
  //     }
  //   }
  //   return null;
  // }

  // Future<File?> pickImage(ImageSource imageSource) async {

  //   final pickedFile = await imagePicker.pickImage(source: imageSource,maxWidth : 720,maxHeight: 1080,imageQuality: 90 );

  //   if (pickedFile != null) {
  //     return File(pickedFile.path);
  //   }

  //   return null;
  // }

  // Future<XFile?> captureImageByCamera() async {
  //   // Capture Image From Camera.
  //   final XFile? image =
  //       await imagePicker.pickImage(source: ImageSource.camera);
  //   return image;
  // }

  //Image Compression
  // Future<File?> compressAndGetFile(File file) async {
  //   var result = await FlutterImageCompress.compressAndGetFile(
  //     file.absolute.path,
  //     "",
  //     quality: 50,
  //   );
  //    File convertedImage = File(result!.path);
  //   return convertedImage;
  // }

  //order Status Row with status
  // orderStatusRow(Rx<OrderDetailsData>? orderDetailsData) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     children: [
  //       Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Icon(
  //             Icons.check_circle_outline_outlined,
  //             color: AppColors.green,
  //           ),
  //           Column(
  //             children: [
  //               utils.tvMedium("Placed Time"),
  //               utils.tvRegular(
  //                   orderDetailsData?.value.placedTime ?? "", AppColors.black)
  //             ],
  //           )
  //         ],
  //       ),
  //       Padding(
  //         padding: EdgeInsets.only(left: 10),
  //         child: utils.dottedIcon(AppColors.green, 40),
  //       ),
  //       Row(
  //         children: [
  //           Icon(
  //             orderDetailsData!.value.assignedTime == null
  //                 ? Icons.cancel
  //                 : Icons.check_circle_outline_outlined,
  //             color: orderDetailsData.value.assignedTime == null
  //                 ? AppColors.greyColor4
  //                 : AppColors.green,
  //           ),
  //           Column(
  //             children: [
  //               utils.tvMedium("Assigned Time"),
  //               utils.tvRegular(
  //                   orderDetailsData.value.assignedTime ?? "", AppColors.black)
  //             ],
  //           )
  //         ],
  //       ),
  //       Padding(
  //         padding: EdgeInsets.only(left: 10),
  //         child: utils.dottedIcon(
  //             orderDetailsData.value.assignedTime == null
  //                 ? AppColors.greyColor4
  //                 : AppColors.green,
  //             40),
  //       ),
  //       Row(
  //         children: [
  //           Icon(
  //             orderDetailsData.value.pickedTime == null
  //                 ? Icons.cancel
  //                 : Icons.check_circle_outline_outlined,
  //             color: orderDetailsData.value.pickedTime == null
  //                 ? AppColors.greyColor4
  //                 : AppColors.green,
  //           ),
  //           Column(
  //             children: [
  //               utils.tvMedium("Picked Time"),
  //               utils.tvRegular(
  //                   orderDetailsData.value.pickedTime ?? "", AppColors.black)
  //             ],
  //           )
  //         ],
  //       ),
  //       Padding(
  //         padding: EdgeInsets.only(left: 10),
  //         child: utils.dottedIcon(
  //             orderDetailsData.value.pickedTime == null
  //                 ? AppColors.greyColor4
  //                 : AppColors.green,
  //             40),
  //       ),
  //       Row(
  //         children: [
  //           Icon(
  //             orderDetailsData.value.deliveredTime == null
  //                 ? Icons.cancel
  //                 : Icons.check_circle_outline_outlined,
  //             color: orderDetailsData.value.deliveredTime == null
  //                 ? AppColors.greyColor4
  //                 : AppColors.green,
  //           ),
  //           Column(
  //             children: [
  //               utils.tvMedium("Delivered Time"),
  //               utils.tvRegular(
  //                   orderDetailsData.value.deliveredTime ?? "", AppColors.black)
  //             ],
  //           )
  //         ],
  //       ),
  //     ],
  //   );
  // }
  //
  // progressIndicator() {
  //   return Container(
  //     height: 45.h,
  //     width: 45.w,
  //     child: CircularPercentIndicator(
  //       radius: 22.sp,
  //       lineWidth: 5.sp,
  //       startAngle: 0.0,
  //       animation: true,
  //       progressColor: AppColors.primaryThemeColor,
  //       arcBackgroundColor: AppColors.greyColor1,
  //       arcType: ArcType.values[2],
  //       percent: .90,
  //       center: Text(
  //         "91%",
  //         style: AppTextStyle.textManrope12(color: Colors.black),
  //       ),
  //     ),
  //   );
  // }

  Widget reasonDropdown(
    List<Map<String, dynamic>> reasons,
    String selectedItemId,
    void Function(String?)? onChanged,
  ) {
    return DropdownButton<String>(
      value: selectedItemId,
      hint: const Text('Select a reason'),
      onChanged: onChanged,
      items: reasons.map<DropdownMenuItem<String>>((reason) {
        return DropdownMenuItem<String>(
          value: reason["_id"],
          child: Text(reason["reason"]),
        );
      }).toList(),
    );
  }

// passwordField(String? hintText, TextEditingController textEditingController,
//     bool obscureText, void Function() clickListner) {
//   return Material(
//     color: Colors.transparent,
//     child: InkWell(
//       onTap: clickListner,
//       child: TextFormField(
//         controller: textEditingController,
//         textAlign: TextAlign.start,
//         style: TextStyle(fontSize: 14, color: Colors.white),
//         obscureText: obscureText,
//         minLines: 1,
//         maxLines: 1,
//         keyboardType: TextInputType.visiblePassword,
//         decoration: InputDecoration(
//           labelText: hintText,
//           labelStyle: TextStyle(fontSize: 14, color: Colors.white),
//           contentPadding: EdgeInsets.only(left: 30),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(30),
//             borderSide: BorderSide(color: Colors.white),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(30),
//             borderSide: BorderSide(color: Colors.white, width: 1),
//           ),
//           suffixIcon: Icon(
//             obscureText ? Icons.visibility : Icons.visibility_off,
//             color: Colors.white,
//           ),
//         ),
//       ),
//     ),
//   );
// }
}

// class SwitchUtils {
//   static Widget buildSwitch({
//     required bool value,
//     required ValueChanged<bool> onChanged,
//     required String label,
//     Color? activeColor,
//     Color? inactiveColor,
//   }) {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             label,
//             style: TextStyle(fontSize: 16),
//           ),
//         ),
//         Switch(
//           value: value,
//           onChanged: onChanged,
//           activeColor: activeColor ?? Colors.green,
//           inactiveTrackColor: inactiveColor ?? Colors.grey,
//         ),
//       ],
//     );
//   }
// }

// child: DropdownButton<String>(
//                                                           items: <String>[
//                                                             'A',
//                                                             'B',
//                                                             'C',
//                                                             'D'
//                                                           ].map((String value) {
//                                                             return DropdownMenuItem<
//                                                                 String>(
//                                                               value: value,
//                                                               child: Text(value),
//                                                             );
//                                                           }).toList(),
//                                                           onChanged: (_) {},
//                                                         // ),
