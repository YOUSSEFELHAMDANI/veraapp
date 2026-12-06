import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/vera_brand.dart';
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
          ? await session.validateProviderOnStartup().timeout(
              const Duration(seconds: 8),
              onTimeout: () => true,
            )
          : false;
      if (hadProvider && !providerValid) {
        await service.clearProviderToken();
      }

      final hadBuyer = service.isAuthenticated;
      final buyerValid = hadBuyer
          ? await session.validateBuyerOnStartup().timeout(
              const Duration(seconds: 8),
              onTimeout: () => true,
            )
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.splashGradient),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -70,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.goldAccent.withAlpha(18),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.goldAccent.withAlpha(14),
                ),
              ),
            ),
            Semantics(
              label: l10n.t('splashBackgroundLabel'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VeraBrand(size: 54, showTagline: true),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppTheme.goldAccent,
                      strokeWidth: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
