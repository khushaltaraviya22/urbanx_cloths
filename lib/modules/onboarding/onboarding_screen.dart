import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../routes/app_routes.dart';

class _PData { final IconData icon; final String title, desc; final List<Color> grad; final Color accent; const _PData(this.icon, this.title, this.desc, this.grad, this.accent); }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;
  final _pages = [
    const _PData(Icons.style_outlined, 'Discover Your\nStyle', 'Browse thousands of handpicked fashion pieces curated just for you', [Color(0xFF1A1A1A), Color(0xFF2D2D2D)], AppColors.accent),
    const _PData(Icons.local_shipping_outlined, 'Fast & Free\nDelivery', 'Get your orders delivered to your doorstep within 2-3 business days', [Color(0xFF2D1B0E), Color(0xFF4A2F1A)], Color(0xFFE8C9A0)),
    const _PData(Icons.verified_outlined, 'Premium\nQuality', '100% authentic products from top fashion brands worldwide', [Color(0xFF0D1B2A), Color(0xFF1B3A4B)], Color(0xFF89CFF0)),
  ];

  void _done() { GetStorage().write('hasSeenOnboarding', true); Get.offAllNamed(AppRoutes.login); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Stack(children: [
      PageView.builder(controller: _ctrl, itemCount: _pages.length, onPageChanged: (i) => setState(() => _page = i),
        itemBuilder: (_, i) { final p = _pages[i];
          return AnimatedContainer(duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.grad)),
            child: SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Spacer(flex: 2),
                Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: p.accent.withOpacity(0.15),
                  boxShadow: [BoxShadow(color: p.accent.withOpacity(0.2), blurRadius: 40, spreadRadius: 10)]),
                  child: Icon(p.icon, size: 52, color: p.accent)),
                const SizedBox(height: 48),
                Text(p.title, textAlign: TextAlign.center, style: GoogleFonts.playfairDisplay(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
                const SizedBox(height: 16),
                Text(p.desc, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 16, color: Colors.white.withOpacity(0.7), height: 1.6)),
                const Spacer(flex: 3),
              ]))));
        }),
      Positioned(bottom: 0, left: 0, right: 0, child: SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          TextButton(onPressed: _done, child: Text('Skip', style: AppTypography.labelLarge.copyWith(color: Colors.white.withOpacity(0.5)))),
          SmoothPageIndicator(controller: _ctrl, count: _pages.length, effect: ExpandingDotsEffect(activeDotColor: _pages[_page].accent, dotColor: Colors.white.withOpacity(0.3), dotHeight: 8, dotWidth: 8, expansionFactor: 3, spacing: 6)),
          _page == _pages.length - 1
              ? ElevatedButton(onPressed: _done, style: ElevatedButton.styleFrom(backgroundColor: _pages[_page].accent, foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                  child: Text('START', style: AppTypography.button.copyWith(color: AppColors.primary)))
              : IconButton(onPressed: () => _ctrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic),
                  icon: Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, color: _pages[_page].accent), child: const Icon(Icons.arrow_forward, color: AppColors.primary))),
        ])))),
    ]));
  }
}
