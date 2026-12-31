import 'package:dms_app/appConstants/appConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/modules/order_list/order_data_model.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:showcaseview/showcaseview.dart';
import 'order_list_controller.dart';
import '../../routes/app_pages.dart';

enum OrderStatus {
  assigned,
  inTransit,
  delivered,
  failed,
  pending,
  cancelled,
  returnedToOrigin,
  outForDelivery,
  pickedUp,
  unknown,
}

class _StatusStyle {
  final Color bg;
  final Color text;
  final Color border;
  final IconData icon;
  final String label;

  const _StatusStyle({
    required this.bg,
    required this.text,
    required this.border,
    required this.icon,
    required this.label,
  });
}

const Map<String, _StatusStyle> _statusStyles = {
  'DELIVERED': _StatusStyle(
    bg: Color(0xFFF0FDF4),
    text: Color(0xFF15803D),
    border: Color(0xFF22C55E),
    icon: Icons.check_circle_rounded,
    label: 'DELIVERED',
  ),
  'UNDELIVERED': _StatusStyle(
    bg: Color(0xFFFFF1F2),
    text: Color(0xFFBE123C),
    border: Color(0xFFF43F5E),
    icon: Icons.cancel_rounded,
    label: 'UNDELIVERED',
  ),
};

_StatusStyle _getStatusStyle(String? status) {
  return _statusStyles[status] ??
      const _StatusStyle(
        bg: AppColors.yellow700,
        text: Color.fromARGB(255, 22, 35, 56),
        border: AppColors.yellow700,
        icon: Icons.help_outline_rounded,
        label: 'PENDING',
      );
}

Color _paymentColor(String? type) {
  switch ((type ?? '').toUpperCase()) {
    case 'COD':
      return const Color(0xFF0D9488);
    case 'PREPAID':
      return const Color(0xFF6366F1);
    case 'CREDIT':
      return const Color(0xFFF59E0B);
    default:
      return const Color(0xFF6B7280);
  }
}

class OrderListView extends StatefulWidget {
  const OrderListView({super.key});

