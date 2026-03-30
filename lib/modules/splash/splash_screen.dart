import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../data/providers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoCtrl, _textCtrl;
  late Animation<double> _logoScale, _logoOpacity, _textOpacity;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _logoScale = Tween(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutBack));
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut));
    _textOpacity = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));
    _textSlide = Tween(begin: const Offset(0, 20), end: Offset.zero).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));
    _animate();
  }

  Future<void> _animate() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    _navigate();
  }

  void _navigate() {
    final box = GetStorage();
    final hasOnboarded = box.read<bool>('hasSeenOnboarding') ?? false;
    final auth = Get.find<AuthController>();
    if (!hasOnboarded) {
      Get.offAllNamed(AppRoutes.onboarding);
    } else if (auth.isLoggedIn.value) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() { _logoCtrl.dispose(); _textCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedBuilder(
            animation: _logoCtrl,
            builder: (_, __) => Transform.scale(
              scale: _logoScale.value,
              child: Opacity(
                opacity: _logoOpacity.value,
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: Center(child: Text('UX', style: GoogleFonts.playfairDisplay(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -2))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: _textCtrl,
            builder: (_, __) => Transform.translate(
              offset: _textSlide.value,
              child: Opacity(
                opacity: _textOpacity.value,
                child: Column(children: [
                  Text('URBANX', style: GoogleFonts.dmSans(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.white, letterSpacing: 8)),
                  const SizedBox(height: 4),
                  Text('CLOTHES STORE', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.accentLight, letterSpacing: 4)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
