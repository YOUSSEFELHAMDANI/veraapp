import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/vera_tokens.dart';
import 'custom_image_widget.dart';

/// Product card used by home sections, listings and grids.
///
/// Image (landscape 3:2) sits on top. On the image: a compact category badge
/// plus optional discount / best-seller badges at the top-start, a favorite
/// heart at the top-end, and a quick add-to-cart button at the bottom-end.
/// Below the image, in order: product title (up to two lines), star rating
/// with review count (only when reviews exist), and the prominent price.
///
/// The card sizes to its content (no fixed trailing gap), while the section
/// helpers reserve a safe height so carousels never clip taller cards.
class VeraProductCard extends StatefulWidget {
  static const double imageAspect = 3 / 2;

  /// Worst-case text block height (title + rating + price) at 1.0 text scale.
  static const double _textBlockBase = 130;

  final String imageUrl;
  final String imageLabel;
  final String? category;
  final String title;
  final double rating;
  final int reviews;
  /// Already localized price text.
  final String price;
  /// Optional struck-through reference price, shown only for real discounts.
  final String? originalPrice;
  final bool isBestSeller;
  /// Short label such as "-20%" shown when a real discount exists.
  final String? discountLabel;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onAddToCart;
  final double width;
  final VoidCallback onTap;
  /// Draws a gold border to mark the item as a premium / featured product.
  final bool featuredBorder;

  const VeraProductCard({
    super.key,
    required this.imageUrl,
    required this.imageLabel,
    this.category,
    required this.title,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.width,
    required this.onTap,
    this.originalPrice,
    this.isBestSeller = false,
    this.discountLabel,
    this.isFavorite = false,
    this.onFavorite,
    this.onAddToCart,
    this.featuredBorder = false,
  });

  @override
  State<VeraProductCard> createState() => _VeraProductCardState();

  /// Card width for horizontal sections: ~2.5 cards peek on common phones.
  static double sectionWidth(BuildContext context) {
    return (MediaQuery.sizeOf(context).width * 0.4).clamp(140.0, 180.0);
  }

  /// Text scale relative to the 14 px body size, never below 1.
  static double _textScale(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return scale < 1 ? 1 : scale;
  }

  static double _imageHeight(double width) => width / imageAspect;

  /// Full card height for a given width and text scale (with rating shown).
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
}

class _VeraProductCardState extends State<VeraProductCard> {
  late bool _fav;

  @override
  void initState() {
    super.initState();
    _fav = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final scale = VeraProductCard._textScale(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = context.veraColors;
    final priceColor = isDark ? AppTheme.primaryPink : const Color(0xFFA8476A);
    final imageHeight = VeraProductCard._imageHeight(widget.width);
    final showRating = widget.rating > 0;
    final reviewCount = widget.reviews > 0 ? ' (${widget.reviews})' : '';

    return Semantics(
      button: true,
      label: '${widget.title}, ${widget.price}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: widget.width,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.featuredBorder ? AppTheme.goldAccent : c.border,
              width: widget.featuredBorder ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.featuredBorder
                    ? AppTheme.goldAccent.withAlpha(isDark ? 70 : 55)
                    : Colors.black.withAlpha(isDark ? 40 : 13),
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
                width: widget.width,
                height: imageHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: widget.imageUrl.isNotEmpty
                          ? Container(
                              color: c.surface,
                              child: CustomImageWidget(
                                imageUrl: widget.imageUrl,
                                width: widget.width,
                                height: imageHeight,
                                fit: BoxFit.contain,
                                semanticLabel: widget.imageLabel,
                              ),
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
                    // Top-start badges: discount, best seller, category.
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.discountLabel != null)
                            _Pill(
                              label: widget.discountLabel!,
                              background: const Color(0xFFE2483D),
                              foreground: Colors.white,
                            ),
                          if (widget.isBestSeller)
                            const _Pill(
                              label: 'BEST SELLER',
                              background: AppTheme.goldAccent,
                              foreground: Color(0xFF3A2E12),
                            ),
                        ],
                      ),
                    ),
                    // Favorite heart, top-end.
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: _IconButton(
                        onTap: () {
                          setState(() => _fav = !_fav);
                          widget.onFavorite?.call();
                        },
                        backgroundColor: Colors.white.withAlpha(225),
                        icon: Icon(
                          _fav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: _fav
                              ? AppTheme.primaryPinkDark
                              : c.textSecondary,
                        ),
                        semanticsLabel:
                            _fav ? 'Remove from favorites' : 'Add to favorites',
                      ),
                    ),
                  ],
                ),
              ),
               Padding(
                 padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 9),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                    if (widget.category != null &&
                        widget.category!.trim().isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPinkLight.withAlpha(150),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          widget.category!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppTheme.primaryPink
                                : AppTheme.primaryPinkDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 34),
                      child: Text(
                        widget.title,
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
                      height: 18 * scale,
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
                                    '${widget.rating.toStringAsFixed(1)}$reviewCount',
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
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              widget.price,
                              maxLines: 1,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: priceColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (widget.originalPrice != null) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              widget.originalPrice!,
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
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            if (widget.onAddToCart != null) {
                              widget.onAddToCart!.call();
                            } else {
                              widget.onTap();
                            }
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPink,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(40),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.cairo(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Widget icon;
  final String semanticsLabel;

  const _IconButton({
    required this.onTap,
    required this.backgroundColor,
    required this.icon,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: icon,
        ),
      ),
    );
  }
}
