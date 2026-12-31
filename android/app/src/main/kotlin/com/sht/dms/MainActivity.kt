package com.sht.dms

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/**
 * Bridges the handheld scanner to Flutter:
 * EventChannel "dms/scanner/events" streams every scanned string.
 */
class MainActivity : FlutterActivity() {

    private var scanSink: EventChannel.EventSink? = null
    private lateinit var scanner: HardwareScanner

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        scanner = HardwareScanner(this) { value -> scanSink?.success(value) }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "dms/scanner/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    scanSink = events
                }

                override fun onCancel(arguments: Any?) {
                    scanSink = null
                }
            }
        )
    }

    override fun onResume() {
        super.onResume()
        if (::scanner.isInitialized) scanner.start()
    }

    override fun onPause() {
        if (::scanner.isInitialized) scanner.stop()
        super.onPause()
    }

    override fun onDestroy() {
        if (::scanner.isInitialized) scanner.dispose()
        super.onDestroy()
    }
}
