import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_localizations.dart';
import '../../core/auth_session.dart';
import '../../routes/app_routes.dart';
import '../../services/vera_api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    final service = VeraApiService.instance;
    try {
      await service.ensureBooted().timeout(const Duration(seconds: 8));
      final session = AuthSession.instance;
      if (!mounted) return;

      // Validate persisted tokens against the server before allowing any
      // authenticated navigation. Expired / revoked / invalid sessions are
      // cleared immediately — the app never trusts locally cached tokens.
      final hadProvider = service.isProviderAuthenticated;
      final providerValid = hadProvider
          ? await session
                .validateProviderOnStartup()
                .timeout(const Duration(seconds: 8), onTimeout: () => true)
          : false;
      if (hadProvider && !providerValid) {
        await service.clearProviderToken();
      }

      final hadBuyer = service.isAuthenticated;
      final buyerValid = hadBuyer
          ? await session
                .validateBuyerOnStartup()
                .timeout(const Duration(seconds: 8), onTimeout: () => true)
          : false;
      if (hadBuyer && !buyerValid) {
        await service.clearToken();
      }
      if (!mounted) return;

      if (!service.isOnboardingDone) {
        context.go(AppRoutes.onboardingScreen);
      } else if (hadProvider &&
          providerValid &&
          service.isProviderAuthenticated) {
        context.go(AppRoutes.providerDashboardScreen);
      } else if (hadBuyer && buyerValid && service.isAuthenticated) {
        context.go(AppRoutes.homeScreen);
      } else if (hadBuyer || hadProvider) {
        // A session existed but is no longer valid → force the user to log in.
        context.go(AppRoutes.loginScreen);
      } else {
        context.go(AppRoutes.homeScreen);
      }
    } catch (e, s) {
      // Never leave the user stuck on a blank splash: fall back to the safest
      // reachable screen based on the persisted onboarding flag.
      debugPrint('🔴 Splash boot failed: $e\n$s');
      if (!mounted) return;
      context.go(
        service.isOnboardingDone
            ? AppRoutes.homeScreen
            : AppRoutes.onboardingScreen,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.scale(scale: 1.03 - 0.03 * value, child: child),
        ),
        child: SizedBox.expand(
          child: Image.asset(
            'assets/images/Green_Modern_Food_Delivery_Order_Mobile_Design__1_-1785624074273.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const ColoredBox(
              color: Color(0xFF1C1C1E),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFC8A96A)),
              ),
            ),
            semanticLabel:
                AppLocalizations.of(context).t('splashBackgroundLabel'),
          ),
        ),
      ),
    );
  }
}
