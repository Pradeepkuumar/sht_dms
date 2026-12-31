import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/routes/app_pages.dart';
import 'package:dms_app/utils/responsive_extensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pickup_data_model.dart';
import 'pickup_service.dart';

// Widgets shared by the pickup screens.

const pickupBlack = Color(0xFF0F172A);
const pickupDarkGrey = Color(0xFF475569);
const pickupGrey = Color(0xFF64748B);
const pickupPurple = AppColors.purple700;

TextStyle pickupTextStyle(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color color = pickupBlack,
}) {
  return TextStyle(
    fontSize: size.capSp(),
    fontWeight: weight,
    color: color,
    height: 1.35,
  );
}

/// Closes every screen above the pickup list.
void backToPickupList() {
  Get.until((route) => route.settings.name == Routes.PICKUP_LIST);
}

// ─────────────────────────────────────────────
//  Screen layout
// ─────────────────────────────────────────────

class PickupScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> buttons;

  const PickupScaffold({
    super.key,
    required this.title,
    required this.body,
    this.buttons = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.mainColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          title,
          style: pickupTextStyle(
            15,
            weight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Obx(() => _buildOfflineStrip()),
                Expanded(child: body),
                if (buttons.isNotEmpty) _buildButtonBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineStrip() {
    final isOffline = Get.find<PickupService>().isOffline.value;
    if (!isOffline) return const SizedBox.shrink();
    return _buildStrip(
      'No signal. Scans are saved on this phone.',
      AppColors.amber100,
    );
  }

  Widget _buildStrip(String text, Color color) {
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(
        horizontal: 16.capW(),
        vertical: 7.capH(),
      ),
      child: Text(text, style: pickupTextStyle(12, color: AppColors.brown700)),
    );
  }

  Widget _buildButtonBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 11.capW(),
        vertical: 10.capH(),
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.grey200)),
      ),
      child: Row(
        children: [
          for (final button in buttons)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.capW()),
                child: button,
              ),
            ),
        ],
      ),
    );
  }
}

class PickupLoader extends StatelessWidget {
  const PickupLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 120.capH()),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.mainColor),
      ),
    );
  }
}

class PickupEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const PickupEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 20.capW(),
        vertical: 80.capH(),
      ),
      child: Column(
        children: [
          Icon(icon, size: 72.capR(), color: AppColors.grey400),
          SizedBox(height: 14.capH()),
          Text(
            title,
            textAlign: TextAlign.center,
            style: pickupTextStyle(17, weight: FontWeight.w600),
          ),
          SizedBox(height: 4.capH()),
          Text(
            text,
            textAlign: TextAlign.center,
            style: pickupTextStyle(13, color: pickupGrey),
          ),
        ],
      ),
    );
  }
}

/// Shown when the pickup was closed while the rider had it open.
class PickupClosedView extends StatelessWidget {
  const PickupClosedView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PickupScaffold(
      title: 'Pickup',
      body: SingleChildScrollView(
        child: PickupEmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'No longer on your list',
          text: 'See the message on the pickup list.',
        ),
      ),
      buttons: [
        PickupButton(label: 'Back to pickups', onTap: backToPickupList),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Buttons and texts
// ─────────────────────────────────────────────

class PickupButton extends StatelessWidget {
  final String label;

  /// null shows the button as disabled.
  final VoidCallback? onTap;
  final Color color;
  final bool isOutlined;

  const PickupButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.mainColor,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = Size.fromHeight(48.capH());
    const padding = EdgeInsets.symmetric(horizontal: 8);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10.capR()),
    );
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: TextStyle(fontSize: 14.capSp(), fontWeight: FontWeight.w600),
      ),
    );

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: const BorderSide(color: AppColors.grey400),
          minimumSize: size,
          padding: padding,
          shape: shape,
        ),
        child: text,
      );
    }
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: size,
        padding: padding,
        shape: shape,
      ),
      child: text,
    );
  }
}

class PickupSectionTitle extends StatelessWidget {
  final String text;

  const PickupSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 2.capH(), bottom: 8.capH()),
      child: Text(
        text,
        style: pickupTextStyle(12, weight: FontWeight.w700, color: pickupGrey),
      ),
    );
  }
}

/// A title with small text under it and something on the right.
class PickupHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const PickupHeading({
    super.key,
    required this.title,
    this.subtitle = '',
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: pickupTextStyle(14, weight: FontWeight.w700)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: pickupTextStyle(12, color: pickupGrey)),
            ],
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 8.capW()),
          trailing!,
        ],
      ],
    );
  }
}

class PickupInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const PickupInfoRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.capH()),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6.capR()),
            decoration: BoxDecoration(
              color: AppColors.purple50,
              borderRadius: BorderRadius.circular(7.capR()),
            ),
            child: Icon(icon, size: 15.capR(), color: pickupPurple),
          ),
          SizedBox(width: 10.capW()),
          Expanded(
            child: Text(
              text,
              style: pickupTextStyle(12, color: pickupDarkGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class PickupPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;

  const PickupPill.grey(this.label, {super.key})
      : color = pickupDarkGrey,
        background = const Color(0xFFEEF1F5);

  const PickupPill.purple(this.label, {super.key})
      : color = pickupPurple,
        background = AppColors.purple50;

  const PickupPill.green(this.label, {super.key})
      : color = AppColors.green800,
        background = AppColors.green50;

  const PickupPill.red(this.label, {super.key})
      : color = AppColors.red800,
        background = AppColors.red50;

  const PickupPill.waiting(this.label, {super.key})
      : color = AppColors.brown700,
        background = AppColors.amber100;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.capW(), vertical: 4.capH()),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.capR()),
      ),
      child: Text(
        label,
        style: pickupTextStyle(11, weight: FontWeight.w700, color: color),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Messages
// ─────────────────────────────────────────────

class PickupMessage extends StatelessWidget {
  final String text;
  final MessageType type;

  const PickupMessage({super.key, required this.text, required this.type});

  Color get _color {
    switch (type) {
      case MessageType.success:
        return AppColors.green900;
      case MessageType.info:
        return AppColors.purple900;
      case MessageType.error:
        return AppColors.red900;
    }
  }

  Color get _background {
    switch (type) {
      case MessageType.success:
        return AppColors.green50;
      case MessageType.info:
        return AppColors.purple50;
      case MessageType.error:
        return AppColors.red50;
    }
  }

  IconData get _icon {
    switch (type) {
      case MessageType.success:
        return Icons.check_rounded;
      case MessageType.info:
        return Icons.info_outline_rounded;
      case MessageType.error:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.capH()),
      padding: EdgeInsets.symmetric(horizontal: 12.capW(), vertical: 10.capH()),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(10.capR()),
      ),
      child: Row(
        children: [
          Icon(_icon, size: 18.capR(), color: _color),
          SizedBox(width: 8.capW()),
          Expanded(
            child: Text(
              text,
              style:
                  pickupTextStyle(13, weight: FontWeight.w600, color: _color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Important messages that stay until the rider taps OK.
class PickupNotices extends StatelessWidget {
  final List<String> notices;
  final VoidCallback onClear;

  const PickupNotices({
    super.key,
    required this.notices,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (notices.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final notice in notices)
          PickupMessage(text: notice, type: MessageType.info),
        TextButton(
          onPressed: onClear,
          child: Text(
            'OK, understood',
            style: pickupTextStyle(
              13,
              weight: FontWeight.w700,
              color: pickupPurple,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Cards
// ─────────────────────────────────────────────

class PickupCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  /// A purple line at the top of the card.
  final bool showTopLine;

  const PickupCard({
    super.key,
    required this.child,
    this.onTap,
    this.showTopLine = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16.capR());
    return Container(
      margin: EdgeInsets.only(bottom: 12.capH()),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12.capR(),
            offset: Offset(0, 4.capR()),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: const BorderSide(color: AppColors.grey200),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showTopLine)
                Container(height: 4.capH(), color: AppColors.purple500),
              Padding(padding: EdgeInsets.all(14.capR()), child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class PickupProgress extends StatelessWidget {
  final int done;
  final int total;

  const PickupProgress({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.capH()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 6,
          backgroundColor: AppColors.grey200,
          valueColor: const AlwaysStoppedAnimation(AppColors.purple500),
        ),
      ),
    );
  }
}

class PickupOrderCard extends StatelessWidget {
  final PickupOrder order;

  /// Shows every box of the order (scan screen).
  final bool showBoxes;

  const PickupOrderCard({
    super.key,
    required this.order,
    this.showBoxes = false,
  });

  @override
  Widget build(BuildContext context) {
    return PickupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PickupHeading(
            title: order.awbNumber,
            subtitle: order.orderNumber.isEmpty
                ? ''
                : 'Order no. ${order.orderNumber}',
            trailing: _buildStatusPill(),
          ),
          if (order.hasBoxes)
            PickupProgress(done: order.scannedCount, total: order.boxCount),
          if (order.hasBoxes && showBoxes) _buildBoxes(),
        ],
      ),
    );
  }

  Widget _buildStatusPill() {
    if (!order.hasBoxes) {
      return order.isComplete
          ? const PickupPill.green('Scanned')
          : const PickupPill.grey('Not scanned');
    }
    final count = '${order.scannedCount} of ${order.boxCount}';
    if (order.isComplete) return PickupPill.green(count);
    if (order.isStarted) return PickupPill.purple(count);
    return PickupPill.grey(count);
  }

  Widget _buildBoxes() {
    return Padding(
      padding: EdgeInsets.only(top: 12.capH()),
      child: Wrap(
        spacing: 8.capW(),
        runSpacing: 8.capH(),
        children: [
          for (final box in order.boxes)
            if (box.isScanned)
              PickupPill.green('✓ ${shortBoxNo(box.boxNo)}')
            else
              PickupPill.grey('Box ${shortBoxNo(box.boxNo)}'),
        ],
      ),
    );
  }
}
