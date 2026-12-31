import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/core/network/base_api_provider.dart';
import 'package:dms_app/core/realtimeDb/realtime_db_provider.dart';
import 'package:dms_app/modules/login/splash_screen.dart';
import 'package:dms_app/modules/pickup/pickup_api.dart';
import 'package:dms_app/modules/pickup/pickup_service.dart';
import 'package:dms_app/modules/pickup/pickup_storage.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:upgrader/upgrader.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  await Get.putAsync<ApiProvider>(() async {
    final api = ApiProvider();
    await api.init();
    return api;
  });

  // Kept for the app's whole life: it sends saved pickup scans when the signal is back
  Get.put<PickupService>(PickupService(PickupApi(Get.find<ApiProvider>()), PickupStorage()), permanent: true);

  await Firebase.initializeApp();

  await Get.putAsync<RealtimeDbProvider>(() async {
    final db = RealtimeDbProvider();
    await db.init();
    return db;
  });

  // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Get.put(FirebaseMessagingController(), permanent: true);

  // FlutterError.onError = (errorDetails) {
  //   FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  // };

  // PlatformDispatcher.instance.onError = (error, stack) {
  //   FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  //   return true;
  // };

  

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await dotenv.load();
  runApp(const DMSApp());
}

class DMSApp extends StatefulWidget {
  const DMSApp({super.key});

  @override
  State<DMSApp> createState() => _DMSAppState();
}

class _DMSAppState extends State<DMSApp> {
  @override
  void initState() {
    super.initState();
    ShowcaseView.register(
      onStart: (index, key) {
        debugPrint('[Showcase] started index: $index');
      },
      onComplete: (index, key) {
        debugPrint('[Showcase] completed index: $index');
      },
      onDismiss: (key) {
        debugPrint('[Showcase] dismissed');
      },
      blurValue: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return ShowCaseWidget(
          builder: (context) => GetMaterialApp(
            title: 'SHT_DMS',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.secondColor,
                primary: AppColors.main500,
              ),
              textTheme: GoogleFonts.poppinsTextTheme(),
            ),
            getPages: AppPages.routes,
            home: UpgradeAlert(child: const SplashScreen()),
          ),
        );
      },
    );
  }
}
