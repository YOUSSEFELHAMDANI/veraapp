import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import '../theme/app_theme.dart';
import 'app_back_button.dart';

/// Shared header for marketplace modules: back button, centred title and
/// optional contextual actions. Layout follows the ambient text direction.
class MarketplaceAppBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;

  const MarketplaceAppBar({
    super.key,
    required this.title,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final trailingWidth =
        actions.isEmpty ? 44.0 : actions.length * 44.0 + (actions.length - 1) * 8;
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Row(
        children: [
          const AppBackButton(),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
                color: AppTheme.charcoal,
              ),
            ),
          ),
          SizedBox(
            width: trailingWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  actions[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Square header action with an optional count badge (e.g. cart items).
class MarketplaceIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  final String? semanticLabel;

  const MarketplaceIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Icon(icon, size: 22, color: AppTheme.charcoal),
          ),
          if (badgeCount > 0)
            PositionedDirectional(
              top: 4,
              end: 4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPinkDark,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeCount > 9 ? '9+' : '$badgeCount',
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (semanticLabel == null) return button;
    return Semantics(button: true, label: semanticLabel, child: button);
  }
}

/// Shared search field with a trailing filter button. The button shows how
/// many secondary filters are active and opens the filter sheet.
class MarketplaceSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Color accentColor;
  final Color accentBg;
  final int activeFilterCount;
  final ValueChanged<String>? onChanged;
  final VoidCallback onFilterTap;
  final String filterLabel;

  const MarketplaceSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.accentColor,
    required this.accentBg,
    required this.onFilterTap,
    required this.filterLabel,
    this.activeFilterCount = 0,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(Icons.search_rounded, color: AppTheme.grayText, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: GoogleFonts.cairo(
                  fontSize: 13.sp,
                  color: AppTheme.charcoal,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: GoogleFonts.cairo(
                    fontSize: 13.sp,
                    color: AppTheme.grayText,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: filterLabel,
              child: GestureDetector(
                onTap: onFilterTap,
                child: Container(
                  margin: const EdgeInsets.all(6),
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Center(
                        child: Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: accentColor,
                        ),
                      ),
                      if (activeFilterCount > 0)
                        PositionedDirectional(
                          top: -4,
                          end: -4,
                          child: Container(
                            width: 14,
                            height: 14,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$activeFilterCount',
                              style: GoogleFonts.cairo(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
