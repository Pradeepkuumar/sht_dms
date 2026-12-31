import 'dart:async';

import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/core/scanner/handheld_scanner.dart';
import 'package:dms_app/modules/order_detail/order_detail_controller.dart';
import 'package:dms_app/modules/order_list/order_data_model.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const _indigo = Color(0xFF4F46E5);
const _indigoDark = Color(0xFF3730A3);
const _indigoLight = Color(0xFFE0E7FF);
const _orange = Color(0xFFC2410C);
const _orangeText = Color(0xFF9A3412);
const _orangeBg = Color(0xFFFFF7ED);
const _orangeBorder = Color(0xFFFDBA74);
const _slate = Color(0xFF475569);
const _slateLight = Color(0xFF64748B);
const _border = Color(0xFFE2E8F0);

// ─────────────────────────────────────────────
//  Status pill + box row (shared)
// ─────────────────────────────────────────────

class BoxStatusPill extends StatelessWidget {
  final BoxItem box;
  const BoxStatusPill({super.key, required this.box});

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = box.isScanned
        ? ('Scanned', const Color(0xFF166534), const Color(0xFFDCFCE7))
        : box.isMissing
            ? ('Missing', _orangeText, const Color(0xFFFFEDD5))
            : ('Not scanned', _slate, const Color(0xFFF1F5F9));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (box.isScanned) ...[
            Icon(Icons.check_rounded, size: 12, color: fg),
            const SizedBox(width: 3),
          ],
          if (box.isMissing) ...[
            Icon(Icons.priority_high_rounded, size: 12, color: fg),
            const SizedBox(width: 2),
          ],
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
        ],
      ),
    );
  }
}

class _BoxRow extends StatelessWidget {
  final BoxItem box;
  final bool highlight;
  const _BoxRow({required this.box, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final missing = box.isMissing;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFFF0FDF4)
            : missing
                ? _orangeBg
                : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight ? const Color(0xFF22C55E) : (missing ? _orangeBorder : _border),
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(box.boxNo,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
          ),
          BoxStatusPill(box: box),
        ],
      ),
    );
  }
}

