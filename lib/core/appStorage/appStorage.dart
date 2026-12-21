import 'package:get_storage/get_storage.dart';
import 'package:dms_app/modules/login/model.dart';


class AppStorage {
  static final _box = GetStorage();
  static const _userKey = "logged_in_user";
  static const _selectedLocationKey = "selected_location";
  static const _dashboardTutorialKey = "dashboard_tutorial_shown";
  static const _orderListTutorialKey = "order_list_tutorial_shown";
  static const _clientCodeKey = "client_code";
  static const _baseUrlKey = "client_base_url";

  static void saveUser(LoginData user) {
    _box.write(_userKey, user.toJson());
  }

  static LoginData? getUser() {
    final data = _box.read(_userKey);
    if (data == null) return null;
    return LoginData.fromJson(Map<String, dynamic>.from(data));
  }

  static String? get token => getUser()?.token ?? "";
  static int? get userId => getUser()?.userData?.userId != null ? int.tryParse(getUser()!.userData!.userId!) : null;
  // static String? get merchantCode => getUser()?.merchantCode;

  static void clearUser() {
    _box.remove(_userKey);
  }

  static void setSelectedLocation(String selectedlocation) {
    _box.write(_selectedLocationKey, selectedlocation);
  }
  static String? getSelectedLocation(){
    return _box.read(_selectedLocationKey) ?? "";
  }

  // Tutorial tracking methods
  static bool isDashboardTutorialShown() {
    return _box.read(_dashboardTutorialKey) ?? false;
  }

  static void setDashboardTutorialShown() {
    _box.write(_dashboardTutorialKey, true);
  }

  static bool isOrderListTutorialShown() {
    return _box.read(_orderListTutorialKey) ?? false;
  }

  static void setOrderListTutorialShown() {
    _box.write(_orderListTutorialKey, true);
  }

  static void resetAllTutorials() {
    _box.remove(_dashboardTutorialKey);
    _box.remove(_orderListTutorialKey);
  }

  static void saveClientConfig(String clientCode, String baseUrl) {
    _box.write(_clientCodeKey, clientCode);
    _box.write(_baseUrlKey, baseUrl);
  }

  static String? getClientCode() {
    return _box.read(_clientCodeKey);
  }

  static String? getBaseUrl() {
    return _box.read(_baseUrlKey);
  }

  static bool hasClientConfig() {
    final url = getBaseUrl();
    return url != null && url.isNotEmpty;
  }

  static void clearClientConfig() {
    _box.remove(_clientCodeKey);
    _box.remove(_baseUrlKey);
  }
}
