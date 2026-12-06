import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../theme/app_theme.dart';

/// Pulsing placeholder block used while marketplace content loads.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppTheme.borderLight,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Full-screen loading layout that mirrors the marketplace structure
/// (header, search, hero, category row, result cards).
class MarketplaceLoadingSkeleton extends StatelessWidget {
  const MarketplaceLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          const SkeletonBox(height: 44, width: 44),
          const SizedBox(height: 24),
          const SkeletonBox(height: 48),
          const SizedBox(height: 20),
          const SkeletonBox(height: 120, radius: 16),
          const SizedBox(height: 24),
          Row(
            children: List.generate(
              4,
              (_) => const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      SkeletonBox(height: 48, width: 48, radius: 14),
                      SizedBox(height: 8),
                      SkeletonBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < 3; i++) ...[
            const SkeletonBox(height: 96, radius: 16),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
