
import 'package:dms_app/appConstants/appConstants.dart';
import 'package:dms_app/modules/order_detail/response_models.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:latlong2/latlong.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/utils/customtextfield/customtextfield.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../order_list/order_data_model.dart';
import 'box_scan_view.dart';
import 'order_detail_controller.dart';


class OrderDetailView extends GetView<OrderDetailController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    return Scaffold(
      backgroundColor: AppColors.main50,
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: AppColors.mainColor,
      ),
      body:
         Obx(()=> SafeArea(child: 
          _buildBody(context))
        ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final order = controller.order.value;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(order),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 16),
              _OrderInfoCard(order: order),
              const SizedBox(height: 16),
              _ConsigneeCard(order: order),
              const SizedBox(height: 16),
              if (order.isPickup && controller.orderType.value == PICKED) ...[
              // Return pickup: no OTP, Delivered To or payment fields
              _RouteMapSection(controller: controller),
              const SizedBox(height: 16),
              _PickupConfirmationCard(order: order, controller: controller),
              const SizedBox(height: 10),
              ] else if(controller.orderType.value == DELIVERED) ...[
              _RouteMapSection(controller: controller),
              const SizedBox(height: 16),
              _DeliveryConfirmationCard(order: order, controller: controller),
              const SizedBox(height: 4),
              Visibility(
                visible: order.pRODUCT == "COD",
                child: Card(
                  color: AppColors.white,
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text('Payment Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
                        const SizedBox(height: 8),
                        Row(
                                    children: [
                                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => {
                            controller.paymentMode.value = "Cash"
                          },
                          icon:  Icon(Icons.money, color: controller.paymentMode.value == "Cash" ? AppColors.white : AppColors.mainColor ),
                          label:  Text('By Cash', style: TextStyle(color: controller.paymentMode.value == "Cash" ? AppColors.white : AppColors.mainColor )),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.mainColor),
                            backgroundColor: controller.paymentMode.value != "Cash" ? AppColors.white : AppColors.green300,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                         ),
                        //               const SizedBox(width: 8),
                        //               Expanded(
                        // child: ElevatedButton.icon(
                        //   onPressed: () => {
                        //     controller.paymentMode.value = "Online"
                        //   },
                        //   icon:  Icon(Icons.qr_code, color: controller.paymentMode.value == "Online" ? AppColors.white : AppColors.mainColor ),
                        //   label:  Text('Online', style: TextStyle(color: controller.paymentMode.value == "Online" ? AppColors.white : AppColors.mainColor )),
                        //   style: OutlinedButton.styleFrom(
                        //       side: const BorderSide(color: AppColors.mainColor),
                        //       backgroundColor: controller.paymentMode.value != "Online" ? AppColors.white : AppColors.green300,
                        //     padding: const EdgeInsets.symmetric(vertical: 12),
                        //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        //   ),
                        // ),
                        //               ),
                                    ],
                                  ),
                      ],
                    ),
                  ),
                ),
              ),
              // const SizedBox(height: 10),
              // Visibility(
              //   visible: order.pRODUCT == "COD" && controller.paymentMode.value == "Online",
              //   child: _PaymentQrSection(controller: controller)),
              const SizedBox(height: 10,),
              ]else ...[
              Card(
                color: AppColors.white,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: 
                      Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       Text(order.isPickup ? 'Not Picked Reason' : 'Undelivered Reason', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
                      const SizedBox(height: 5,),
                      utils.iconButtonWithRoundedBorder(controller.undeliveredReason.value.message ?? "Please select reason", () async{
                        Items? selectedReason = await utils.customBottomSheet(title: order.isPickup ? "Select Not Picked Reason" : "Select Undelivered Reason", items: controller.undeliveredReasonsData.value , itemLabel: (e)=> e.message ?? "");
                          if(selectedReason != null){
                            controller.undeliveredReason.value = selectedReason;
                          }
                        }, Icons.arrow_drop_down, AppColors.red400, Icons.list, 1, AppColors.red400),
                       
                      ])
                  
                ),
              ),
              ],
              const SizedBox(height: 10,),
              updateOrderView(controller)

            ]),
          ),
        ),
      ],
    );
  }

  SliverAppBar _buildSliverAppBar(Orders order) {
    final statusColor = controller.getStatusColor(order.dELIVERYSTATUS ?? 'PLACED');
    return SliverAppBar(
      // extra room for the RTO tag, which wraps below the AWB in the half-width column
      expandedHeight: (order.rTOSTATUS == "2" || order.isPickup) ? 190 : 160,
      pinned: true,
      stretch: true,
      title: const Text('Order Details', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      centerTitle: true,
      backgroundColor: AppColors.mainColor,
      foregroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // gradient backdrop
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.mainColor ,AppColors.mainColor, AppColors.secondColor],
                ),
              ),
            ),
            Positioned(top: -30, right: -30,
              child: Container(width: 180, height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ))),
            Positioned(bottom: -60, left: -40,
              child: Container(width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ))),
            // content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('AWB: ${order.aWBNUMBER?? '—'}',
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 15,
                                      letterSpacing: 0.5,
                                    )),
                                  if (order.rTOSTATUS == "2")
                                    const _RtoTag(),
                                  if (order.isPickup)
                                    const _PickupTag(),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(order.oRDERNUMBER ?? order.aWBNUMBER ?? 'Order Detail',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,

                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                softWrap: true,
                                ),

                            ],
                          ),
                        ),
                        Flexible(
                          flex: 1,
                          child: Container(
                            decoration: utils.boxDecorationWhite(),
                            child: _StatusBadge(
                              status: order.dELIVERYSTATUS ?? 'PLACED',
                              color: statusColor,
                              large: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Row(
                    //   children: [
                    //     _MetaChip(icon: Icons.payments_outlined,
                    //       label: order.pRODUCT ?? 'COD'),
                    //     const SizedBox(width: 8),
                    //     _MetaChip(icon: Icons.inventory_2_outlined,
                    //       label: '${order.aCTUALWEIGHT ?? 1} kg'),
                    //     const SizedBox(width: 8),
                    //     _MetaChip(icon: Icons.money,
                    //       label: order.cOLLECTABLEVALUE ?? '0.00'),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



updateOrderView(OrderDetailController controller) {
  if (controller.isPickup && controller.orderType.value == PICKED) {
    // "Picked" when every check is ticked PASS, else "QC Failed" (asks to confirm first)
    return Card(
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Obx(() {
          if (controller.allQcPassed) {
            return utils.mainButton("Picked", () => controller.onPickedOrQcFailed(), AppColors.green700);
          }
          final missing = controller.qcPass.where((pass) => !pass).length;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: _qcFailColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$missing ${missing == 1 ? 'check' : 'checks'} not marked PASS',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _qcFailText),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => controller.onPickedOrQcFailed(),
                  icon: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                  label: const Text('QC Failed',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _qcFailColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
  if (controller.isPickup && controller.orderType.value == NOT_PICKED) {
    return Card(
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: utils.mainButton("Mark Not Picked", () => controller.submitPickup(NOT_PICKED), AppColors.red400),
      ),
    );
  }
  return Card(
    color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Visibility(
              visible: controller.orderType.value == UNDELIVERED,
              child: Flexible(
                flex: 1,
                child: 
              utils.mainButton( "Mark UnDelivered", () async{
                  if(controller.undeliveredReason.value.message == null){
                    utils.errorSnackBar("Error", "Please select undelivered reason");
                  }else{
                   controller.markOrderDeliverUnDeliver(UNDELIVERED);
                  }
              }, AppColors.red400)),
            ),
            const SizedBox(width: 5,),
            Visibility(
              visible: controller.orderType.value == DELIVERED,
              child: Flexible(
                flex: 1,
                child: 
              utils.mainButton("Deliver", (){
                controller.markOrderDeliverUnDeliver(DELIVERED);
              }, AppColors.green700)),
            )
          ],
        ),
      ),
  );
}

// ─────────────────────────────────────────────
//  Order Info Card
// ─────────────────────────────────────────────
class _OrderInfoCard extends StatelessWidget {
  final Orders order;
  const _OrderInfoCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Order Information',
      icon: Icons.receipt_long_outlined,
      child: Column(
        children: [
          _InfoRow(label: 'AWB Number',   value: order.aWBNUMBER ?? '—', copyable: true),
          _InfoRow(label: 'Order No', value: order.oRDERNUMBER ?? '—'),
          _InfoRow(label: 'Description',  value: order.iTEMDESCRIPTION ?? '—'),
          _InfoRow(label: 'Weight',     value: '${order.aCTUALWEIGHT ?? 1} kg'),
          if (order.isPickup)
            const _InfoRow(label: 'Task', value: 'PICKUP (return)', valueColor: Color(0xFF1D4ED8), bold: true),
          _InfoRow(label: 'Payment',
            value: order.pRODUCT ?? '—',
            valueColor: order.pRODUCT == 'COD' ? AppColors.yellow900 : AppColors.green400),
          _InfoRow(label: 'Amount',
            value: '₹ ${order.cOLLECTABLEVALUE ?? "0.00"}',
            valueColor: AppColors.black,
            bold: true,
            last: true),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Consignee Card
// ─────────────────────────────────────────────
class _ConsigneeCard extends StatelessWidget {
  final Orders order;
  const _ConsigneeCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Consignee Details',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          _InfoRow(label: 'Name',    value: order.cONSIGNEE ?? '—'),
          _InfoRow(label: 'Mobile',  value: maskMobileNumber(order.mOBILE ?? "") ),
          _InfoRow(label: 'Address', value: order.cONSIGNEEADDRESS1 ?? '—', last: true, multiLine: true),
          _InfoRow(label: 'Pin-Code', value: order.pINCODE ?? '—', last: true, multiLine: true),
        ],
      ),
    );
  }
}

class _RouteMapSection extends StatelessWidget {
  final OrderDetailController controller;
  const _RouteMapSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Delivery Route',
      icon: Icons.map_outlined,
      child: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TabBar(
              labelColor: AppColors.mainColor,
              unselectedLabelColor: AppColors.grey600,
              indicatorColor: AppColors.mainColor,
              indicatorWeight: 3,
              tabs: [
                Tab(text: 'Info'),
                Tab(text: 'Map'),
              ],
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
               constraints: const BoxConstraints(
                minHeight: 200,
                maxHeight: 340
               ),
              child: TabBarView(
                children: [
                  _RouteInfoView(controller: controller),
                  _RouteMapView(controller: controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteMapView extends StatelessWidget {
  final OrderDetailController controller;
  const _RouteMapView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
       if (controller.isRouteLoading.value) {
        return const Center(child: CircularProgressIndicator(color: AppColors.mainColor));
      }else
      if(!controller.isShowMapView.value){
        return InkWell(
          onTap: ()async{
             await controller.loadDeliveryLocation();
          },
          child: const Center(child: Text("Tap here to show map-route\nMap loading may take a few seconds.",style: TextStyle(color: AppColors.secondColor,),textAlign: TextAlign.center,),));
      }else{
     

      final current = controller.currentLocation.value;
      final delivery = controller.deliveryLocation.value;
      if (current == null && delivery == null) {
        if (controller.deliveryAddress.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                controller.deliveryAddress,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.grey600, fontSize: 14),
              ),
            ),
          );
        }

        return const Center(
          child: Text(
            'Waiting for current location or delivery address...',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey600, fontSize: 14),
          ),
        );
      }

      final markers = <Marker>[];
      if (current != null) {
        markers.add(Marker(
          point: current,
          width: 40,
          height: 40,
          child: const Icon(Icons.my_location, color: AppColors.orange600 , size: 15),
        ));
      }
      if (delivery != null) {
        markers.add(Marker(
          point: delivery,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: AppColors.green700, size: 34),
        ));
      }

      final boundsPoints = <LatLng>[];
      if (current != null) boundsPoints.add(current);
      if (delivery != null) boundsPoints.add(delivery);
      final bounds = LatLngBounds.fromPoints(boundsPoints);

      final map = Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: current ?? delivery ?? const LatLng(20.5937, 78.9629),
              initialZoom: 13,
              initialCameraFit: boundsPoints.isNotEmpty
                  ? CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(18))
                  : null,
                  onMapReady: () {
                    controller.markMapReady();
                  },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app_dms',
              ),
              if (markers.isNotEmpty) MarkerLayer(markers: markers),
              if (controller.routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: controller.routePoints,
                      color: AppColors.blue600,
                      strokeWidth: 3,
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
              right: 10,
              bottom: 10,
              child:  InkWell(
                onTap: (){
                  utils.openUrlInBrowser("https://www.openstreetmap.org/");
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.grey400.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '© OpenStreetMap',
                    style: TextStyle(fontSize: 10, color: AppColors.black),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
          
        ],
      );

      return Column(
        children: [
          Expanded(child: map),
          if (controller.deliveryAddress.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Delivery address:\n${controller.deliveryAddress}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.grey600, fontSize: 13),
              ),
            ),
        ],
      );
     }
    }
    );
  }
}

