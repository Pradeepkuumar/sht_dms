import 'package:get/get.dart';
import 'package:dms_app/modules/login/splash_screen.dart';
import '../modules/client_code/client_code_binding.dart';
import '../modules/client_code/client_code_view.dart';
import '../modules/login/login_binding.dart';
import '../modules/login/login_view.dart';
import '../modules/dashboard/dashboard_binding.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/order_list/order_list_binding.dart';
import '../modules/order_list/order_list_view.dart';
import '../modules/pickup/pickup_list_binding.dart';
import '../modules/pickup/pickup_list_view.dart';
import '../modules/pickup/pickup_detail_view.dart';
import '../modules/order_detail/order_detail_binding.dart';
import '../modules/order_detail/order_detail_view.dart';

part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashScreen(),
      binding: null,
    ),
    GetPage(
      name: Routes.CLIENT_CODE,
      page: () => const ClientCodeView(),
      binding: ClientCodeBinding(),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.ORDER_LIST,
      page: () =>  OrderListView(),
      binding: OrderListBinding(),
    ),
    GetPage(
      name: Routes.PICKUP_LIST,
      page: () => const PickupListView(),
      binding: PickupListBinding(),
    ),
    GetPage(
      name: Routes.PICKUP_DETAIL,
      page: () => PickupDetailView(pickupKey: Get.arguments),
    ),
    GetPage(
      name: Routes.ORDER_DETAIL,
      page: () => const OrderDetailView(),
      binding: OrderDetailBinding(),
    ),
    
  ];
}
