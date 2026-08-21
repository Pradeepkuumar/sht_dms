import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Scales like flutter_screenutil's .w/.h/.r/.sp, but stops growing past
/// [maxScale] times the base value — so sizes stay bounded on large
/// tablets instead of scaling linearly forever. Use these in place of
/// .w/.h/.r/.sp wherever a size should not blow up on big screens.
extension ResponsiveCap on num {
  double capW({double maxScale = 1.6}) =>
      w.clamp(0, this * maxScale).toDouble();

  double capH({double maxScale = 1.6}) =>
      h.clamp(0, this * maxScale).toDouble();

  double capR({double maxScale = 1.6}) =>
      r.clamp(0, this * maxScale).toDouble();

  double capSp({double maxScale = 1.4}) =>
      sp.clamp(0, this * maxScale).toDouble();
}
