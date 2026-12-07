import '../../../core/app_export.dart';
import '../../../core/app_localizations.dart';
import '../../../routes/app_routes.dart';
import '../../../services/vera_api_service.dart';
import '../../../widgets/vera_product_card.dart';

class SearchResultsWidget extends StatefulWidget {
  final String query;
  final String category;
  final bool isTablet;

  const SearchResultsWidget({
    required this.query,
    required this.category,
    this.isTablet = false,
    super.key,
  });

  @override
  State<SearchResultsWidget> createState() => _SearchResultsWidgetState();
}

class _SearchResultsWidgetState extends State<SearchResultsWidget> {
  List<VeraListing> _results = [];
  bool _isLoading = false;
  String _lastQuery = '';
  String _lastCategory = '';

  @override
  void didUpdateWidget(SearchResultsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query ||
        widget.category != oldWidget.category) {
      _performSearch();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.query.isNotEmpty) {
      _performSearch();
    }
  }

  Future<void> _performSearch() async {
    if (_isLoading) return;
    if (widget.query == _lastQuery && widget.category == _lastCategory) return;

    _lastQuery = widget.query;
    _lastCategory = widget.category;

    setState(() => _isLoading = true);

    try {
      final results = await VeraApiService.instance.search(
        query: widget.query,
        category: widget.category,
      );
      if (mounted) {
        setState(() {
          _results = results;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final crossAxisCount = widget.isTablet ? 3 : 2;

    if (_isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              l10n.t('searchingFor', args: {'query': widget.query}),
              style: GoogleFonts.cairo(fontSize: 13, color: AppTheme.grayText),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: VeraProductCard.gridAspectRatio(
                  context,
                  (MediaQuery.sizeOf(context).width - 40 - 12 * (crossAxisCount - 1)) /
                      crossAxisCount,
                ),
              ),
              itemCount: 6,
              itemBuilder: (_, __) => Container(
                decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Use API results if available
    if (_results.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              l10n.t('noResultsFor', args: {'query': widget.query}),
              style: GoogleFonts.cairo(fontSize: 13, color: AppTheme.grayText),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: AppTheme.grayText,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tryDifferentKeyword,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.grayText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              l10n.t('resultsFoundFor', args: {'count': '${_results.length}', 'query': widget.query}),
            style: GoogleFonts.cairo(fontSize: 13, color: AppTheme.grayText),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: VeraProductCard.gridAspectRatio(
                context,
                (MediaQuery.sizeOf(context).width - 40 - 12 * (crossAxisCount - 1)) /
                    crossAxisCount,
              ),
            ),
            itemCount: _results.length,
            itemBuilder: (context, i) {
              final r = _results[i];
              return _ResultCard(
                name: r.name,
                category: r.category,
                price: r.price,
                rating: r.rating,
                imageUrl: r.imageUrl,
                type: r.type,
                cardData: r.toCardMap(),
                crossAxisCount: crossAxisCount,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String name;
  final String category;
  final String price;
  final double rating;
  final String imageUrl;
  final String type;
  final Map<String, dynamic> cardData;
  final int crossAxisCount;
  final double horizontalPadding;

  const _ResultCard({
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.type,
    required this.cardData,
    this.crossAxisCount = 2,
    this.horizontalPadding = 20,
  });

  double _tileWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (w - horizontalPadding * 2 - 12 * (crossAxisCount - 1)) /
        crossAxisCount;
  }

  String _routeForCategory() {
    final cat = '  '.toLowerCase();
    if (cat.contains('real-estate') || cat.contains('real estate') || cat.contains('property') || cat.contains('Ø¹Ù‚Ø§Ø±')) {
      return AppRoutes.realEstateDetailsScreen;
    } else if (cat.contains('fashion') || cat.contains('clothing')) {
      return AppRoutes.fashionDetailsScreen;
    } else if (cat.contains('clinic') || cat.contains('medical')) {
      return AppRoutes.clinicDetailsScreen;
    } else if (cat.contains('salon') || cat.contains('beauty')) {
      return AppRoutes.salonDetailsScreen;
    } else if (cat.contains('gym') || cat.contains('fitness') || cat.contains('sport')) {
      return AppRoutes.gymSportsDetailsScreen;
    } else if (cat.contains('job') || cat.contains('career')) {
      return AppRoutes.jobDetailsScreen;
    }
    return AppRoutes.realEstateDetailsScreen;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VeraProductCard(
      imageUrl: imageUrl,
      imageLabel: l10n.t('listingImageLabel', args: {'name': name}),
      category: category.isNotEmpty ? category : type,
      title: name,
      rating: rating,
      reviews: 0,
      price: l10n.localizePrice(price),
      width: _tileWidth(context),
      onTap: () => context.push(_routeForCategory(), extra: cardData),
    );
  }
}
