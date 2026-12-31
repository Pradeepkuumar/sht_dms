package com.sht.dms

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.device.ScanDevice
import android.device.scanner.configuration.PropertyID
import android.os.Build
import android.util.Log
import com.honeywell.aidc.AidcManager
import com.honeywell.aidc.BarcodeFailureEvent
import com.honeywell.aidc.BarcodeReadEvent
import com.honeywell.aidc.BarcodeReader
import com.nlscan.android.scan.ScanManager
import com.nlscan.android.scan.ScanSettings
import java.nio.charset.StandardCharsets

/**
 * Handheld scanner support, same as in the WMS app.
 * The scanner is picked by Build.BRAND; on a normal phone nothing is started.
 * Every decoded barcode is handed to [onScan] as a plain string.
 */
class HardwareScanner(private val activity: Activity, private val onScan: (String) -> Unit) {

    private enum class Brand { NEWLAND, CARIBE, HONEYWELL, UROVO, NONE }

    private val brand: Brand = when (Build.BRAND) {
        "Newland" -> Brand.NEWLAND
        "alps" -> Brand.CARIBE
        "Honeywell" -> Brand.HONEYWELL
        "UROVO", "Urovo" -> Brand.UROVO
        else -> Brand.NONE
    }

    private var receiverRegistered = false
    private var urovoManager: android.device.ScanManager? = null
    private var aidcManager: AidcManager? = null
    private var barcodeReader: BarcodeReader? = null

    /** Called from Activity.onResume. */
    fun start() {
        try {
            when (brand) {
                Brand.NEWLAND -> startNewland()
                Brand.CARIBE -> startCaribe()
                Brand.HONEYWELL -> startHoneywell()
                Brand.UROVO -> startUrovo()
                Brand.NONE -> Unit
            }
        } catch (e: Throwable) {
            Log.e(TAG, "Scanner start failed", e)
        }
    }

    /** Called from Activity.onPause. */
    fun stop() {
        try {
            if (brand == Brand.UROVO) urovoManager?.stopDecode()
            barcodeReader?.release()
            unregister()
        } catch (e: Throwable) {
            Log.e(TAG, "Scanner stop failed", e)
        }
    }

    /** Called from Activity.onDestroy. */
    fun dispose() {
        barcodeReader?.removeBarcodeListener(honeywellListener)
        barcodeReader?.close()
        barcodeReader = null
        aidcManager?.close()
        aidcManager = null
    }

    // ---------------- Newland ----------------
    private fun startNewland() {
        val manager = ScanManager.getInstance()
        manager.setOutpuMode(ScanSettings.Global.VALUE_OUT_PUT_MODE_BROADCAST)
        manager.enableBeep()
        register(NEWLAND_ACTION)
    }

    // ---------------- Caribe (alps) ----------------
    private fun startCaribe() {
        val device = ScanDevice()
        device.openScan()
        device.outScanMode = 0
        register(CARIBE_ACTION)
    }

    // ---------------- Urovo ----------------
    private fun startUrovo() {
        val manager = urovoManager ?: android.device.ScanManager().also { urovoManager = it }
        if (!manager.scannerState && !manager.openScanner()) {
            Log.w(TAG, "Urovo scanner cannot be turned on")
            return
        }
        // Intent output, keyboard wedge off, beep + vibrate on.
        manager.switchOutputMode(0)
        manager.setParameterInts(
            intArrayOf(
                PropertyID.WEDGE_KEYBOARD_ENABLE,
                PropertyID.WEDGE_KEYBOARD_TYPE,
                PropertyID.GOOD_READ_BEEP_ENABLE,
                PropertyID.GOOD_READ_VIBRATE_ENABLE
            ),
            intArrayOf(0, 1, 1, 1)
        )
        manager.setParameterInts(
            intArrayOf(
                PropertyID.CODE128_ENABLE,
                PropertyID.CODE128_GS1_ENABLE,
                PropertyID.QRCODE_ENABLE,
                PropertyID.DATAMATRIX_ENABLE,
                PropertyID.EAN13_ENABLE,
                PropertyID.UPCA_ENABLE
            ),
            intArrayOf(1, 1, 1, 1, 1, 1)
        )
        register(android.device.ScanManager.ACTION_DECODE)
    }