class _BoxProgress extends StatelessWidget {
  final int scanned;
  final int total;
  const _BoxProgress({required this.scanned, required this.total});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : scanned / total,
        minHeight: 6,
        backgroundColor: _indigoLight,
        valueColor: const AlwaysStoppedAnimation(_indigo),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Box Scan section (order detail, above OTP)
// ─────────────────────────────────────────────

class BoxScanSection extends StatelessWidget {
  final OrderDetailController controller;
  const BoxScanSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final boxes = controller.boxes;
      final scanned = controller.scannedBoxCount;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF6366F1), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 18, color: _indigoDark),
                const SizedBox(width: 8),
                const Text('Box Scan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.black)),
                const Spacer(),
                Text('$scanned / ${boxes.length} scanned',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _indigoDark)),
              ],
            ),
            const SizedBox(height: 10),
            _BoxProgress(scanned: scanned, total: boxes.length),
            const SizedBox(height: 12),
            for (final box in boxes) ...[
              _BoxRow(box: box),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: controller.openBoxScanner,
                icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.white, size: 20),
                label: const Text('Scan Boxes',
                    style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────
//  Scan screen
// ─────────────────────────────────────────────

class BoxScanView extends StatefulWidget {
  const BoxScanView({super.key});

  @override
  State<BoxScanView> createState() => _BoxScanViewState();
}

class _BoxScanViewState extends State<BoxScanView> {
  final controller = Get.find<OrderDetailController>();
  final scanner = MobileScannerController(
    formats: const [BarcodeFormat.code128, BarcodeFormat.qrCode],
  );
  late final StreamSubscription<String> _handheld;
  // handheld scans made while another box is being saved
  final List<String> _waitingCodes = [];
  String? _lastCode;
  DateTime _lastCodeAt = DateTime.fromMillisecondsSinceEpoch(0);
  String? _highlightBoxNo;
  // Sounds are loaded once when the screen opens and reused, so every scan beeps at once.
  // A pool lets beeps overlap when boxes are scanned quickly.
  AudioPool? _beepPool;
  AudioPool? _errorPool;

  @override
  void initState() {
    super.initState();
    _loadSounds();
    _handheld = HandheldScanner.codes.listen(_onHandheldCode);
  }

  Future<void> _loadSounds() async {
    // mixWithOthers: don't pause the rider's music; respectSilence false: play even in silent mode on iOS
    final audioContext = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
    try {
      _beepPool = await AudioPool.create(
        source: AssetSource('sounds/beep.wav'),
        maxPlayers: 4,
        audioContext: audioContext,
      );
      _errorPool = await AudioPool.create(
        source: AssetSource('sounds/error.wav'),
        maxPlayers: 2,
        audioContext: audioContext,
      );
    } catch (e) {
      debugPrint('Scan sound load error: $e');
    }
  }

  @override
  void dispose() {
    _handheld.cancel();
    scanner.dispose();
    _beepPool?.dispose();
    _errorPool?.dispose();
    super.dispose();
  }

  void _play(AudioPool? pool) {
    if (pool == null) {
      // sounds not loaded (yet): fall back to the system click
      SystemSound.play(SystemSoundType.click);
      return;
    }
    pool.start().catchError((Object e) {
      debugPrint('Scan sound error: $e');
      return () async {};
    });
  }

  void _beep() {
    HapticFeedback.mediumImpact();
    _play(_beepPool);
  }

  void _onDetect(BarcodeCapture capture) {
    // a box is still being saved: skip, and don't block the same code from being read again
    if (controller.isBoxRequestBusy) return;
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue?.trim() ?? '';
      if (code.isEmpty) continue;
      // the camera reports the same label many times a second: handle it once every 1.2 s
      final now = DateTime.now();
      if (code == _lastCode && now.difference(_lastCodeAt) < const Duration(milliseconds: 1200)) {
        continue;
      }
      _lastCode = code;
      _lastCodeAt = now;
      _beep();
      _handleCode(code);
      break;
    }
  }

  /// The handheld beeps by itself and reads a label only once per press,
  /// so a code must wait for its turn instead of being skipped.
  void _onHandheldCode(String code) {
    final isOnTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (!isOnTop) return;
    _waitingCodes.add(code);
    _handleNextWaitingCode();
  }

  void _handleNextWaitingCode() {
    if (_waitingCodes.isEmpty || controller.isBoxRequestBusy) return;
    _handleCode(_waitingCodes.removeAt(0));
  }

  Future<void> _handleCode(String code) async {
    if (code.trim().isEmpty || controller.isBoxRequestBusy) return;
    await controller.onBoxCode(code);
    if (!mounted) return;
    if (controller.boxScanMessageOk.value) {
      setState(() => _highlightBoxNo = code.trim().toUpperCase());
    } else {
      // not in this order, or the save failed
      HapticFeedback.heavyImpact();
      _play(_errorPool);
    }
    _handleNextWaitingCode();
  }

  void _onAdd() {
    FocusScope.of(context).unfocus();
    final code = controller.manualBoxNo.text;
    if (code.trim().isEmpty || controller.isBoxRequestBusy) return;
    _beep(); // Add counts as a scan too
    _handleCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final cameraHeight = MediaQuery.of(context).size.height * 0.34;
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Column(
        children: [
          SizedBox(
            height: cameraHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: scanner,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Camera not available.\nType the box number below.',
                          textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 260,
                    height: 130,
                    margin: const EdgeInsets.only(top: 30),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 2.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 26,
                  child: Text('Point the camera at the barcode on the box',
                      textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 12)),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RoundIconButton(icon: Icons.close_rounded, tooltip: 'Close', onTap: () => Get.back()),
                        const SizedBox(width: 10),
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text('Scan Boxes',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                        const Spacer(),
                        _RoundIconButton(icon: Icons.flash_on_rounded, tooltip: 'Torch', onTap: scanner.toggleTorch),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Expanded(child: Obx(() => _sheetList())),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.mainColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Done',
                              style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetList() {
    final boxes = controller.boxes;
    final scanned = controller.scannedBoxCount;
    final message = controller.boxScanMessage.value;
    final ok = controller.boxScanMessageOk.value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      children: [
        if (message.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ok ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(ok ? Icons.check_rounded : Icons.error_outline_rounded,
                    size: 18, color: ok ? const Color(0xFF166534) : const Color(0xFFB91C1C)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(message,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ok ? const Color(0xFF166534) : const Color(0xFFB91C1C))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: Text('AWB ${controller.order.value.aWBNUMBER ?? ''}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
            ),
            Text('$scanned / ${boxes.length} scanned',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _indigoDark)),
          ],
        ),
        const SizedBox(height: 10),
        _BoxProgress(scanned: scanned, total: boxes.length),
        const SizedBox(height: 14),
        const Text('OR TYPE BOX NO.',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: _slateLight)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: TextField(
                  controller: controller.manualBoxNo,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onAdd(),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'e.g. ${boxes.isNotEmpty ? boxes.first.boxNo : 'Box number'}',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _indigo, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: _onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _indigo,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Add',
                    style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final box in boxes) ...[
          _BoxRow(box: box, highlight: box.isScanned && box.boxNo.toUpperCase() == _highlightBoxNo),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _RoundIconButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onTap,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Deliver tapped with boxes not scanned
// ─────────────────────────────────────────────

/// Pops 'proceed' (mark these missing and deliver), 'scan' (open scanner) or null.
class BoxesNotScannedSheet extends StatelessWidget {
  final List<BoxItem> pending;
  final int scannedCount;
  final int totalCount;

  const BoxesNotScannedSheet({
    super.key,
    required this.pending,
    required this.scannedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final n = pending.length;
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.85),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.grey300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 56, height: 56,
                        decoration: const BoxDecoration(color: Color(0xFFFFEDD5), shape: BoxShape.circle),
                        child: const Icon(Icons.warning_amber_rounded, color: _orange, size: 28),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('$n ${n == 1 ? 'box' : 'boxes'} not scanned',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black)),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        text: '$scannedCount of $totalCount boxes scanned. If you proceed, '
                            '${n == 1 ? 'this box' : 'these $n boxes'} will be marked ',
                        children: const [
                          TextSpan(text: 'Missing', style: TextStyle(fontWeight: FontWeight.w700, color: _orangeText)),
                          TextSpan(text: '.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, height: 1.45, color: _slate),
                    ),
                    const SizedBox(height: 18),
                    const Text('WILL BE MARKED MISSING',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: _slateLight)),
                    const SizedBox(height: 8),
                    for (final box in pending) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: _orangeBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _orangeBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(box.boxNo,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.black)),
                            ),
                            BoxStatusPill(box: box),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: () => Get.back(result: 'proceed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Yes, proceed',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => Get.back(result: 'scan'),
                icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.mainColor, size: 20),
                label: const Text('Scan remaining boxes',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.mainColor)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.mainColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