class _RouteInfoView extends StatelessWidget {
  final OrderDetailController controller;
  const _RouteInfoView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isRouteLoading.value) {
        return const Center(child: Text('Resolving route details...'));
      }
      if (controller.routeError.value.isNotEmpty) {
        return Center(child: Text(controller.routeError.value, style: const TextStyle(color: AppColors.grey600)));
      }

      final current = controller.currentLocation.value;
      final delivery = controller.deliveryLocation.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (current != null)
            _InfoRow(label: 'Current Location', value: '${current.latitude.toStringAsFixed(5)}, ${current.longitude.toStringAsFixed(5)}'),
          if (current == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('Current location is not available.', style: TextStyle(color: AppColors.grey600)),
            ),
          if (delivery != null)
            _InfoRow(
              label: 'Delivery Location',
              value: '${delivery.latitude.toStringAsFixed(5)}, ${delivery.longitude.toStringAsFixed(5)}',
              last: true,
              multiLine: true,
            ),
          if (delivery == null)
            const SizedBox(height: 6),
          if (delivery == null)
            const Text('Delivery coordinates unavailable; using address text instead.', style: TextStyle(color: AppColors.grey600, fontSize: 13)),
          const SizedBox(height: 16),
          const Text('Delivery address', style: TextStyle(fontSize: 14, color: AppColors.grey700, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            controller.deliveryAddress.isNotEmpty ? controller.deliveryAddress : 'Address not available',
            style: const TextStyle(fontSize: 13, color: AppColors.grey600),
          ),
          if (current != null && delivery != null) ...[
            const SizedBox(height: 16),
            const Text('Approx. distance', style: TextStyle(fontSize: 14, color: AppColors.grey700, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(const Distance().as(LengthUnit.Kilometer, current, delivery).toStringAsFixed(1) + ' km',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black)),
          ],
        ],
      );
    });
  }
}

  String maskMobileNumber(String mobile) {
    if (mobile.length <= 3) return mobile;
    final masked = '*' * (mobile.length - 3);
    final lastThree = mobile.substring(mobile.length - 3);
    return '$masked$lastThree';
  }


