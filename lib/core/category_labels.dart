import 'app_localizations.dart';

/// Bilingual fallback names for subcategory slugs.
///
/// The API normally supplies `label` (English) and `label_ar` (Arabic) for
/// every subcategory, and those are always preferred. This table is used only
/// when a category list is derived from listings and has no stored names.
class CategoryLabels {
  CategoryLabels._();

  static const Map<String, (String, String)> _bySlug = {
    'apartments': ('Residential Apartments', 'شقق سكنية'),
    'villas': ('Luxury Villas', 'فلل فاخرة'),
    'offices': ('Commercial Offices', 'مكاتب تجارية'),
    'land': ('Land & Plots', 'أراضي'),
    'rentals': ('Rental Properties', 'عقارات للإيجار'),
    'sales': ('Properties for Sale', 'عقارات للبيع'),
    'furnished-apartments': ('Furnished Apartments', 'شقق مفروشة'),
    'penthouses': ('Penthouses & Duplexes', 'بنتهاوس ودوبلكس'),
    'studio-apartments': ('Studio Apartments', 'استوديوهات'),
    'chalets': ('Chalets & Resorts', 'شاليهات ومنتجعات'),
    'warehouse': ('Warehouses & Storage', 'مستودعات ومخازن'),
    'investment-properties': ('Investment Properties', 'عقارات استثمارية'),
    'dental': ('Dental Care', 'طب أسنان'),
    'eye-care': ('Eye Care', 'طب عيون'),
    'dermatology': ('Dermatology & Beauty', 'جلدية وتجميل'),
    'general-medicine': ('General Medicine', 'طب عام'),
    'physical-therapy': ('Physical Therapy', 'علاج طبيعي'),
    'pediatrics': ('Pediatrics', 'طب الأطفال'),
    'ent': ('Ear, Nose & Throat', 'أنف وأذن وحنجرة'),
    'orthopedic': ('Orthopedics', 'جراحة عظام'),
    'cardiology': ('Cardiology', 'أمراض القلب'),
    'psychiatry': ('Psychiatry & Therapy', 'طب نفسي وعلاج نفسي'),
    'laboratory': ('Laboratory & Analysis', 'مختبرات وتحاليل'),
    'radiology': ('Radiology & Imaging', 'أشعة وتصوير طبي'),
    'watches-jewelry': ('Watches & Jewelry', 'ساعات ومجوهرات'),
  };

  /// English name for [slug]; a title-cased slug when unknown.
  static String englishFor(String slug) {
    final known = _bySlug[slug];
    if (known != null) return known.$1;
    return slug
        .split('-')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Arabic name for [slug]; falls back to the English name when unknown.
  static String arabicFor(String slug) {
    return _bySlug[slug]?.$2 ?? englishFor(slug);
  }

  /// Name in the language of [l10n] (Arabic-script locales get Arabic).
  static String localizedFor(String slug, AppLocalizations l10n) {
    final arabicScript = l10n.localeCode == 'ar' || l10n.localeCode == 'ur';
    return arabicScript ? arabicFor(slug) : englishFor(slug);
  }
}