    // ---------------- Honeywell ----------------
    private val honeywellListener = object : BarcodeReader.BarcodeListener {
        override fun onBarcodeEvent(event: BarcodeReadEvent?) {
            val data = event?.barcodeData ?: return
            activity.runOnUiThread { onScan(data) }
        }

        override fun onFailureEvent(event: BarcodeFailureEvent?) = Unit
    }

    private fun startHoneywell() {
        val reader = barcodeReader
        if (reader != null) {
            reader.claim()
            return
        }
        AidcManager.create(activity) { manager ->
            aidcManager = manager
            try {
                val newReader = manager.createBarcodeReader()
                barcodeReader = newReader
                newReader.claim()
                newReader.addBarcodeListener(honeywellListener)
                newReader.setProperty(
                    BarcodeReader.PROPERTY_TRIGGER_CONTROL_MODE,
                    BarcodeReader.TRIGGER_CONTROL_MODE_AUTO_CONTROL
                )
                newReader.setProperties(
                    mapOf<String, Any>(
                        BarcodeReader.PROPERTY_CODE_128_ENABLED to true,
                        BarcodeReader.PROPERTY_GS1_128_ENABLED to true,
                        BarcodeReader.PROPERTY_QR_CODE_ENABLED to true,
                        BarcodeReader.PROPERTY_CODE_39_ENABLED to true,
                        BarcodeReader.PROPERTY_DATAMATRIX_ENABLED to true,
                        BarcodeReader.PROPERTY_UPC_A_ENABLE to true,
                        BarcodeReader.PROPERTY_EAN_13_FIVE_CHAR_ADDENDA_ENABLED to true,
                        BarcodeReader.PROPERTY_UPC_A_TRANSLATE_EAN13 to true,
                        BarcodeReader.PROPERTY_EAN_13_CHECK_DIGIT_TRANSMIT_ENABLED to true,
                        BarcodeReader.PROPERTY_AZTEC_ENABLED to true,
                        BarcodeReader.PROPERTY_CODABAR_ENABLED to true,
                        BarcodeReader.PROPERTY_INTERLEAVED_25_ENABLED to true,
                        BarcodeReader.PROPERTY_PDF_417_ENABLED to true,
                        BarcodeReader.PROPERTY_CODE_39_MAXIMUM_LENGTH to 25,
                        BarcodeReader.PROPERTY_CENTER_DECODE to true,
                        BarcodeReader.PROPERTY_NOTIFICATION_BAD_READ_ENABLED to true,
                        BarcodeReader.PROPERTY_DECODER_TIMEOUT to 400
                    )
                )
            } catch (e: Throwable) {
                Log.e(TAG, "Honeywell scanner setup failed", e)
            }
        }
    }

    // ---------------- Broadcast receiver (Newland, Caribe, Urovo) ----------------
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val value = when (intent.action) {
                NEWLAND_ACTION -> intent.getStringExtra("SCAN_BARCODE1")
                CARIBE_ACTION -> intent.getByteArrayExtra("barocode")?.toString(StandardCharsets.UTF_8)
                android.device.ScanManager.ACTION_DECODE -> readUrovo(intent)
                else -> null
            }
            if (!value.isNullOrEmpty()) onScan(value)
        }
    }

    private fun readUrovo(intent: Intent): String? {
        val bytes = intent.getByteArrayExtra(android.device.ScanManager.DECODE_DATA_TAG)
        if (bytes != null) {
            val length = intent.getIntExtra(android.device.ScanManager.BARCODE_LENGTH_TAG, bytes.size)
            return String(bytes, 0, length.coerceIn(0, bytes.size))
        }
        return intent.getStringExtra(android.device.ScanManager.BARCODE_STRING_TAG)
    }

    private fun register(action: String) {
        if (receiverRegistered) return
        val filter = IntentFilter(action)
        // Scanner services broadcast from another app, so the receiver must be exported.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            activity.registerReceiver(receiver, filter)
        }
        receiverRegistered = true
    }

    private fun unregister() {
        if (!receiverRegistered) return
        activity.unregisterReceiver(receiver)
        receiverRegistered = false
    }

    companion object {
        private const val TAG = "HardwareScanner"
        private const val NEWLAND_ACTION = "nlscan.action.SCANNER_RESULT"
        private const val CARIBE_ACTION = "scan.rcv.message"
    }
}