  @override
  State<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<OrderListView> {
  late final OrderListController controller;

  final GlobalKey searchKey = GlobalKey();
  final GlobalKey statusKey = GlobalKey();
  final GlobalKey orderCardKey = GlobalKey();
  final GlobalKey helpButtonKey = GlobalKey();

  String _maskMobileNumber(String mobile) {
    if (mobile.length <= 3) return mobile;
    final masked = '*' * (mobile.length - 3);
    final lastThree = mobile.substring(mobile.length - 3);
    return '$masked$lastThree';
  }

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrderListController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.mainColor,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'My Orders',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15.capSp(),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
        actions: const [
          // Showcase(
          //   key: helpButtonKey,
          //   title: 'App Guide',
          //   showArrow: true,
          //   description: 'Tap here anytime to view this tutorial and learn how to use the app.',
          //   targetShapeBorder: const CircleBorder(),
          //   child: IconButton(
          //     icon: const Icon(Icons.help_outline_rounded),
          //     tooltip: 'App Guide',
          //     onPressed: () => _showTutorial(),
          //   ),
          // ),
        ],
        // ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.mainColor),
            );
          }

          if (!AppStorage.isOrderListTutorialShown() &&
              !controller.isTutorialTriggered) {
            controller.isTutorialTriggered = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                //  _showTutorial();
              }
            });
          }
          final orders = controller.filteredOrdersData.value.orders ?? [];
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(children: [
                      Flexible(flex: 7, child: _buildSearchBar()),
                      //  Flexible( flex: 4, child: _buildStatusDropdown()),
                    ]),
                  ),
                  Expanded(
                    child: orders.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: () async {
                              controller.fetchOrders();
                            },
                            child: Showcase(
                                key: orderCardKey,
                                title: 'Order Card',
                                description:
                                    'Tap on any order to view full details, including delivery address, consignee info, and order status.',
                                targetShapeBorder: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16.capR())),
                                child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16.capW(),
                                        vertical: 10.capH()),
                                    itemCount: orders.length + 1,
                                    itemBuilder: (context, index) {
                                      if (index < orders.length) {
                                        return _buildOrderCard(orders[index]);
                                      }
                                      return Obx(() {
                                        if (controller
                                            .isPaginationLoading.value) {
                                          return Padding(
                                            padding: EdgeInsets.all(16.capR()),
                                            child: const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          );
                                        }
                                        return const SizedBox();
                                      });
                                    })),
                          ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Showcase(
        key: searchKey,
        title: 'Search Orders',
        description:
            'Search by AWB number, order reference, or customer name/phone to quickly find specific orders.',
        targetShapeBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.capR())),
        child: Padding(
          padding: EdgeInsets.only(
              left: 8.capW(), top: 8.capH(), bottom: 8.capH(), right: 8.capW()),
          child: Container(
            height: 42.capR(),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.capR()),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4.capR(),
                  offset: Offset(0, 2.capR()),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) {
                controller.searchText.value = value;
                controller.filterOrders(value);
              },
              style: TextStyle(fontSize: 13.capSp()),
              decoration: InputDecoration(
                hintText: "Search by AWB or customer name",
                hintStyle: TextStyle(
                    fontSize: 12.capSp(), color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search,
                    color: Colors.grey.shade400, size: 18.capR()),
                suffixIcon: Obx(() => controller.searchText.value.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          controller.searchText.value = '';
                          controller.filterOrders('');
                        },
                        child: Icon(Icons.clear,
                            color: Colors.grey.shade400, size: 16.capR()),
                      )
                    : const SizedBox()),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.capW(), vertical: 10.capH()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.capR()),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ));
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined,
              size: 72.capR(), color: Colors.grey.shade400),
          SizedBox(height: 16.capH()),
          utils.tvCustom(
            'No orders',
            Colors.grey.shade600,
            18,
            fontWeight: FontWeight.w600,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Orders? order) {
    final style = _getStatusStyle(order?.dELIVERYSTATUS);
    final payColor = _paymentColor(order?.pRODUCT);

    return Showcase(
      key: orderCardKey,
      title: 'Order Card',
      description:
          'Tap on any order to view full details, including delivery address, consignee info, and order status.',
      targetShapeBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.capR())),
      child: Container(
        margin: EdgeInsets.only(bottom: 14.capH()),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.capR()),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12.capR(),
              offset: Offset(0, 4.capR()),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.capR()),
          child: Material(
            color: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4.capH(),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [style.border, style.border.withOpacity(0.3)],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      16.capW(), 14.capH(), 16.capW(), 16.capH()),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8.capW(),
                                  runSpacing: 4.capH(),
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      order?.aWBNUMBER ?? '—',
                                      style: TextStyle(
                                        fontSize: 15.capSp(),
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF0F172A),
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    if (order?.rTOSTATUS == "2")
                                      const _RtoTag(),
                                    if (order?.isPickup == true)
                                      const _PickupTag(),
                                  ],
                                ),
                                if ((order?.oRDERNUMBER ?? '').isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(top: 2.capH()),
                                    child: Text(
                                      'ORDER NO : ${order!.oRDERNUMBER}',
                                      style: TextStyle(
                                        fontSize: 11.capSp(),
                                        color: const Color(0xFF94A3B8),
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.capW()),
                          _StatusBadge(style: style),

                        ],
                      ),

                      SizedBox(height: 14.capH()),
                      _InfoTile(
                        icon: Icons.person_rounded,
                        iconColor: AppColors.secondColor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            utils.tvCustom(
                              order?.cONSIGNEE ?? 'Unknown Consignee',
                              const Color(0xFF1E293B),
                              13,
                              textAlignment: TextAlign.start,
                              fontWeight: FontWeight.w600,
                              maxLines: 1,
                            ),
                            if ((order?.mOBILE ?? '').isNotEmpty)
                              utils.tvCustom(
                                _maskMobileNumber(order!.mOBILE!),
                                const Color(0xFF64748B),
                                11.5,
                                textAlignment: TextAlign.start,
                                maxLines: 1,
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: 8.capH()),

                      // ── Row 3: Delivery address ──────────────────────
                      _InfoTile(
                        icon: Icons.location_on_rounded,
                        iconColor: const Color(0xFFF43F5E),
                        child: Text(
                          _buildAddress(order),
                          style: TextStyle(
                            fontSize: 12.capSp(),
                            color: const Color(0xFF475569),
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      SizedBox(height: 8.capH()),

                      // ── Pickup: item to collect ──────────────────────
                      if (order?.isPickup == true &&
                          (order?.iTEMDESCRIPTION ?? '').isNotEmpty) ...[
                        _InfoTile(
                          icon: Icons.inventory_2_rounded,
                          iconColor: _PickupTag._color,
                          child: utils.tvCustom(
                            order!.iTEMDESCRIPTION!,
                            const Color(0xFF1E293B),
                            12,
                            textAlignment: TextAlign.start,
                            fontWeight: FontWeight.w600,
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(height: 8.capH()),
                      ],

                      // ── Divider ──────────────────────────────────────
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      SizedBox(height: 12.capH()),

                      // ── Row 5: Meta chips row ────────────────────────
                      Wrap(
                        spacing: 8.capW(),
                        runSpacing: 6.capH(),
                        children: [
                          if ((order?.pRODUCT ?? '').isNotEmpty)
                            _MetaChip(
                              label: order!.pRODUCT!.toUpperCase(),
                              color: payColor,
                              icon: Icons.payments_rounded,
                            ),
                          if ((order?.aCTUALWEIGHT ?? '').isNotEmpty)
                            _MetaChip(
                              label: '${order!.aCTUALWEIGHT} kg',
                              color: const Color(0xFF059669),
                              icon: Icons.scale_rounded,
                            ),
                          if (order?.isPickup == true &&
                              order!.qcList.isNotEmpty)
                            _MetaChip(
                              label: '${order.qcList.length} item check${order.qcList.length == 1 ? '' : 's'}',
                              color: _PickupTag._color,
                              icon: Icons.fact_check_rounded,
                            ),
                          if (order?.hasBoxes == true)
                            _MetaChip(
                              label: '${order!.boxes.length} Box${order.boxes.length == 1 ? '' : 'es'} · ${order.scannedBoxCount} scanned',
                              color: const Color(0xFF3730A3),
                              icon: Icons.inventory_2_rounded,
                            ),
                        ],
                      ),

                      SizedBox(height: 12.capH()),

                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ORDER AMOUNT',
                                style: TextStyle(
                                  fontSize: 9.capSp(),
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFCBD5E1),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              utils.tvCustom(
                                '₹${order?.cOLLECTABLEVALUE ?? "0.00"}',
                                const Color(0xFF0F172A),
                                18,
                                textAlignment: TextAlign.start,
                                fontWeight: FontWeight.w800,
                                maxLines: 1,
                              ),
                            ],
                          ),
                          const Spacer(),
                        ],
                      ),
                      SizedBox(height: 8.capH()),
                      Visibility(
                        visible: order?.dELIVERYSTATUS == null ||
                            order?.dELIVERYSTATUS == UNDELIVERED ,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: utils.iconButton("Call ", () {
                                if ((order?.mOBILE ?? '').isNotEmpty) {
                                  utils.openDialPad(order!.mOBILE!);
                                }
                              }, Icons.call, AppColors.green400,
                                  AppColors.white),
                            ),
                            SizedBox(width: 8.capW()),
                            Expanded(
                              child: utils.iconButton("Navigate", () {
                                final fullAddress = [
                                  order?.cONSIGNEEADDRESS1,
                                  order?.cONSIGNEEADDRESS2,
                                  order?.cONSIGNEEADDRESS3,
                                ].where((part) => (part ?? '').isNotEmpty).join(', ');
                                if (fullAddress.isNotEmpty) {
                                  utils.openMaps(fullAddress);
                                }
                              }, Icons.navigation_rounded, AppColors.blue400,
                                  AppColors.white),
                            ),
                            SizedBox(width: 8.capW()),
                            Expanded(
                              child: utils.iconButton("Update", () {
                                final isPickup = order?.isPickup == true;
                                utils.customDialog(
                                    "Need your action",
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        utils.tvCustom(
                                            isPickup
                                                ? 'Please select pickup status'
                                                : 'Please select order update status',
                                            AppColors.black,
                                            14,maxLines: 2),
                                        const SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            utils.iconButton(isPickup ? 'Not Picked' : 'UnDeliver', () {
                                              Get.back();
                                              Get.toNamed(Routes.ORDER_DETAIL,
                                                  arguments: {
                                                    "order": order,
                                                    "type": isPickup ? NOT_PICKED : UNDELIVERED
                                                  })?.then((_) {
                                                controller.fetchOrders();
                                              });
                                            }, Icons.cancel, AppColors.red400,
                                                AppColors.white),
                                            utils.iconButton(
                                              isPickup ? 'Pickup' : 'Deliver',
                                              () {
                                                Get.back();
                                                Get.toNamed(
                                                    Routes.ORDER_DETAIL,
                                                    arguments: {
                                                      "order": order,
                                                      "type": isPickup ? PICKED : DELIVERED
                                                    })?.then((_) {
                                                  controller.fetchOrders();
                                                });
                                              },
                                              Icons.done,
                                              AppColors.green400,
                                              AppColors.white,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ));
                              }, Icons.update, AppColors.yellow800,
                                  AppColors.white),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _buildAddress(Orders? order) {
    final parts = [
      order?.cONSIGNEEADDRESS1,
      order?.cONSIGNEEADDRESS1 != null ? ' ${order!.cONSIGNEEADDRESS1}' : null,
      order?.cONSIGNEEADDRESS2 != null ? ' ${order!.cONSIGNEEADDRESS2}' : null,
      order?.cONSIGNEEADDRESS3 != null ? '${order!.cONSIGNEEADDRESS3}' : null,
    ].whereType<String>().toList();
    return parts.isEmpty ? 'No address provided' : parts.join(', ');
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return raw.length > 10 ? raw.substring(0, 10) : raw;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final _StatusStyle style;
  const _StatusBadge({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.capW(), vertical: 5.capH()),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(20.capR()),
        border: Border.all(color: style.border, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 12.capR(), color: style.text),
          SizedBox(width: 4.capW()),
          Text(
            style.label,
            style: TextStyle(
              color: style.text,
              fontSize: 11.capSp(),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _RtoTag extends StatelessWidget {
  const _RtoTag();

  static const Color _color = Color(0xFFC2410C);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.capW(), vertical: 3.capH()),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6.capR()),
        border: Border.all(color: _color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.keyboard_return_rounded, size: 11.capR(), color: _color),
          SizedBox(width: 4.capW()),
          Text(
            'RTO',
            style: TextStyle(
              color: _color,
              fontSize: 10.capSp(),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupTag extends StatelessWidget {
  const _PickupTag();

  static const Color _color = Color(0xFF1D4ED8);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.capW(), vertical: 3.capH()),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6.capR()),
        border: Border.all(color: _color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_upward_rounded, size: 11.capR(), color: _color),
          SizedBox(width: 4.capW()),
          Text(
            'PICKUP',
            style: TextStyle(
              color: _color,
              fontSize: 10.capSp(),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28.capR(),
          height: 28.capR(),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(7.capR()),
          ),
          child: Icon(icon, size: 15.capR(), color: iconColor),
        ),
        SizedBox(width: 10.capW()),
        Expanded(
            child:
                Padding(padding: EdgeInsets.only(top: 4.capH()), child: child)),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _MetaChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.capW(), vertical: 4.capH()),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(6.capR()),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.capR(), color: color),
          SizedBox(width: 4.capW()),
          utils.tvCustom(
            label,
            color,
            11,
            fontWeight: FontWeight.w600,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
