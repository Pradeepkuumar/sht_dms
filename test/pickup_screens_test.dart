import 'dart:async';

import 'package:dms_app/core/scanner/handheld_scanner.dart';
import 'package:dms_app/modules/pickup/pickup_service.dart';
import 'package:dms_app/modules/pickup/pickup_storage.dart';
import 'package:dms_app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fake_pickup_api.dart';

class _Storage implements PickupStorage {
  String? saved;
  @override
  String? get riderKey => 'rider';
  @override
  String? read(String key) => saved;
  @override
  Future<void> write(String key, String value) async => saved = value;
}

void main() {
  // the camera and sounds have no plugin here; the screen must still work by typing
  for (final size in const [Size(360, 640), Size(412, 915)]) {
    testWidgets('list, pickup, scan, check and result on $size',
        (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = PickupService(FakePickupApi(), _Storage());
      Get.put(service);
      Future<void> wait() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => GetMaterialApp(
          initialRoute: Routes.PICKUP_LIST,
          getPages: AppPages.routes,
        ),
      ));
      await wait();
      expect(find.text('2 warehouses to visit'), findsOneWidget);

      await tester.tap(find.text('Okhla Warehouse'));
      await wait();
      expect(find.text('4 orders expected'), findsOneWidget);
      await tester.tap(find.text('I have arrived'));
      await wait();
      expect(find.textContaining('Arrived '), findsOneWidget);

      for (final code in ['LEG00001234-01', 'LEG00001250']) {
        await tester.tap(find.text('Scan with camera'));
        await wait();
        await tester.enterText(find.byType(TextField), code);
        await tester.tap(find.text('Done'));
        await wait();
      }
      expect(find.text('LEG00001250 scanned'), findsOneWidget);

      await tester.tap(find.text('Finish pickup'));
      await wait();
      expect(find.text('1 order ready to take, 1 box'), findsOneWidget);
      expect(find.textContaining('Missing: box 02, 03, 04'), findsOneWidget);
      await tester.tap(find.text('Finish'));
      await wait();
      expect(find.text('Pickup finished'), findsOneWidget);

      await tester.tap(find.text('Back to pickups'));
      await wait();
      expect(find.text('1 warehouse to visit'), findsOneWidget);

      // nothing collected: Finish works only after a reason
      await tester.tap(find.text('Saket Store'));
      await wait();
      await tester.tap(find.text('Finish pickup'));
      await wait();
      await tester.tap(find.text('Finish'));
      await wait();
      expect(find.text('Pickup finished'), findsNothing);
      await tester.scrollUntilVisible(find.text('PARCELS NOT READY'), 100,
          scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('PARCELS NOT READY'));
      await tester.pump();
      await tester.tap(find.text('Finish'));
      await wait();
      expect(find.text('Pickup finished'), findsOneWidget);
      await tester.tap(find.text('Back to pickups'));
      await wait();
      expect(find.text('No pickups'), findsOneWidget);
      await Get.delete<PickupService>(force: true);
    });
  }

  testWidgets('quickly opening another pickup shows the right one',
      (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Get.put(PickupService(FakePickupApi(), _Storage()));
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => GetMaterialApp(
        initialRoute: Routes.PICKUP_LIST,
        getPages: AppPages.routes,
      ),
    ));
    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await wait();
    await tester.tap(find.text('Okhla Warehouse'));
    await wait();
    expect(find.text('LEG00001234'), findsOneWidget);

    // the first pickup is still sliding out when the second one opens
    Get.back();
    await tester.pump(const Duration(milliseconds: 50));
    Get.toNamed(Routes.PICKUP_DETAIL, arguments: '90031-90413');
    await wait();
    expect(find.text('LEG00001402'), findsOneWidget);
    expect(find.text('LEG00001234'), findsNothing);

    // the same pickup again, just as quickly
    Get.back();
    await tester.pump(const Duration(milliseconds: 50));
    Get.toNamed(Routes.PICKUP_DETAIL, arguments: '90031-90413');
    await wait();
    expect(find.text('LEG00001402'), findsOneWidget);

    // its controller still works after the first one was removed
    await tester.tap(find.text('Scan with camera'));
    await wait();
    await tester.enterText(find.byType(TextField), 'LEG00001402');
    await tester.tap(find.text('Done'));
    await wait();
    expect(find.text('LEG00001402 scanned'), findsOneWidget);
    await Get.delete<PickupService>(force: true);
  });

  testWidgets(
      'the handheld, the camera and typing all count on the pickup screen',
      (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    final handheld = StreamController<String>.broadcast();
    final realCodes = HandheldScanner.codes;
    HandheldScanner.codes = handheld.stream;
    addTearDown(() => HandheldScanner.codes = realCodes);
    Get.reset();
    Get.put(PickupService(FakePickupApi(), _Storage()));
    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => GetMaterialApp(
        initialRoute: Routes.PICKUP_LIST,
        getPages: AppPages.routes,
      ),
    ));
    await wait();
    await tester.tap(find.text('Okhla Warehouse'));
    await wait();

    handheld.add('LEG00001234-01');
    await wait();
    expect(find.text('Finish pickup'), findsOneWidget);
    expect(find.text('LEG00001234: 1 of 4 scanned'), findsOneWidget);

    handheld.add('LEG00001250');
    await wait();
    expect(find.text('Finish pickup'), findsOneWidget);
    expect(find.text('LEG00001250 scanned'), findsOneWidget);

    // no typing on the pickup screen itself
    expect(find.byType(TextField), findsNothing);

    // the camera opens only from its button, and a typed code counts
    await tester.tap(find.text('Scan with camera'));
    await wait();
    expect(find.text('Barcode damaged? Type it instead'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LEG00001234-02');
    await tester.tap(find.text('Done'));
    await wait();
    expect(find.text('Finish pickup'), findsOneWidget);
    expect(find.text('LEG00001234: 2 of 4 scanned'), findsOneWidget);

    // the handheld button also works while the camera is open
    await tester.tap(find.text('Scan with camera'));
    await wait();
    handheld.add('LEG00001234-03');
    await wait();
    expect(find.text('Finish pickup'), findsOneWidget);
    expect(find.text('LEG00001234: 3 of 4 scanned'), findsOneWidget);

    // no other screen was opened: one back goes to the list
    Get.back();
    await wait();
    expect(find.text('2 warehouses to visit'), findsOneWidget);
  });
}