class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.main50,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color:  AppColors.mainColor),
            SizedBox(height: 16),
            Text('Loading order details…',
              style: TextStyle(color: AppColors.black, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: AppColors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 4)),
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.main50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.mainColor, size: 18),
                ),
                const SizedBox(width: 10),
                Text(title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                    letterSpacing: -0.2,
                  )),
                const Spacer(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.grey200, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;
  final bool copyable;
  final bool multiLine;
  final bool bold;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.last = false,
    this.copyable = false,
    this.multiLine = false,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 110,
                child: Text(label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.grey600,
                    fontWeight: FontWeight.w500,
                  )),
              ),
              Expanded(
                child: Text(value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                    color: valueColor ?? AppColors.black,
                  )),
              ),
              if (copyable) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: value));
                    Get.snackbar('Copied', value,
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.mainColor,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(12),
                    );
                  },
                  child: const Icon(Icons.copy_outlined, size: 14, color: AppColors.grey600),
                ),
              ],
            ],
          ),
        ),
        if (!last) const Divider(color: AppColors.grey200, height: 1),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;
  final bool large;

  const _StatusBadge({required this.status, required this.color, this.large = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(large ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: large ? 13 : 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _RtoTag extends StatelessWidget {
  const _RtoTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFC2410C),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.keyboard_return_rounded, size: 12, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'RTO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}


// QC Failed colours (the confirm sheet in order_detail_controller.dart uses the same values)
const Color _qcFailColor = Color(0xFFC2410C);
const Color _qcFailText = Color(0xFF9A3412);

class _PickupTag extends StatelessWidget {
  const _PickupTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1D4ED8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_upward_rounded, size: 12, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'PICKUP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Pickup Confirmation Card (return pickup, replaces Delivery Confirmation)
// ─────────────────────────────────────────────
class _PickupConfirmationCard extends StatelessWidget {
  final Orders order;
  final OrderDetailController controller;

  const _PickupConfirmationCard({required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Pickup Confirmation',
      icon: Icons.check_circle_outline,
      child: Obx(() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Item Check', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
              if (order.qcList.isNotEmpty)
                Text(
                  '${controller.qcPass.where((p) => p).length} of ${order.qcList.length} passed',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.grey600),
                ),
            ],
          ),
          if (order.qcList.isNotEmpty) ...[
            const SizedBox(height: 2),
            const Text('Tap a check to mark it PASS if the item matches.',
              style: TextStyle(fontSize: 12, color: AppColors.grey600)),
          ],
          const SizedBox(height: 10),
          if (order.qcList.isEmpty)
            const Text('No item checks for this order.', style: TextStyle(fontSize: 13, color: AppColors.grey600)),
          for (var i = 0; i < order.qcList.length; i++) ...[
            _QcCheckTile(
              name: order.qcList[i].name,
              value: order.qcList[i].value,
              pass: controller.qcPass[i],
              onTap: () => controller.toggleQcPass(i, !controller.qcPass[i]),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),

          // Item photo (optional)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text.rich(
                TextSpan(
                  text: 'Item Photo ',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
                  children: [
                    TextSpan(text: '(optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey600)),
                  ],
                ),
              ),
              Visibility(
                visible: controller.podImage.value != null,
                child: InkWell(
                  onTap: () => controller.showProofOfDeliveryDialog(),
                  child: const Text('Change', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondColor)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (controller.podImage.value != null)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(controller.podImage.value!),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Material(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => controller.showProofOfDeliveryDialog(),
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(
                  painter: _DashedBorderPainter(color: const Color(0xFFBDBDBD), radius: 12),
                  child: SizedBox(
                    height: 92,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(color: Color(0xFFE8EAF6), shape: BoxShape.circle),
                          child: const Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.secondColor),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Add item photo',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.secondColor)),
                            Text('Camera or gallery', style: TextStyle(fontSize: 12, color: AppColors.grey600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      )),
    );
  }
}

/// One QC check: small label on top, full-width value, PASS toggle top-right.
class _QcCheckTile extends StatelessWidget {
  final String name;
  final String value;
  final bool pass;
  final VoidCallback onTap;

  const _QcCheckTile({required this.name, required this.value, required this.pass, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pass ? const Color(0xFFF1F8F1) : const Color(0xFFFFF7ED),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: pass ? const Color(0xFFA5D6A7) : const Color(0xFFFDBA74),
          width: pass ? 1 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name.toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: AppColors.grey600),
                    ),
                  ),
                  _PassChip(pass: pass),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.black),
              ),
              if (!pass) ...[
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.error_outline, size: 14, color: _qcFailText),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text('Not ticked, counts as not matching',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _qcFailText)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PassChip extends StatelessWidget {
  final bool pass;
  const _PassChip({required this.pass});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: pass ? const Color(0xFF2E7D32) : AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: pass ? const Color(0xFF2E7D32) : const Color(0xFF9E9E9E), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pass)
            const Icon(Icons.check_rounded, size: 15, color: AppColors.white)
          else
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF757575), width: 1.5),
              ),
            ),
          const SizedBox(width: 6),
          Text('PASS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: pass ? AppColors.white : const Color(0xFF424242),
            )),
        ],
      ),
    );
  }
}

