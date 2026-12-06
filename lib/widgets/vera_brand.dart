import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Elegant VÉRA wordmark used on the splash and home header.
/// Presentation-only: no state, no navigation, no data access.
class VeraBrand extends StatelessWidget {
  final double size;
  final bool showTagline;
  final Color? color;

  const VeraBrand({
    super.key,
    this.size = 34,
    this.showTagline = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppTheme.goldAccent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _Diamond(accent: accent, size: size * 0.30),
            SizedBox(width: size * 0.22),
            Text(
              'VÉRA',
              style: GoogleFonts.cormorantGaramond(
                fontSize: size,
                fontWeight: FontWeight.w600,
                letterSpacing: size * 0.14,
                color: accent,
              ),
            ),
            SizedBox(width: size * 0.22),
            _Diamond(accent: accent, size: size * 0.30),
          ],
        ),
        if (showTagline) ...[
          SizedBox(height: size * 0.18),
          Text(
            'DISCOVER. CONNECT. GROW.',
            style: GoogleFonts.cormorantGaramond(
              fontSize: size * 0.27,
              fontWeight: FontWeight.w500,
              letterSpacing: size * 0.075,
              color: accent.withAlpha(190),
            ),
          ),
        ],
      ],
    );
  }
}

class _Diamond extends StatelessWidget {
  final Color accent;
  final double size;

  const _Diamond({required this.accent, required this.size});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.7853981634,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: accent.withAlpha(180), width: 1.2),
          borderRadius: BorderRadius.circular(size * 0.12),
        ),
        child: Center(
          child: Container(
            width: size * 0.42,
            height: size * 0.42,
            decoration: BoxDecoration(
              border: Border.all(color: accent.withAlpha(120), width: 1),
              borderRadius: BorderRadius.circular(size * 0.06),
            ),
          ),
        ),
      ),
    );
  }
}
