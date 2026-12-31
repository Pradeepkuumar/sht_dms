import 'dart:async';

import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/core/scanner/handheld_scanner.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'pickup_widgets.dart';

const _green = Color(0xFF5FD27A);
const _cameraOffColor = Color(0xFF11151B);

/// Full-screen camera, same as in the WMS app. Reads one code, or the rider
/// types it, and closes with `Get.back(result: code)`.
class PickupCameraView extends StatefulWidget {
  const PickupCameraView({super.key});

  @override
  State<PickupCameraView> createState() => _PickupCameraViewState();
}

class _PickupCameraViewState extends State<PickupCameraView> {
  final scanner = MobileScannerController(
    formats: const [BarcodeFormat.code128, BarcodeFormat.qrCode],
  );
  final typedCode = TextEditingController();
  late final StreamSubscription<String> _handheld;

  /// Set once, when the camera has read a code.
  String? _foundCode;

  @override
  void initState() {
    super.initState();
    // the handheld button still works while the camera is open
    _handheld = HandheldScanner.codes.listen(_closeWith);
  }

  @override
  void dispose() {
    _handheld.cancel();
    typedCode.dispose();
    scanner.dispose();
    super.dispose();
  }

  /// Shows the code for a moment, then goes back with it.
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_foundCode != null || capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue?.trim() ?? '';
    if (code.isEmpty) return;

    setState(() => _foundCode = code);
    await Future.delayed(const Duration(milliseconds: 400));
    _closeWith(code);
  }

  void _useTypedCode() => _closeWith(typedCode.text);

  void _closeWith(String text) {
    final code = text.trim();
    if (code.isEmpty || !mounted) return;
    // already closing: a second back would close the pickup too
    final isOnTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (isOnTop) Get.back(result: code);
  }

  // ─────────────────────────────────────────────
  //  Screen
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            Expanded(
              child: ValueListenableBuilder<MobileScannerState>(
                valueListenable: scanner,
                builder: (context, state, _) => _buildCamera(state),
              ),
            ),
            _buildTypePanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildCamera(MobileScannerState state) {
    final hasError = state.error != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: scanner,
          onDetect: _onDetect,
          errorBuilder: (context, error) => _buildCameraError(error),
        ),
        if (!hasError) _buildFrame(),
        _buildTopBar(state),
        if (!hasError)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Center(child: _buildResult()),
          ),
      ],
    );
  }

  Widget _buildFrame() {
    final isFound = _foundCode != null;
    return Center(
      child: Container(
        width: 260.capW(),
        height: 180.capH(),
        decoration: BoxDecoration(
          border: Border.all(color: isFound ? _green : Colors.white, width: 3),
          borderRadius: BorderRadius.circular(18.capR()),
        ),
      ),
    );
  }

  Widget _buildTopBar(MobileScannerState state) {
    final isFlashOn = state.torchState == TorchState.on;
    final hasFlash =
        state.error == null && state.torchState != TorchState.unavailable;

    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              _buildRoundButton(Icons.close_rounded, 'Close', () => Get.back()),
              Expanded(
                child: Text(
                  'Scan barcode',
                  textAlign: TextAlign.center,
                  style: pickupTextStyle(
                    16,
                    weight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              if (hasFlash)
                _buildRoundButton(
                  isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  isFlashOn ? 'Flash off' : 'Flash on',
                  scanner.toggleTorch,
                )
              else
                const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoundButton(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(backgroundColor: Colors.black54),
      icon: Icon(icon, color: Colors.white, size: 20),
    );
  }

  /// The hint, or the code once it is read.
  Widget _buildResult() {
    final code = _foundCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: code == null ? Colors.black54 : AppColors.green50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        code == null ? 'Fit the code inside the frame' : '✓ $code',
        style: pickupTextStyle(
          13,
          weight: FontWeight.w600,
          color: code == null ? Colors.white : AppColors.green900,
        ),
      ),
    );
  }

  Widget _buildCameraError(MobileScannerException error) {
    final isBlocked =
        error.errorCode == MobileScannerErrorCode.permissionDenied;
    return Container(
      color: _cameraOffColor,
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(30, 60, 30, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isBlocked ? 'Camera access is off' : 'Camera not available',
            style: pickupTextStyle(
              16,
              weight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'You can type the number below.',
            textAlign: TextAlign.center,
            style: pickupTextStyle(13, color: Colors.white70),
          ),
          if (isBlocked)
            TextButton(
              onPressed: openAppSettings,
              child: Text(
                'Open Settings',
                style: pickupTextStyle(
                  14,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypePanel() {
    return Container(
      padding: EdgeInsets.all(16.capR()),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Barcode damaged? Type it instead',
              style: pickupTextStyle(13, color: pickupGrey),
            ),
            SizedBox(height: 10.capH()),
            Row(
              children: [
                Expanded(child: _buildTypeField()),
                SizedBox(width: 8.capW()),
                SizedBox(
                  width: 72.capW(),
                  child: PickupButton(
                    label: 'Done',
                    onTap: _useTypedCode,
                    color: pickupPurple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeField() {
    return TextField(
      controller: typedCode,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      onEditingComplete: _useTypedCode,
      style: pickupTextStyle(13),
      decoration: InputDecoration(
        hintText: 'Type the number',
        hintStyle: pickupTextStyle(13, color: pickupGrey),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12.capW(),
          vertical: 13.capH(),
        ),
        enabledBorder: _buildBorder(AppColors.grey400, 1),
        focusedBorder: _buildBorder(pickupPurple, 1.5),
      ),
    );
  }

  OutlineInputBorder _buildBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.capR()),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
