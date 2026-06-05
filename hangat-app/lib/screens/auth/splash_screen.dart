import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _exitCtrl;
  late final Animation<double> _fade;
  late final Animation<double> _slide;
  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;

  @override
  void initState() {
    super.initState();

    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _exitCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));

    _fade  = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _slide = Tween<double>(begin: 20, end: 0)
        .animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));

    _exitFade  = Tween<double>(begin: 1, end: 0)
        .animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));
    _exitScale = Tween<double>(begin: 1, end: 1.06)
        .animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reduceMotion = MediaQuery.of(context).disableAnimations;
      if (reduceMotion) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) context.go('/onboarding');
        });
        return;
      }

      _enterCtrl.forward();

      Future.delayed(const Duration(milliseconds: 1800), () async {
        if (!mounted) return;
        await _exitCtrl.forward();
        if (mounted) context.go('/onboarding');
      });
    });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HangatColors.primary,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_enterCtrl, _exitCtrl]),
          builder: (_, child) {
            final entering = _enterCtrl.isAnimating || _enterCtrl.isCompleted;
            final exiting  = _exitCtrl.isAnimating || _exitCtrl.isCompleted;
            return Opacity(
              opacity: exiting ? _exitFade.value : _fade.value,
              child: Transform(
                alignment: Alignment.center,
                transform: exiting
                    ? (Matrix4.identity()..scaleByDouble(_exitScale.value, _exitScale.value, 1, 1))
                    : (Matrix4.identity()..translateByDouble(0, entering ? _slide.value : 0, 0, 1)),
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(45),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.local_fire_department_rounded, size: 52, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                'Hangat',
                style: HangatTextStyles.displayLg.copyWith(color: Colors.white, fontSize: 44, letterSpacing: -0.5),
              ),
              const SizedBox(height: 8),
              Text(
                'Makanan favorit, tiba selagi hangat',
                style: HangatTextStyles.bodyMd.withAlpha(217),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on TextStyle {
  TextStyle withAlpha(int alpha) => copyWith(color: color?.withAlpha(alpha) ?? Colors.white.withAlpha(alpha));
}
