import '../../../core/app_export.dart';
import '../../../core/app_localizations.dart';
import '../../../routes/app_routes.dart';
import '../../../services/vera_api_service.dart';
import '../../../widgets/vera_product_card.dart';

/// Horizontal "Best Services" slider showing only services (not products),
/// with cards slightly larger than the standard product cards.
class HomeBestServicesWidget extends StatefulWidget {
  const HomeBestServicesWidget({super.key});

  @override
  State<HomeBestServicesWidget> createState() => _HomeBestServicesWidgetState();
}

class _HomeBestServicesWidgetState extends State<HomeBestServicesWidget> {
  List<VeraService> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      final response = await VeraApiService.instance.fetchServices();
      final services = response.where(_isActualService).toList();
      if (mounted && services.isNotEmpty) {
        setState(() {
          _services = services;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  bool _isActualService(VeraService service) {
    final value =
        '${service.category} ${service.categorySlug} '
                '${service.listingType} ${service.jobType}'
            .toLowerCase();
    const productWords = [
      'product',
      'fashion',
      'clothing',
      'jewel',
      'jewelry',
      'watch',
      'watches',
      'accessor',
      'منتج',
      'مجوهرات',
    ];
    if (productWords.any(value.contains)) return false;
    return true;
  }

  String _routeForCategory(VeraService s) {
    final cat =
        '${s.category} ${s.toCardMap()['categorySlug'] ?? ''}'.toLowerCase();
    if (cat.contains('real-estate') ||
        cat.contains('real estate') ||
        cat.contains('property') ||
        cat.contains('عقار')) {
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
    return AppRoutes.salonsScreen;
  }

  String _formatPrice(VeraService s, AppLocalizations l10n) {
    if (s.price <= 0) return l10n.priceOnRequest;
    final isWhole = s.price == s.price.roundToDouble();
    final value =
        isWhole ? s.price.toInt().toString() : s.price.toStringAsFixed(2);
    return l10n.currencyAed(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = isAr ? 'أفضل الخدمات' : 'Best Services';
    final cardWidth =
        (MediaQuery.sizeOf(context).width * 0.58).clamp(200.0, 260.0);

    if (!_isLoading && _services.isEmpty) return const SizedBox.shrink();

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
                  title,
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
                onTap: () => context.push(AppRoutes.searchScreen),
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
          height: VeraProductCard.cardHeight(context, cardWidth) + 8,
          child: _isLoading
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  itemCount: 3,
                  itemBuilder: (_, __) => Container(
                    width: cardWidth,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.borderLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  itemCount: _services.length,
                  itemBuilder: (context, i) {
                    final s = _services[i];
                    final categoryText = s.category.isNotEmpty
                        ? s.category
                        : l10n.services;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: VeraProductCard(
                        imageUrl: s.imageUrl,
                        imageLabel: l10n.serviceImageLabel(s.name),
                        category: categoryText,
                        title: s.name,
                        rating: s.rating,
                        reviews: 0,
                        price: _formatPrice(s, l10n),
                        width: cardWidth,
                        onTap: () =>
                            context.push(_routeForCategory(s), extra: s.toCardMap()),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
