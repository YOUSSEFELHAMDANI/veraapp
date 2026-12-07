import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/vera_tokens.dart';
import 'custom_image_widget.dart';

/// Landscape product card used by home sections, listings and grids.
///
/// Layout: 16:9 image on top, then compact information underneath in a fixed
/// order: category, title (up to two lines), rating (only with real reviews),
/// price. Rating and title areas are reserved, so prices line up across cards.
class VeraProductCard extends StatelessWidget {
  static const double imageAspect = 16 / 9;

  /// Text block height at 1.0 text scale (see [_textBlock]).
  static const double _textBlockBase = 116;

  final String imageUrl;
  final String imageLabel;
  final String? badge;
  final String category;
  final String title;
  final double rating;
  final int reviews;
  /// Already localized price text.
  final String price;
  /// Optional struck-through reference price, shown only for real discounts.
  final String? originalPrice;
  /// Optional control at the top-end corner of the image (e.g. favorite).
  final Widget? overlayEnd;
  final double width;
  final VoidCallback onTap;

  const VeraProductCard({
    super.key,
    required this.imageUrl,
    required this.imageLabel,
    required this.category,
    required this.title,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.width,
    required this.onTap,
    this.badge,
    this.originalPrice,
    this.overlayEnd,
  });

  /// Card width for horizontal sections: about half the screen, clamped to
  /// 180–200 logical pixels so two cards plus a peek fit on common phones.
  static double sectionWidth(BuildContext context) {
    return (MediaQuery.sizeOf(context).width * 0.5).clamp(180.0, 200.0);
  }

  /// Text scale relative to the 14 px body size, never below 1.
  static double _textScale(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return scale < 1 ? 1 : scale;
  }

  static double _imageHeight(double width) => width / imageAspect;

  /// Full card height for a given width and text scale.
  static double cardHeight(BuildContext context, double width) {
    return _imageHeight(width) + _textBlockBase * _textScale(context);
  }

  /// Height of a horizontal section that holds cards of [sectionWidth].
  static double sectionHeight(BuildContext context) {
    return cardHeight(context, sectionWidth(context));
  }

  /// Child aspect ratio for a grid whose tiles are [tileWidth] wide.
  static double gridAspectRatio(BuildContext context, double tileWidth) {
    return tileWidth / cardHeight(context, tileWidth);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _textScale(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = context.veraColors;
    final priceColor = isDark ? AppTheme.primaryPink : const Color(0xFFA8476A);
    final height = cardHeight(context, width);
    final imageHeight = _imageHeight(width);
    final showRating = reviews > 0;

    return Semantics(
      button: true,
      label: '$title, $price',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 40 : 13),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: width,
                height: imageHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: imageUrl.isNotEmpty
                          ? CustomImageWidget(
                              imageUrl: imageUrl,
                              width: width,
                              height: imageHeight,
                              fit: BoxFit.cover,
                              semanticLabel: imageLabel,
                            )
                          : Container(
                              color: c.border,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.image_outlined,
                                color: c.textSecondary,
                                size: 28,
                              ),
                            ),
                    ),
                    if (overlayEnd != null)
                      PositionedDirectional(top: 8, end: 8, child: overlayEnd!),
                    if (badge != null && badge!.isNotEmpty)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(160),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            badge!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (category.isNotEmpty)
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 17 * 2 * scale,
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 16 * scale,
                        child: showRating
                            ? Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: Color(0xFFFFC107),
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      '${rating.toStringAsFixed(1)} ($reviews)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              price,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: priceColor,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          if (originalPrice != null) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                originalPrice!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: c.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