/// Dashed rounded-rectangle border for the empty photo box.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      Radius.circular(radius),
    );
    final path = ui.Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _PaymentQrSection extends StatelessWidget {
  final OrderDetailController controller;
  const _PaymentQrSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Payment QR',
      icon: Icons.qr_code_2_outlined,
      child: Obx(() {
        final url = controller.qrPaymentData.value.imageUrl;
        final hasUrl = url != null && url.trim().isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            ElevatedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.mainColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 4),
              ),
              onPressed: controller.showPaymentQrFullScreen,
              icon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.qr_code_2, color: AppColors.mainColor),
              ),
              label: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('Generate Qr', style: TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w700,fontSize: 12)),
              ),
            ),
            const SizedBox(width: 5,),
            Obx(
              ()=> Visibility(
                visible: controller.qrPaymentData.value.imageUrl != null,
                child: ElevatedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor:  AppColors.white,
                    side:  BorderSide(color: controller.isOnlinePaymentVerified.value ? AppColors.mainColor:AppColors.red400),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                  ),
                  onPressed: controller.checkOnlinePaymentStatus,
                  icon:  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(Icons.payment, color:controller.isOnlinePaymentVerified.value ? AppColors.green500:AppColors.red300),
                  ),
                  label:  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(controller.isOnlinePaymentVerified.value ? 'Payment Done' :'Check Payment Status', style: TextStyle(color: controller.isOnlinePaymentVerified.value ? AppColors.green500:AppColors.red300 , fontWeight: FontWeight.w700,fontSize: 12))),
                ),
              ),
            )]),
            const SizedBox(height: 12),
            if (hasUrl)
              InkWell(
                onTap:(){
                  Get.to(()=>  _FullScreenImage(
                    url: url ?? "",
                    label: 'Payment QR Code',
                  ));
                },
                child:
               ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  color: Colors.black.withOpacity(0.03),
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined),
                  ),
                )),
              )
            
          ],
        );
      }),
    );
  }
}

