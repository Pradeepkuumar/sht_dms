
import 'package:get/get.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/core/network/base_api_response.dart';
import 'package:dms_app/global.dart';
import 'package:dms_app/modules/login/model.dart';
import 'package:dms_app/modules/order_list/order_data_model.dart';


class OrderListController extends GetxController  {
  OrderListController();
  late ApiProvider api;
  var activeOrdersData = OrdersData().obs;
  var filteredOrdersData = OrdersData().obs;
  var user = LoginData();
  
  final isLoading = true.obs;
  final isPaginationLoading = false.obs;
  bool isTutorialTriggered = false;
  final searchText = "".obs;
  final selectedStatus = "ALL".obs;
  var par = 0.obs;


  @override
  void onInit() {
    par.value = Get.arguments ?? 0;
    api = Get.find<ApiProvider>();
    user = AppStorage.getUser() ?? LoginData();
    fetchOrders();
    super.onInit();
  }

  


  Future<void> fetchOrders() async {

    try {

      var model = {
        apiKeys.email: user.userData?.emailId.toString(),
        apiKeys.par: par.value,
      };

      var response = await api.postRequest(apiEndPoints.DMS+apiEndPoints.activeOrders, {},  model);

      var result = BaseApiResponse.fromJson(response);
      var newData = OrdersData.fromJson(result.data);
      activeOrdersData.value = newData;
      filterOrders(searchText.value);

    } catch (e) {

      //utils.errorDialog("something went wrong please try again");

    }

    isLoading.value = false;
  }

    void filterOrders(String query) {

    List<Orders> allOrders = activeOrdersData.value.orders ?? [];

    List<Orders> filtered = allOrders;

    if (selectedStatus.value != "ALL") {
      filtered = filtered
          .where((order) =>
              (order.dELIVERYSTATUS ?? "").toUpperCase() ==
              selectedStatus.value.toUpperCase())
          .toList();
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();

      filtered = filtered.where((order) {
        final awb = (order.aWBNUMBER ?? "").toLowerCase();
        final name = (order.cONSIGNEE ?? "").toLowerCase();

        return awb.contains(q) || name.startsWith(q);
      }).toList();
    }

    filteredOrdersData.value = OrdersData(orders: filtered);
  }
}
