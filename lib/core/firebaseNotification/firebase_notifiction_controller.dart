/*
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../app_pages/app_pages.dart';
import '../global/global.dart';
import 'package:connectivity_plus/connectivity_plus.dart';


class FirebaseMessagingController extends GetxController {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  var fcm_token = "".obs;
  bool isInitialized = false;
  List<ConnectivityResult>? connectivityResult;

  @override
  void onInit() {
    super.onInit();
    if (!isInitialized) {
      isInitialized = true;
      _initializeFirebaseMessaging();
      initializeLocalNotifications();
    }
  }



  String? extractPreBookingNo(String input) {
    try {



      return null;
    } catch (e) {
      print('Error extracting prebooking number: $e');
      return null;
    }
  }


  Future<void> _initializeFirebaseMessaging() async {
    try {

      NotificationSettings settings = await _firebaseMessaging.requestPermission(
          alert: false,
          badge: true,
          sound: true,
          provisional: false,
          criticalAlert: true
      );



      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Foreground message received: ${message.messageId}');
        _handleNotification(message);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('App opened from notification: ${message.messageId}');
        final title = message.notification?.title ?? message.data['title'] ?? 'Notification';
        final body = message.notification?.body ?? message.data['body'] ?? '';
        print(body);
        final String? taskId ;
        taskId = body
            .replaceAll('{', '')
            .replaceAll('}', '')
            .split(':')[1]
            .trim();
        if (taskId != null) {
          Get.toNamed(Routes.taskDetailsPage,arguments: taskId);

        }
      });
      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          print('🚀 App launched from terminated state via notification');

          final String? taskId ;
          if(GetPlatform.isIOS){
            final iosBody = message.data ?? "";
            taskId = message.data['taskId'];
          }else{
            final body = message.notification?.body ?? "";
            taskId = body
                .replaceAll('{', '')
                .replaceAll('}', '')
                .split(':')[1]
                .trim();
            // final Map<String, dynamic> data = jsonDecode(body);();
            // taskId = data['taskId'];
          }
          print(">>"+taskId.toString());
          if (taskId != null) {
           //globalBookingNo.value = bookingNo;
         //   WidgetsBinding.instance.addPostFrameCallback((_) {
             // Future.delayed(Duration(seconds: 2));
              Get.toNamed(
                Routes.taskDetailsPage,
                arguments: taskId,
              );
           // });
          }
        }
      });
      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: true,
        sound: true,
      );

      await getFCMTokenWithRetry();

    } catch (e) {
      print('Error initializing Firebase Messaging: $e');
    }
  }

  isNetworkAvailable() async {
    connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult;
  }

  Future<void> getFCMTokenWithRetry() async {
    try {
      await isNetworkAvailable();
      if (connectivityResult?[0].name == "none") {
        utils.infoDialog("No Internet available \n enable mobile data or connect to wifi",() async{
          Get.back();
          await isNetworkAvailable();
          await getFCMTokenWithRetry();
        });
        return;
      }
      if (Platform.isIOS) {

        String? apnsToken = await _firebaseMessaging.getAPNSToken();

        if (apnsToken == null) {
          print('APNS token not available yet, waiting...');

          await Future.delayed(Duration(seconds: 2));
          await getFCMTokenWithRetry();
          return;
        }

        print('APNS token available: $apnsToken');
      }

      fcm_token.value = await _firebaseMessaging.getToken() ?? "";
      if (fcm_token.value != "") {
        box.write(apiKeys.fcmToken, fcm_token.value);

        print('FCM Token: $fcm_token');
      } else {
        print('FCM token is null, retrying in 3 seconds...');
        await Future.delayed(Duration(seconds: 3));

        await getFCMTokenWithRetry();
      }
    } catch (e) {
      print('Error getting FCM token: $e');
      await Future.delayed(Duration(seconds: 3));

      await getFCMTokenWithRetry();
    }
  }

  void _handleNotification(RemoteMessage message) {
    String? title = message.notification?.title;
    String? body = message.notification?.body;
    Map<String, dynamic> data = message.data;

    _showNotification(
      title: title ?? 'New Notification',
      body: body ?? 'You have a new message',
      payload: data.isNotEmpty ? data.toString() : null,

    );
  }

  void initializeLocalNotifications() async {
    try {
      final initializationSettingsAndroid = AndroidInitializationSettings('ic_launcher');
      final initializationSettingsIOS = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        // onDidReceiveLocalNotification: (int id, String? title, String? body, String? payload) async {
        //   print('iOS notification received: $title - $body');
        // },
      );

      final initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          print("🔔 Notification tapped: ${response.payload}");
          _handleNotificationTap(response);
        },
        // onDidReceiveBackgroundNotificationResponse: (NotificationResponse response){
        //  _handleNotificationTap(response);
        // }
      );

      await _createNotificationChannel();
    } catch (e) {
      print('Error initializing local notifications: $e');
    }
  }

  Future<void> _createNotificationChannel() async {
    try {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'default_channel',
        'Default Notifications',
        description: 'Channel for all notifications',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(channel);
      }
    } catch (e) {
      print('Error creating notification channel: $e');
    }
  }

  Future<void> _showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'default_channel',
        'Default Notifications',
        channelDescription: 'Channel for all notifications',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        styleInformation: BigTextStyleInformation(body),
      );

      const DarwinNotificationDetails iOSPlatformChannelSpecifics = DarwinNotificationDetails(
        presentAlert: false,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        interruptionLevel: InterruptionLevel.critical,
      );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        platformChannelSpecifics,
        payload: payload,
      );
    } catch (e) {
      print('Error showing notification: $e');
    }
  }

  void _handleNotificationTap(NotificationResponse response) {
    print('Notification tapped with payload: ${response.payload}');
    if (response.payload == null) return;
    final payload = response.payload!;
    final String? taskId ;
   taskId = payload
        .replaceAll('{', '')
        .replaceAll('}', '')
        .split(':')[1]
        .trim();

    print(">>"+taskId);
    if (taskId.isNotEmpty) {
      //Future.delayed(const Duration(milliseconds: 300), () {
        Get.toNamed(
          Routes.taskDetailsPage,
          arguments: taskId,
        );
     // });

    }




  }


  Future<void> refreshFCMToken() async {
    await getFCMTokenWithRetry();
  }


  void listenForTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((String newToken) {
      fcm_token.value = newToken;
      box.write("fcm_token", newToken);
      print('FCM Token refreshed: $newToken');
    });
  }
}*/
