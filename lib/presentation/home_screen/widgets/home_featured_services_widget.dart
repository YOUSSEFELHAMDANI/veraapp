import '../../../core/app_export.dart';
import '../../../core/app_localizations.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/vera_product_card.dart';
import '../../../services/vera_api_service.dart';

class HomeFeaturedServicesWidget extends StatefulWidget {
  const HomeFeaturedServicesWidget({super.key});

  @override
  State<HomeFeaturedServicesWidget> createState() =>
      _HomeFeaturedServicesWidgetState();
}

class _HomeFeaturedServicesWidgetState
    extends State<HomeFeaturedServicesWidget> {
  List<VeraListing> _services = [];
  bool _isLoading = true;

  static const Map<String, Color> _categoryColors = {
    'clinics': AppTheme.clinics,
    'clinic': AppTheme.clinics,
    'medical': AppTheme.clinics,
    'salons': AppTheme.salons,
    'salon': AppTheme.salons,
    'beauty': AppTheme.salons,
    'gym': AppTheme.gym,
    'fitness': AppTheme.gym,
    'sports': AppTheme.gym,
    'fashion': AppTheme.fashion,
    'clothing': AppTheme.fashion,
    'real-estate': AppTheme.realEstate,
    'real estate': AppTheme.realEstate,
    'property': AppTheme.realEstate,
    'jobs': AppTheme.jobs,
    'careers': AppTheme.jobs,
  };

  @override
  void initState() {
    super.initState();
    _loadFeatured();
  }

  Future<void> _loadFeatured() async {
    try {
      final response = await VeraApiService.instance.fetchFeaturedListings();
      final listings = response.where(_isProduct).toList();
      if (mounted && listings.isNotEmpty) {
        setState(() {
          _services = listings;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  bool _isProduct(VeraListing item) {
    final value =
        '${item.type} ${item.listingType} ${item.category} ${item.categorySlug}'
            .toLowerCase();
    const serviceWords = [
      'service',
      'clinic',
      'medical',
      'salon',
      'beauty',
      'gym',
      'fitness',
      'sports',
      'real-estate',
      'property',
      'job',
      'career',
      'خدمة',
      'عيادة',
      'صالون',
    ];
    return !serviceWords.any(value.contains);
  }

  Color _colorForCategory(String category) {
    final key = category.toLowerCase();
    for (final entry in _categoryColors.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    return AppTheme.primaryPink;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.featuredProducts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => context.push(AppRoutes.fashionHubScreen),
                child: Text(
                  l10n.seeAll,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryPinkDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          // The card content includes translated labels whose font metrics
          // can be taller than the English fallback.
          height: VeraProductCard.sectionHeight(context) + 8,
          child: _isLoading
              ? _buildLoadingShimmer()
              : _services.isEmpty
              ? const SizedBox.shrink()
              : _buildApiList(),
        ),
      ],
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: 3,
      itemBuilder: (_, __) => Container(
        width: VeraProductCard.sectionWidth(context),
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppTheme.borderLight,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildApiList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: _services.length,
      itemBuilder: (context, i) {
        final s = _services[i];
        final catColor = _colorForCategory(s.category);
        return _ServiceCard(
          name: s.name,
          category: s.category,
          price: s.price,
          rating: s.rating,
          reviews: s.reviewCount,
          imageUrl: s.imageUrl,
          categoryColor: catColor,
          cardData: s.toCardMap(),
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String name;
  final String category;
  final String price;
  final double rating;
  final int reviews;
  final String imageUrl;
  final Color categoryColor;
  final Map<String, dynamic> cardData;

  const _ServiceCard({
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.categoryColor,
    required this.cardData,
  });

  String _routeForCategory() {
    final cat = '${cardData['categorySlug'] ?? ''} ${cardData['listing_type'] ?? ''} $category'.toLowerCase();
    debugPrint('[featured] route cat="$cat"');
    if (cat.contains('real-estate') || cat.contains('real estate') || cat.contains('property') || cat.contains('عقار')) {
      return AppRoutes.realEstateDetailsScreen;
    } else if (cat.contains('fashion') || cat.contains('clothing')) {
      return AppRoutes.fashionDetailsScreen;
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
    return AppRoutes.clinicDetailsScreen;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: VeraProductCard(
        imageUrl: imageUrl,
        imageLabel: l10n.serviceImageLabel(name),
        category: category,
        title: name,
        rating: rating,
        reviews: reviews,
        price: l10n.localizePrice(price),
        width: VeraProductCard.sectionWidth(context),
        featuredBorder: true,
        onTap: () => context.push(_routeForCategory(), extra: cardData),
      ),
    );
  }
}
