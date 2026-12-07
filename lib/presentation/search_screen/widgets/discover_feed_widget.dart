import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_localizations.dart';
import '../../../routes/app_routes.dart';
import '../../../services/vera_api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_image_widget.dart';

/// Explore feed: products and services mixed in a single column, one item
/// under another, so the discovery page is never empty.
class DiscoverFeedWidget extends StatefulWidget {
  const DiscoverFeedWidget({super.key});

  @override
  State<DiscoverFeedWidget> createState() => _DiscoverFeedWidgetState();
}

class _DiscoverFeedWidgetState extends State<DiscoverFeedWidget> {
  List<_FeedItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<VeraProduct> products = const [];
    List<VeraService> services = const [];
    try {
      products = await VeraApiService.instance.fetchProducts();
    } catch (_) {}
    try {
      services = await VeraApiService.instance.fetchServices();
    } catch (_) {}
    final mixed = <_FeedItem>[];
    final longest = products.length > services.length
        ? products.length
        : services.length;
    for (var i = 0; i < longest; i++) {
      if (i < products.length) mixed.add(_FeedItem.product(products[i]));
      if (i < services.length) mixed.add(_FeedItem.service(services[i]));
    }
    if (!mounted) return;
    setState(() {
      _items = mixed;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isLoading) {
      return Column(
        children: List.generate(
          3,
          (_) => Container(
            height: 104,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.borderLight,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );
    }
    if (_items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('exploreFeed'),
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 12),
        ..._items.map((item) => _FeedTile(item: item, l10n: l10n)),
      ],
    );
  }
}

class _FeedItem {
  final bool isProduct;
  final String id;
  final String name;
  final String category;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviews;
  final String imageUrl;
  final String route;
  final Map<String, dynamic> extra;

  const _FeedItem({
    required this.isProduct,
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.route,
    required this.extra,
  });

  factory _FeedItem.product(VeraProduct p) => _FeedItem(
        isProduct: true,
        id: p.id,
        name: p.name,
        category: p.category,
        price: p.price,
        originalPrice: p.originalPrice,
        rating: p.rating,
        reviews: p.reviews,
        imageUrl: p.imageUrl,
        route: AppRoutes.fashionDetailsScreen,
        extra: {
          'id': p.id,
          'title': p.name,
          'brand': p.brand,
          'price': p.price,
          'originalPrice': p.originalPrice,
          'image': p.imageUrl,
          'images': [if (p.imageUrl.isNotEmpty) p.imageUrl],
          'rating': p.rating,
          'reviews': p.reviews,
          'category': p.category,
          'description': p.description,
        },
      );

  factory _FeedItem.service(VeraService s) {
    final card = s.toCardMap();
    return _FeedItem(
      isProduct: false,
      id: s.id,
      name: s.name,
      category: s.category,
      price: s.price,
      originalPrice: 0,
      rating: s.rating,
      reviews: s.reviews,
      imageUrl: s.imageUrl,
      route: _serviceRoute('${s.category} ${card['categorySlug'] ?? ''}'),
      extra: card,
    );
  }

  static String _serviceRoute(String raw) {
    final cat = raw.toLowerCase();
    if (cat.contains('real-estate') ||
        cat.contains('real estate') ||
        cat.contains('property')) {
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
}

class _FeedTile extends StatelessWidget {
  final _FeedItem item;
  final AppLocalizations l10n;

  const _FeedTile({required this.item, required this.l10n});

  String _price() {
    if (item.price <= 0) return l10n.priceOnRequest;
    final v = item.price;
    final text = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    return l10n.currencyAed(text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priceColor = isDark ? AppTheme.primaryPink : const Color(0xFFA8476A);
    final hasRating = item.rating > 0;
    final open = () => context.push(item.route, extra: item.extra);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: open,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: CustomImageWidget(
                    imageUrl: item.imageUrl,
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                    semanticLabel: l10n.serviceImageLabel(item.name),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.category.trim().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPinkLight.withAlpha(150),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          item.category,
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
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (i) => Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: hasRating && i < item.rating.round()
                                ? const Color(0xFFFFC107)
                                : AppTheme.borderMedium,
                          ),
                        ),
                        if (hasRating && item.reviews > 0) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${item.rating.toStringAsFixed(1)} (${item.reviews})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: AppTheme.grayText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _price(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: priceColor,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: open,
                          child: Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryPink,
                              shape: BoxShape.circle,
                            ),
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
