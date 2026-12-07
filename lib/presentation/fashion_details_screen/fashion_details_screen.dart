import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_localizations.dart';
import '../../core/price_format.dart';
import '../../core/text_direction_util.dart';
import '../../core/user_interest_tracker.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/vera_expandable_description.dart';
import '../../widgets/vera_product_card.dart';
import '../../providers/cart_provider.dart';
import '../../services/vera_api_service.dart';
import '../../routes/app_routes.dart';

class FashionDetailsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? productData;
  const FashionDetailsScreen({super.key, this.productData});

  @override
  ConsumerState<FashionDetailsScreen> createState() =>
      _FashionDetailsScreenState();
}

class _FashionDetailsScreenState extends ConsumerState<FashionDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _isWishlisted = false;
  String _selectedSize = 'M';
  String _selectedColor = 'Black';
  int _quantity = 1;
  int _selectedImageIndex = 0;
  late PageController _pageController;
  Map<String, dynamic>? _serverData;

  List<String> get _galleryImages {
    final images = <String>[];
    final image = _product['image'];
    if (image is String && image.isNotEmpty) images.add(image);
    final imagesRaw = _product['images'];
    if (imagesRaw is List) {
      for (final e in imagesRaw) {
        if (e is String && e.isNotEmpty) images.add(e);
      }
    }
    final galleryRaw = _product['gallery'];
    if (galleryRaw is List) {
      for (final e in galleryRaw) {
        if (e is String && e.isNotEmpty) images.add(e);
      }
    }
    // De-duplicate while preserving order (the API often repeats the main
    // image as the first gallery entry).
    return images.toSet().toList();
  }

  final List<Map<String, dynamic>> _features = [];

  final List<Map<String, dynamic>> _reviews = [];

  final List<Map<String, dynamic>> _ratingBreakdown = [];

  final List<VeraListing> _related = [];
  bool _relatedLoading = true;

  Map<String, dynamic> get _product {
    if (widget.productData != null) {
      final merged = Map<String, dynamic>.from(widget.productData!);
      if (_serverData != null) merged.addAll(_serverData!);
      return merged;
    }
    return _serverData ?? const {};
  }

  /// Parses a price value that may be an int (299), a double (299.5) or a
  /// display string ("AED 299" / "299.00" / "٢٩٩").
  double _parsePrice(dynamic value) => PriceFormat.parse(value) ?? 0;

  /// Returns a display string for a price value, e.g. "299 AED".
  ///
  /// Falls back to the localised "Price on request" label when the payload has
  /// no usable amount, so a bare currency code is never rendered.
  String _priceLabel(dynamic value, AppLocalizations l10n) {
    final amount = PriceFormat.parse(value);
    if (amount == null || amount <= 0) return l10n.priceOnRequest;
    return l10n.currencyAed(PriceFormat.amount(amount, withCode: false));
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    UserInterestTracker.instance.recordProductView(widget.productData ?? const {});
    final id = (widget.productData?['id'] as String?) ?? '';
    if (id.isNotEmpty) {
      _fetchDetails(id);
    }
    _loadRelated();
  }

  Future<void> _loadRelated() async {
    try {
      final items = await VeraApiService.instance.fetchFeaturedListings();
      if (!mounted) return;
      final currentId = (_product['id']?.toString() ?? '').trim();
      final currentTitle =
          (_product['title']?.toString() ?? '').trim().toLowerCase();
      final filtered = items.where((it) {
        if (currentId.isNotEmpty && it.id?.toString() == currentId) {
          return false;
        }
        if (currentTitle.isNotEmpty &&
            (it.name ?? '').trim().toLowerCase() == currentTitle) {
          return false;
        }
        return true;
      }).take(8).toList();
      if (mounted) {
        setState(() {
          _related.addAll(filtered);
          _relatedLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _relatedLoading = false);
    }
  }

  String _relatedRoute(VeraListing item) {
    final card = item.toCardMap();
    final cat =
        '${item.category} ${card['categorySlug'] ?? ''} ${card['listing_type'] ?? ''}'
            .toLowerCase();
    if (cat.contains('real-estate') ||
        cat.contains('real estate') ||
        cat.contains('property') ||
        cat.contains('عقار')) {
      return AppRoutes.realEstateDetailsScreen;
    } else if (cat.contains('clinic') || cat.contains('medical')) {
      return AppRoutes.clinicDetailsScreen;
    } else if (cat.contains('salon') || cat.contains('beauty')) {
      return AppRoutes.salonDetailsScreen;
    } else if (cat.contains('gym') ||
        cat.contains('fitness') ||
        cat.contains('sport')) {
      return AppRoutes.gymSportsDetailsScreen;
    } else if (cat.contains('job') || cat.contains('career')) {
      return AppRoutes.jobDetailsScreen;
    }
    return AppRoutes.fashionDetailsScreen;
  }

  Widget _buildRelatedSection() {
    final l10n = AppLocalizations.of(context);
    if (!_relatedLoading && _related.isEmpty) return const SizedBox.shrink();
    final cardW = VeraProductCard.sectionWidth(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text(
            l10n.relatedProducts,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.charcoal,
            ),
          ),
        ),
        SizedBox(
          height: VeraProductCard.cardHeight(context, cardW),
          child: _relatedLoading
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 3,
                  itemBuilder: (_, __) => Container(
                    width: cardW,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.borderLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _related.length,
                  itemBuilder: (context, i) {
                    final it = _related[i];
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: VeraProductCard(
                        imageUrl: it.imageUrl,
                        imageLabel: l10n.serviceImageLabel(it.name ?? ''),
                        category: it.category,
                        title: it.name ?? '',
                        rating: it.rating,
                        reviews: it.reviewCount,
                        price: l10n.localizePrice(it.price),
                        width: cardW,
                        onTap: () =>
                            context.push(_relatedRoute(it), extra: it.toCardMap()),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _fetchDetails(String id) async {
    final service = await VeraApiService.instance.fetchServiceById(id);
    if (mounted && service != null) {
      setState(() => _serverData = service.toDetailsMap());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildGallerySection()),
              SliverToBoxAdapter(child: _buildProductInfoSection()),
              SliverToBoxAdapter(child: _buildDescriptionSection()),
              SliverToBoxAdapter(child: _buildReviewsSection()),
              SliverToBoxAdapter(child: _buildShareSection()),
              SliverToBoxAdapter(child: _buildRelatedSection()),
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ),
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomBar()),
        ],
      ),
    );
  }

  // ─── GALLERY ────────────────────────────────────────────────────────────────

  Widget _buildGallerySection() {
    final l10n = AppLocalizations.of(context);
    final images = _galleryImages;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final galleryH =
        (MediaQuery.of(context).size.height * 0.34).clamp(280.0, 340.0);
    final multiple = images.length > 1;

    final Widget pager = PageView.builder(
      controller: _pageController,
      itemCount: images.isEmpty ? 1 : images.length,
      onPageChanged: (i) => setState(() => _selectedImageIndex = i),
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: AppTheme.surfaceLight,
            child: CustomImageWidget(
              imageUrl: images.isEmpty ? null : images[index],
              width: double.infinity,
              height: galleryH,
              fit: BoxFit.contain,
              semanticLabel: images.isEmpty
                  ? l10n.t('productImageCount',
                      args: {'current': '0', 'total': '0'})
                  : l10n.t('productImageCount', args: {
                      'current': '${index + 1}',
                      'total': '${images.length}'
                    }),
            ),
          ),
        ),
      ),
    );

    final topBar = SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleButton(
              Icons.arrow_back_rounded,
              () => context.pop(),
            ),
            Row(
              children: [
                _circleButton(Icons.share_outlined, _onShare),
                const SizedBox(width: 8),
                _circleButton(
                  _isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  () => setState(() => _isWishlisted = !_isWishlisted),
                  iconColor: _isWishlisted
                      ? AppTheme.primaryPinkDark
                      : AppTheme.charcoal,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final counter = multiple
        ? PositionedDirectional(
            bottom: 14,
            end: 22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(140),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Text(
                '${_selectedImageIndex + 1}/${images.length}',
                style: GoogleFonts.cairo(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    Widget arrow(IconData icon, VoidCallback onTap) => Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(215),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, size: 16, color: AppTheme.charcoal),
            padding: EdgeInsets.zero,
          ),
        );

    final arrows = multiple
        ? <Widget>[
            PositionedDirectional(
              start: 22,
              top: 0,
              bottom: 0,
              child: Center(
                child: arrow(
                  isRtl
                      ? Icons.arrow_forward_ios_rounded
                      : Icons.arrow_back_ios_rounded,
                  () => _pageController.previousPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 22,
              top: 0,
              bottom: 0,
              child: Center(
                child: arrow(
                  isRtl
                      ? Icons.arrow_back_ios_rounded
                      : Icons.arrow_forward_ios_rounded,
                  () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                  ),
                ),
              ),
            ),
          ]
        : <Widget>[];

    return Column(
      children: [
        SizedBox(
          height: galleryH,
          child: Stack(
            children: [
              pager,
              topBar,
              counter,
              ...arrows,
            ],
          ),
        ),
        if (multiple)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (i) {
                final active = i == _selectedImageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? AppTheme.primaryPinkDark
                        : AppTheme.borderMedium,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _circleButton(
    IconData icon,
    VoidCallback onTap, {
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(230),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: iconColor ?? AppTheme.onLightSurface),
      ),
    );
  }

  // ─── PRODUCT INFO ────────────────────────────────────────────────────────────

  Widget _buildProductInfoSection() {
    final l10n = AppLocalizations.of(context);
    final price = _parsePrice(_product['price']);
    final originalPrice = _parsePrice(_product['originalPrice']);
    final hasDiscount = PriceFormat.hasDiscount(price, originalPrice);
    final savings = hasDiscount ? originalPrice - price : 0.0;
    final category = ((_product['category'] ??
                _product['subcategory'] ??
                _product['categorySlug'] ??
                '')
            .toString())
        .trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (category.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPinkLight.withAlpha(160),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryPinkDark,
                  ),
                ),
              ),
            ),
          if (category.isNotEmpty) const SizedBox(height: 8),
          // Title + brand badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (_product['title'] as String?) ?? '',
                textDirection:
                    ((_product['title'] as String?) ?? '').estimatedDirection,
                textAlign: TextAlign.start,
                style: GoogleFonts.cairo(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.charcoal,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              if (((_product['brand'] as String?) ?? '').isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.tintLavender,
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: const Color(0xFFD4B8FF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 12,
                        color: Color(0xFF7C3AED),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        (_product['brand'] as String?) ?? '',
                        style: GoogleFonts.cairo(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF7C3AED),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Rating + stock
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    final rating =
                        (_product['rating'] as num?)?.toDouble() ?? 0.0;
                    final reviews =
                        (_product['reviews'] as num?)?.toInt() ?? 0;
                    if (rating <= 0 || reviews <= 0) {
                      return Text(
                        l10n.noReviews,
                        style: GoogleFonts.cairo(
                          fontSize: 11.sp,
                          color: AppTheme.grayText,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...List.generate(
                          5,
                          (i) => Icon(
                            i < rating.round()
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 16,
                            color: const Color(0xFFFFB547),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${rating.toStringAsFixed(1)} ($reviews ${l10n.reviewsCount})',
                          style: GoogleFonts.cairo(
                            fontSize: 11.sp,
                            color: AppTheme.grayText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.tintGreen,
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 6, color: AppTheme.success),
                    const SizedBox(width: 4),
                    Text(
                      l10n.inStock,
                      style: GoogleFonts.cairo(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Price row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    _priceLabel(_product['price'], l10n),
                    style: GoogleFonts.cairo(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.charcoal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasDiscount) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _priceLabel(_product['originalPrice'], l10n),
                      style: GoogleFonts.cairo(
                        fontSize: 13.sp,
                        color: AppTheme.grayText,
                        decoration: TextDecoration.lineThrough,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const Spacer(),
                if (hasDiscount)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryPinkDark,
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Text(
                      l10n.t(
                        'saveAmount',
                        args: {
                          'amount': l10n.currencyAed(
                            PriceFormat.amount(savings, withCode: false),
                          ),
                        },
                      ),
                      style: GoogleFonts.cairo(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Size selector
          _buildSizeSelector(),
          const SizedBox(height: 14),

          // Color selector
          _buildColorSelector(),
        ],
      ),
    );
  }

  Widget _buildSizeSelector() {
    final l10n = AppLocalizations.of(context);
    final sizes =
        ((_product['sizes'] as List<dynamic>?) ?? const [])
            .cast<String>();
    if (sizes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.t('sizeWithValue', args: {'size': _selectedSize}),
                style: GoogleFonts.cairo(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Flexible(
              child: Text(
                l10n.t('sizeGuide'),
                style: GoogleFonts.cairo(
                  fontSize: 11.sp,
                  color: AppTheme.primaryPinkDark,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: sizes.map((s) {
            final isSelected = _selectedSize == s;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = s),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryPinkDark
                      : AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryPinkDark
                        : AppTheme.borderLight,
                  ),
                ),
                child: Center(
                  child: Text(
                    s,
                    style: GoogleFonts.cairo(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppTheme.grayText,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorSelector() {
    final l10n = AppLocalizations.of(context);
    final colors =
        ((_product['colors'] as List<dynamic>?) ?? const [])
            .cast<String>();
    if (colors.isEmpty) return const SizedBox.shrink();
    final colorMap = {
      'Black': Colors.black87,
      'Beige': const Color(0xFFD4B896),
      'Brown': const Color(0xFF8B5E3C),
      'Navy': const Color(0xFF1B2A4A),
      'Burgundy': const Color(0xFF800020),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('colorWithValue', args: {'color': _selectedColor}),
          style: GoogleFonts.cairo(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: colors.map((c) {
            final isSelected = _selectedColor == c;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = c),
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: colorMap[c] ?? Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryPinkDark
                            : Colors.transparent,
                        width: 2.5,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryPinkDark.withAlpha(80),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    c,
                    style: GoogleFonts.cairo(
                      fontSize: 9.sp,
                      color: isSelected
                          ? AppTheme.primaryPinkDark
                          : AppTheme.grayText,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── DESCRIPTION ─────────────────────────────────────────────────────────────

  Widget _buildDescriptionSection() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Text(
                    l10n.description,
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.charcoal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            VeraExpandableDescription(
              text: (_product['description'] as String?) ?? '',
              startExpanded: true,
            ),
            const SizedBox(height: 14),

            // Features grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 4.5,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _features.length,
              itemBuilder: (context, index) {
                final f = _features[index];
                return Row(
                  children: [
                    Icon(
                      f['icon'] as IconData,
                      size: 16,
                      color: AppTheme.primaryPinkDark,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        f['label'] as String,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 10.sp,
                          color: AppTheme.charcoal,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── REVIEWS ─────────────────────────────────────────────────────────────────

  Widget _buildReviewsSection() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                     '${l10n.reviewsCount} (${_product['reviews'] ?? 0})',
                    style: GoogleFonts.cairo(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.charcoal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                   l10n.seeAll,
                  style: GoogleFonts.cairo(
                    fontSize: 12.sp,
                    color: AppTheme.primaryPinkDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Rating summary
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Big rating number
                Builder(
                  builder: (context) {
                    final rating =
                        (_product['rating'] as num?)?.toDouble() ?? 0.0;
                    final reviews =
                        (_product['reviews'] as num?)?.toInt() ?? 0;
                    if (reviews <= 0) {
                      return Text(
                        l10n.noReviews,
                        style: GoogleFonts.cairo(
                          fontSize: 13.sp,
                          color: AppTheme.grayText,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.cairo(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.charcoal,
                          ),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < rating.round()
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 12,
                              color: const Color(0xFFFFB547),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '($reviews)',
                          style: GoogleFonts.cairo(
                            fontSize: 9.sp,
                            color: AppTheme.grayText,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 16),

                // Breakdown bars
                Expanded(
                  child: Column(
                    children: _ratingBreakdown.map((r) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Text(
                              '${r['stars']}',
                              style: GoogleFonts.cairo(
                                fontSize: 10.sp,
                                color: AppTheme.grayText,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star_rounded,
                              size: 10,
                              color: Color(0xFFFFB547),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4.0),
                                child: LinearProgressIndicator(
                                  value: r['percent'] as double,
                                  minHeight: 6,
                                  backgroundColor: AppTheme.backgroundLight,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFFFFB547),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 44,
                              child: Text(
                                r['label'] as String,
                                style: GoogleFonts.cairo(
                                  fontSize: 9.sp,
                                  color: AppTheme.grayText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: AppTheme.borderLight),
            const SizedBox(height: 12),

            // Customer reviews
            ...(_reviews.map((review) => _buildReviewCard(review)).toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: CustomImageWidget(
                  imageUrl: review['image'] as String,
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.profilePhotoOf(review['name'] as String),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review['name'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.charcoal,
                            ),
                          ),
                        ),
                        if (review['verified'] == true) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: AppTheme.success,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            l10n.t('verifiedPurchase'),
                            style: GoogleFonts.cairo(
                              fontSize: 9.sp,
                              color: AppTheme.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        ...List.generate(
                          review['rating'] as int,
                          (i) => const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Color(0xFFFFB547),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          review['date'] as String,
                          style: GoogleFonts.cairo(
                            fontSize: 9.sp,
                            color: AppTheme.grayText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  review['comment'] as String,
                  style: GoogleFonts.cairo(
                    fontSize: 11.sp,
                    color: AppTheme.grayText,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CustomImageWidget(
                  imageUrl: review['productImage'] as String,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.t('productPhotoInReview'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── SHARE ────────────────────────────────────────────────────────────────────

  Widget _buildShareSection() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('shareThisProduct'),
              style: GoogleFonts.cairo(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _shareButton(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  bgColor: AppTheme.tintGreen,
                ),
                const SizedBox(width: 10),
                _shareButton(
                  icon: Icons.camera_alt_outlined,
                  label: 'Instagram',
                  color: const Color(0xFFE1306C),
                  bgColor: AppTheme.tintBlush,
                ),
                const SizedBox(width: 10),
                _shareButton(
                  icon: Icons.help_outline,
                  label: 'Snapchat',
                  color: const Color(0xFFFFFC00),
                  bgColor: AppTheme.tintLemonWarm,
                  textColor: const Color(0xFF333333),
                ),
                const SizedBox(width: 10),
                _shareButton(
                  icon: Icons.more_horiz_rounded,
                  label: l10n.t('more'),
                  color: AppTheme.grayText,
                  bgColor: AppTheme.backgroundLight,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    Color? textColor,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: _onShare,
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(color: color.withAlpha(60)),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 9.sp,
                color: textColor ?? color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onShare() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.t('shareLinkCopied'),
          style: GoogleFonts.cairo(fontSize: 12.sp),
        ),
        backgroundColor: AppTheme.charcoal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─── BOTTOM BAR ──────────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(4.w, 10, 4.w, 24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Quantity selector
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppTheme.borderMedium),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (_quantity > 1) setState(() => _quantity--);
                  },
                  icon: const Icon(
                    Icons.remove_rounded,
                    size: 18,
                    color: AppTheme.primaryPinkDark,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '$_quantity',
                    style: GoogleFonts.cairo(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.charcoal,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: AppTheme.primaryPinkDark,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Add to Cart
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                final p = _product;
                final price = _parsePrice(p['price']);
                ref
                    .read(cartProvider.notifier)
                    .addItem(
                      CartItem(
                        id: p['id']?.toString() ?? 'fashion_${p['title']?.toString().replaceAll(' ', '_') ?? DateTime.now().millisecondsSinceEpoch.toString()}',
                        name: p['title']?.toString() ?? l10n.t('fashionItem'),
                        provider: p['brand']?.toString() ?? 'VÉRA Fashion',
                        price: price.toDouble(),
                        quantity: _quantity,
                        imageUrl: _galleryImages.isNotEmpty
                            ? _galleryImages[0]
                            : '',
                        semanticLabel:
                            l10n.productPhotoLabel(p['title']?.toString() ?? l10n.t('fashionItem')),
                        category: 'Fashion',
                        weightKg: double.tryParse(p['shipping_weight_kg']?.toString() ?? p['weight']?.toString() ?? ''),
                        lengthCm: double.tryParse(p['package_length_cm']?.toString() ?? p['length']?.toString() ?? ''),
                        widthCm: double.tryParse(p['package_width_cm']?.toString() ?? p['width']?.toString() ?? ''),
                        heightCm: double.tryParse(p['package_height_cm']?.toString() ?? p['height']?.toString() ?? ''),
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.t('addedToCart'),
                            style: GoogleFonts.cairo(fontSize: 12.sp),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            context.push(AppRoutes.cartAndCheckoutScreen);
                          },
                          child: Text(
                            l10n.t('viewCart'),
                            style: GoogleFonts.cairo(
                              fontSize: 12.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: AppTheme.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_cart_outlined, size: 18),
              label: Text(
                l10n.addToCart,
                style: GoogleFonts.cairo(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPinkDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                minimumSize: Size.zero,
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
