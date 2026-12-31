import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:showcaseview/showcaseview.dart';
import 'dashboard_controller.dart';
import '../../routes/app_pages.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  Widget _statTile({
    required String label,
    required int? count,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
    bool showArrow = false,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14.capR()),
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.capR()),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 4.capH(), color: color),
              Padding(
                padding: EdgeInsets.symmetric(
                    vertical: 11.capH(), horizontal: 10.capW()),
                child: Row(
                  children: [
                    Container(
                      width: 24.capR(),
                      height: 24.capR(),
                      decoration:
                          BoxDecoration(color: color, shape: BoxShape.circle),
                      child:
                          Icon(icon, color: AppColors.white, size: 12.capR()),
                    ),
                    SizedBox(width: 9.capW()),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          utils.tvCustom(
                            count?.toString() ?? '-',
                            AppColors.black,
                            17,
                            textAlignment: TextAlign.start,
                            fontWeight: FontWeight.bold,
                            maxLines: 1,
                          ),
                          utils.tvCustom(
                            label,
                            AppColors.grey600,
                            10.5,
                            textAlignment: TextAlign.start,
                            fontWeight: FontWeight.w600,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    if (showArrow)
                      Icon(Icons.chevron_right_rounded,
                          color: AppColors.grey500, size: 22.capR()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendPill(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.capW(), vertical: 5.capH()),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20.capR()),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.capR(),
            height: 7.capR(),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 6.capW()),
          utils.tvCustom(
            label,
            color.withOpacity(0.85),
            10.5,
            fontWeight: FontWeight.w700,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _paymentMiniChip({
    required String label,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    final formatted =
        value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

    return Container(
      height: 54.capR(),
      padding: EdgeInsets.symmetric(horizontal: 12.capW()),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14.capR()),
      ),
      child: Row(
        children: [
          Container(
            width: 30.capR(),
            height: 30.capR(),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.white, size: 16.capR()),
          ),
          SizedBox(width: 10.capW()),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                utils.tvCustom(
                  label,
                  color.withOpacity(0.85),
                  11,
                  textAlignment: TextAlign.start,
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                ),
                utils.tvCustom(
                  formatted,
                  AppColors.black,
                  14,
                  textAlignment: TextAlign.start,
                  fontWeight: FontWeight.w800,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, Color color, String value, int maxLines) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32.capR(),
          height: 32.capR(),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16.capR()),
        ),
        SizedBox(width: 12.capW()),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 6.capH()),
            child: utils.tvCustom(
              value.isEmpty ? '-' : value,
              AppColors.black,
              13,
              textAlignment: TextAlign.start,
              maxLines: maxLines,
            ),
          ),
        ),
      ],
    );
  }

  void _showUserDetails() {
    final userData = controller.user.userData;
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.capR()),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.capR()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64.capR(),
                height: 64.capR(),
                decoration: const BoxDecoration(
                  color: AppColors.mainColor,
                  shape: BoxShape.circle,
                ),
                child:
                    Icon(Icons.person, color: AppColors.white, size: 32.capR()),
              ),
              SizedBox(height: 12.capH()),
              utils.tvCustom(
                userData?.usersName ?? '',
                AppColors.mainColor,
                17,
                fontWeight: FontWeight.bold,
                maxLines: 1,
              ),
              SizedBox(height: 20.capH()),
              _detailRow(Icons.email_outlined, AppColors.red300,
                  userData?.emailId ?? '', 2),
              SizedBox(height: 14.capH()),
              _detailRow(Icons.phone_outlined, AppColors.green500,
                  userData?.mobile ?? '', 1),
              SizedBox(height: 14.capH()),
              _detailRow(Icons.business_outlined, AppColors.secondColor,
                  userData?.branchName ?? '', 1),
              SizedBox(height: 24.capH()),
              SizedBox(
                width: double.infinity,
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
                    'Close',
                    AppColors.grey800,
                    14,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.white,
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
                  color: AppColors.red400.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.logout_rounded,
                    color: AppColors.red400, size: 28.capR()),
              ),
              SizedBox(height: 16.capH()),
              utils.tvCustom(
                'Logout?',
                AppColors.mainColor,
                18,
                fontWeight: FontWeight.bold,
                maxLines: 1,
              ),
              SizedBox(height: 8.capH()),
              utils.tvCustom(
                'Are you sure you want to logout from this app?',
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
                        AppStorage.clearUser();
                        AppStorage.clearClientConfig();
                        Get.offAllNamed(Routes.CLIENT_CODE);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red400,
                        padding: EdgeInsets.symmetric(vertical: 12.capH()),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.capR()),
                        ),
                        elevation: 0,
                      ),
                      child: utils.tvCustom(
                        'Logout',
                        AppColors.white,
                        14,
                        fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainColor,
      body: Obx(() {
        final hasData = controller.dashBoardData.value.total != null;
        if (controller.isLoading.value && !hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final userName = controller.user.userData?.usersName ?? 'Rider';

        return SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    20.capR(), 8.capH(), 12.capR(), 20.capH()),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(16.capR()),
                      onTap: _showUserDetails,
                      child: Container(
                        padding: EdgeInsets.all(10.capR()),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16.capR()),
                        ),
                        child: Icon(Icons.person,
                            color: AppColors.mainColor, size: 24.capR()),
                      ),
                    ),
                    SizedBox(width: 12.capW()),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          utils.tvCustom(
                            'Welcome back',
                            AppColors.white.withOpacity(0.7),
                            12,
                            textAlignment: TextAlign.start,
                            maxLines: 1,
                          ),
                          utils.tvCustom(
                            userName,
                            AppColors.white,
                            18,
                            textAlignment: TextAlign.start,
                            fontWeight: FontWeight.bold,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    Showcase(
                      key: controller.logoutKey,
                      title: 'Logout',
                      description: 'Tap here to logout from the app.',
                      targetShapeBorder: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(Icons.logout, color: AppColors.white),
                        onPressed: _confirmLogout,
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
                  child: RefreshIndicator(
                    onRefresh: () async => {
                      controller.getDashBoardData(),
                      controller.fetchCollectedPaymentData(),
                      controller.pickupService.fetchPickups()
                    },
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                              16.capR(), 24.capH(), 16.capR(), 24.capH()),
                          children: [
                            Obx(() {
                              final items =
                                  controller.collectedPaymentData.value.items;
                              final hasData = items != null &&
                                  items.isNotEmpty &&
                                  (items.first.response ?? 0) == 1;
                              final totalPaymentStr = hasData
                                  ? (items.first.totalPayment ?? '0')
                                  : '0';
                              final cashPaymentsStr = hasData
                                  ? (items.first.cashPayments ?? '0')
                                  : '0';
                              final onlinePaymentsStr = hasData
                                  ? (items.first.onlinePayments ?? '0')
                                  : '0';
                              final totalPayment = double.tryParse(totalPaymentStr);
                              final cashPayments = double.tryParse(cashPaymentsStr);
                              final onlinePayments = double.tryParse(onlinePaymentsStr);

                              return Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius:
                                      BorderRadius.circular(16.capR()),
                                  border: Border.all(color: AppColors.grey200),
                                ),
                                padding: EdgeInsets.all(16.capR()),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.credit_card,
                                            color: AppColors.mainColor,
                                            size: 22.capR()),
                                        SizedBox(width: 10.capW()),
                                        utils.tvCustom(
                                          'Collected Payment',
                                          AppColors.mainColor,
                                          13,
                                          textAlignment: TextAlign.start,
                                          fontWeight: FontWeight.w700,
                                          maxLines: 1,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.capH()),
                                    utils.tvCustom(
                                      '₹${totalPayment?.toStringAsFixed(2) ?? '0.00'}',
                                      AppColors.black,
                                      22,
                                      textAlignment: TextAlign.start,
                                      fontWeight: FontWeight.w800,
                                      maxLines: 1,
                                    ),
                                    SizedBox(height: 10.capH()),
                                    // Row(
                                    //   children: [
                                    //     Expanded(
                                    //       child: _paymentMiniChip(
                                    //         label: 'Cash',
                                    //         value: cashPayments ?? 0.0,
                                    //         color: AppColors.yellow900,
                                    //         icon: Icons.money_outlined,
                                    //       ),
                                    //     ),
                                    //     SizedBox(width: 10.capW()),
                                    //     Expanded(
                                    //       child: _paymentMiniChip(
                                    //         label: 'Online',
                                    //         value: onlinePayments ?? 0.0,
                                    //         color: AppColors.green400,
                                    //         icon: Icons.qr_code_2,
                                    //       ),
                                    //     ),
                                    //   ],
                                    // ),
                                  ],
                                ),
                              );
                            }),
                            SizedBox(height: 16.capH()),
                            Showcase(
                              key: controller.orderCountKey,
                              title: 'Orders Overview',
                              description:
                                  'View your order stats here. Tap on each section for details.',
                              targetShapeBorder: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16.capR())),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius:
                                      BorderRadius.circular(16.capR()),
                                  border: Border.all(color: AppColors.grey200),
                                ),
                                padding: EdgeInsets.all(16.capR()),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.bar_chart_rounded,
                                            color: AppColors.mainColor,
                                            size: 22.capR()),
                                        SizedBox(width: 10.capW()),
                                        utils.tvCustom(
                                          'Orders Overview',
                                          AppColors.mainColor,
                                          13,
                                          textAlignment: TextAlign.start,
                                          fontWeight: FontWeight.w700,
                                          maxLines: 1,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.capH()),
                                    Center(
                                      child: Obx(() {
                                        final total = controller
                                                .dashBoardData.value.total ??
                                            0;
                                        final ringSize = 150.capR();
                                        return SizedBox(
                                          width: ringSize,
                                          height: ringSize,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              PieChart(
                                                dataMap: controller
                                                            .dashBoardData
                                                            .value
                                                            .total !=
                                                        null
                                                    ? {
                                                        'Pending': controller
                                                                .dashBoardData
                                                                .value
                                                                .pending
                                                                ?.toDouble() ??
                                                            0,
                                                        'Successful': controller
                                                                .dashBoardData
                                                                .value
                                                                .succesful
                                                                ?.toDouble() ??
                                                            0,
                                                        'Failed': controller
                                                                .dashBoardData
                                                                .value
                                                                .failed
                                                                ?.toDouble() ??
                                                            0,
                                                      }
                                                    : {
                                                        'Pending': 0,
                                                        'Successful': 0,
                                                        'Failed': 0,
                                                      },
                                                animationDuration:
                                                    const Duration(
                                                        milliseconds: 800),
                                                chartRadius: ringSize,
                                                colorList: const [
                                                  AppColors.amber600,
                                                  AppColors.green500,
                                                  AppColors.red400
                                                ],
                                                initialAngleInDegree: 0,
                                                chartType: ChartType.ring,
                                                ringStrokeWidth: 14.capR(),
                                                legendOptions:
                                                    const LegendOptions(
                                                  showLegends: false,
                                                ),
                                                chartValuesOptions:
                                                    const ChartValuesOptions(
                                                  showChartValues: false,
                                                ),
                                              ),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  utils.tvCustom(
                                                    '$total',
                                                    AppColors.mainColor,
                                                    28,
                                                    fontWeight: FontWeight.w800,
                                                    maxLines: 1,
                                                  ),
                                                  utils.tvCustom(
                                                    'total orders',
                                                    AppColors.grey600,
                                                    10,
                                                    fontWeight: FontWeight.w600,
                                                    maxLines: 1,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ),
                                    SizedBox(height: 12.capH()),
                                    Center(
                                      child: Wrap(
                                        spacing: 8.capW(),
                                        runSpacing: 6.capH(),
                                        children: [
                                          _legendPill(
                                              'Pending', AppColors.amber600),
                                          _legendPill(
                                              'Successful', AppColors.green500),
                                          _legendPill(
                                              'Failed', AppColors.red400),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20.capH()),
                                    // par = 0 (To get all orders)
                                    // par = 1 (To get all pending jobs)
                                    // par = 2 (To get all successful jobs)
                                    // par = 3 (To get all unsuccessful jobs)
                                    Row(
                                      children: [
                                        _statTile(
                                          label: 'Total',
                                          count: controller
                                                  .dashBoardData.value.total
                                                  ?.toInt() ??
                                              0,
                                          color: AppColors.indigo500,
                                          icon: Icons.list_alt_rounded,
                                          onTap: () {
                                            Get.toNamed(Routes.ORDER_LIST,
                                                arguments: 0);
                                          },
                                        ),
                                        SizedBox(width: 10.capW()),
                                        _statTile(
                                          label: 'Pending',
                                          count: controller.dashBoardData.value
                                                  .pending ??
                                              0,
                                          color: AppColors.amber600,
                                          icon: Icons.hourglass_bottom_rounded,
                                          onTap: () {
                                            Get.toNamed(Routes.ORDER_LIST,
                                                arguments: 1);
                                          },
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10.capH()),
                                    Row(
                                      children: [
                                        _statTile(
                                          label: 'Successful',
                                          count: controller.dashBoardData.value
                                                  .succesful ??
                                              0,
                                          color: AppColors.green500,
                                          icon: Icons.check_circle_rounded,
                                          onTap: () {
                                            Get.toNamed(Routes.ORDER_LIST,
                                                arguments: 2);
                                          },
                                        ),
                                        SizedBox(width: 10.capW()),
                                        _statTile(
                                          label: 'Failed',
                                          count: controller
                                                  .dashBoardData.value.failed ??
                                              0,
                                          color: AppColors.red400,
                                          icon: Icons.cancel_rounded,
                                          onTap: () {
                                            Get.toNamed(Routes.ORDER_LIST,
                                                arguments: 3);
                                          },
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10.capH()),
                                    Row(
                                      children: [
                                        _statTile(
                                          label: 'Pickups',
                                          count: controller.pickupService.openCount,
                                          color: AppColors.purple500,
                                          icon: Icons.warehouse_rounded,
                                          showArrow: true,
                                          onTap: () {
                                            Get.toNamed(Routes.PICKUP_LIST);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
