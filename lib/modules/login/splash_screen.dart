import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/appConstants/appConstants.dart';
import 'package:dms_app/core/appStorage/appStorage.dart';
import 'package:dms_app/modules/login/model.dart';
import 'package:dms_app/routes/app_pages.dart';
import 'package:dms_app/utils/responsive_extensions.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _dotsController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  var user = LoginData();

  @override
  void initState() {
    super.initState();
    user = AppStorage.getUser() ?? LoginData();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.5, 1.0, curve: Curves.elasticOut),
      ),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animationController.forward();
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    // Wait for animations to complete
    await Future.delayed(const Duration(milliseconds: 5000));

    if (!AppStorage.hasClientConfig()) {
      Get.offAllNamed(Routes.CLIENT_CODE);
    } else if (user.token != null) {
      Get.offAllNamed(Routes.DASHBOARD);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  double _dotOpacity(double value, double phase) {
    var distance = (value - phase).abs();
    if (distance > 0.5) distance = 1 - distance;
    return 0.25 + 0.75 * (1 - (distance / 0.5)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 170.capR(),
                  height: 150.capR(),
                  decoration: BoxDecoration(
                    color: AppColors.grey50,
                    borderRadius: BorderRadius.circular(30.capR()),
                    border: Border.all(color: AppColors.grey200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20.capR(),
                        offset: Offset(0, 10.capR()),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20.capR()),
                    child: Image.asset(
                      appicon,
                      height: 100.capR(),
                      width: 100.capR(),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                SizedBox(height: 30.capH()),

                // App Name
                Text(
                  'DMS',
                  style: TextStyle(
                    color: AppColors.mainColor,
                    fontSize: 32.capSp(),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.capH()),

                // Tagline
                Padding(
                  padding: EdgeInsets.all(8.0.capR()),
                  child: Text(
                    '''Delivery Management System''',
                    style: TextStyle(
                      color: AppColors.grey600,
                      fontSize: 16.capSp(),
                      fontWeight: FontWeight.w300,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 50.capH()),

                AnimatedBuilder(
                  animation: _dotsController,
                  builder: (context, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final opacity =
                            _dotOpacity(_dotsController.value, index / 3);
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.capW()),
                          child: Opacity(
                            opacity: opacity,
                            child: Container(
                              width: 8.capR(),
                              height: 8.capR(),
                              decoration: const BoxDecoration(
                                color: AppColors.mainColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