// Restored full-screen widget used by Pod image tiles.
class _FullScreenImage extends StatelessWidget {
  final String url;
  final String label;

  const _FullScreenImage({required this.url, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.main50,
      appBar: AppBar(
        backgroundColor: AppColors.mainColor,
        foregroundColor: Colors.white,
        title: Text(label),
      ),
      body: SafeArea(
        child: Container(
          width: Get.width,
          height: double.infinity,
          child: InteractiveViewer(
            child: CachedNetworkImage(
              imageUrl: url,
              errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Delivery Confirmation Card
// ─────────────────────────────────────────────
class _DeliveryConfirmationCard extends StatelessWidget {
  final Orders order;
  final OrderDetailController controller;

  const _DeliveryConfirmationCard({required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    return _SectionCard(
      title: 'Delivery Confirmation',
      icon: Icons.check_circle_outline,
      child: Obx(() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // box scan comes first, only when the order has boxes
          if (controller.hasBoxes) ...[
            BoxScanSection(controller: controller),
            const SizedBox(height: 16),
          ],
          if(order.isOTP == "1")...[
          const Text('OTP Verification', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 4),
          InkWell(
            onTap: (){
              //controller.isOtpVerified.value ? null : controller.showOtpView.value = true;
            },
            child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: controller.isOtpVerified.value? AppColors.mainColor.withOpacity(0.1):AppColors.red400.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: controller.isOtpVerified.value? AppColors.mainColor.withOpacity(0.3) : AppColors.red400.withOpacity(0.3)),
                ),
                child:  Row(
                  children: [
                   // Icon(controller.isOtpVerified.value? Icons.check_circle : Icons.cancel, color: controller.isOtpVerified.value? mainColor : red400, size: 20),
                    const SizedBox(width: 8),
                    Text(controller.isOtpVerified.value ? 'OTP Verified':'Please Verify Customer OTP', style: TextStyle(color: controller.isOtpVerified.value? AppColors.mainColor : AppColors.red400, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ),
          Visibility(
            visible:  !controller.isOtpVerified.value ,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                const Text(
                  'Enter the 6-digit OTP sent to customer mobile number',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 24),
                Form(
                  key: formKey,
                  child: MaterialPinFormField(
                    length: 6,
                    theme: MaterialPinTheme(
                      shape: MaterialPinShape.outlined,
                      cellSize: const Size(40, 40),
                      borderRadius: BorderRadius.circular(12),
                      borderWidth: 1.5,
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Please enter all 6 digits';
                      }
                      return null;
                    },
                    onSaved: (value) {
                     controller.otpCode.value = value ?? '';
                    },
                    onChanged: (value) => controller.otpCode.value = value,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => controller.reSendOtp(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.mainColor),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Resend OTP', style: TextStyle(color: AppColors.mainColor)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() == true) {
                            formKey.currentState?.save();
                            controller.verifyOtp();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mainColor,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Verify', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ],
          const SizedBox(height: 8),
          const Text('Delivered To', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.grey300),
            ),
            child: DropdownButton<String>(
              value: controller.deliveredTo.value,
              isExpanded: true,
              underline: const SizedBox(),
              items: ['Self', 'Other'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: const TextStyle(color: AppColors.black)),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  controller.deliveredTo.value = newValue;
                  if (newValue == 'Other') {
                    controller.deliveredToName.text = '';
                  }else{
                    controller.deliveredToName.text = order.cONSIGNEE ?? "";
                  }
                }
              },
            ),
          ),

            const SizedBox(height: 8),
            CustomTextField(
              controller: controller.deliveredToName,
              readOnly: controller.deliveredTo.value == "Self" ? true :false,
              labelText: "Person Name",
               prefixIcon: const Icon(Icons.person_outline),
               hintText: 'Enter person name',
                obscureText: false,
                onChanged: (value) {
                  controller.deliveredToName.text = value;
                },
                                  //errorText: controller.emailError.value != "" ? controller.emailError.value : null,
                                ),
          const SizedBox(height: 16),

          // Payment Amount
          const Text('Payment Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 8),
          if (order.pRODUCT == 'PPD') ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.mainColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.mainColor.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  // Icon(Icons.check_circle, color: mainColor, size: 20),
                  SizedBox(width: 8),
                  Text('Pre-Paid Delivery - Amount: ₹0', style: TextStyle(color: AppColors.mainColor, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ] else if (order.pRODUCT == 'COD') ...[
            CustomTextField(
              controller: controller.collectedAmount,
              labelText: "Collected Amount (₹)",
               prefixIcon: const Icon(Icons.money),
               hintText: 'Enter collected amount',
                obscureText: false,
                onChanged: (value) {
                  controller.collectedAmount.text = value;
                },
                                  //errorText: controller.emailError.value != "" ? controller.emailError.value : null,
                                ),
            
          ],
          const SizedBox(height: 16),

          // POD Image
           Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [ 
            const Text('Proof of Delivery', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
             InkWell(
              onTap: (){
                controller.showProofOfDeliveryDialog();
              },
              child:
               Visibility(
                visible: controller.podImage.value != null,
                child: 
                const Text('Change', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondColor)))),

             ]),
          const SizedBox(height: 8),
         
          if (controller.podImage.value != null) ...[
            const SizedBox(height: 8),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(controller.podImage.value!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ]else ...[
              InkWell(
                onTap: (){controller.showProofOfDeliveryDialog();},
                child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.grey300),
                ),
                child: const Center(child: Text("Add proof of delivery",style: TextStyle(color: AppColors.red300),)),
                            ),
              ),
          ],
           const SizedBox(height: 8),
          
          // Signature
         
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [ 
            const Text('Recipient Signature', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
             InkWell(
              onTap: (){
                   controller.captureSignature(context);
              },
              child: Visibility(
                visible: controller.signature.value != null,
                child:  const Text('Change', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondColor)))),

             ]),
          const SizedBox(height: 8),
          if (controller.signature.value != null) ...[
            const SizedBox(height: 8),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.grey300),
              ),
              child: Image.memory(controller.signature.value!),
            ),
          ]else ...[
              InkWell(
                onTap: (){
                  controller.captureSignature(context);
                },
                child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.grey300),
                ),
                child: const Center(child: Text("Add customer signature",style: TextStyle(color: AppColors.red300),)),
                            ),
              ),
          ],
        ],
      )),
    );
  }
}



