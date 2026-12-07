import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veraapp/core/app_localizations.dart';
import 'package:veraapp/theme/vera_tokens.dart';
import 'package:veraapp/widgets/vera_product_card.dart';

const _longArabic =
    'صابونية العروس النيلية الطبيعية للجسم مع حبيبات النيل الأزرق وزيت اللوز';

Widget _app({
  required List<Widget> children,
  double width = 390,
  double scale = 1,
  bool dark = false,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(
      brightness: dark ? Brightness.dark : Brightness.light,
      extensions: [dark ? VeraColors.dark : VeraColors.light],
    ),
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: Size(width, 800),
        textScaler: TextScaler.linear(scale),
      ),
      child: page!,
    ),
    home: Scaffold(
      body: SizedBox(
        width: width,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(children: children),
        ),
      ),
    ),
  );
}

VeraProductCard _card({
  String title = 'Necklace',
  int reviews = 0,
  String? originalPrice,
  double width = 190,
}) {
  return VeraProductCard(
    imageUrl: '',
    imageLabel: 'product',
    category: 'fashion',
    title: title,
    rating: reviews > 0 ? 4.5 : 0,
    reviews: reviews,
    price: 'AED 75',
    originalPrice: originalPrice,
    width: width,
    onTap: () {},
  );
}

void main() {
  for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
    testWidgets('section width is 180-200 at $width px', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(builder: (context) {
            values.add(VeraProductCard.sectionWidth(context));
            return const SizedBox.shrink();
          }),
        ),
      ));
      expect(values.single, inInclusiveRange(180, 200));
    });
  }

  test('card is landscape-image on top: image height is 16:9 of width', () {
    const width = 190.0;
    expect(VeraProductCard.imageAspect, closeTo(16 / 9, 0.0001));
    expect(width / VeraProductCard.imageAspect, closeTo(106.9, 0.1));
  });

  testWidgets('rating is hidden without reviews and shown with reviews', (tester) async {
    await tester.pumpWidget(_app(children: [_card(), _card(reviews: 12)]));
    await tester.pumpAndSettle();
    expect(find.text('4.5 (12)'), findsOneWidget);
    expect(find.text('0.0 (0)'), findsNothing);
    expect(find.text('4.5 (0)'), findsNothing);
  });

  testWidgets('prices align across cards with and without a rating or two-line title', (tester) async {
    await tester.pumpWidget(_app(children: [
      _card(title: 'Short', reviews: 0),
      _card(title: _longArabic, reviews: 8),
    ]));
    await tester.pumpAndSettle();
    final prices = find.text('AED 75');
    expect(prices, findsNWidgets(2));
    final cards = find.byType(VeraProductCard);
    final offset1 = tester.getTopLeft(prices.at(0)).dy - tester.getTopLeft(cards.at(0)).dy;
    final offset2 = tester.getTopLeft(prices.at(1)).dy - tester.getTopLeft(cards.at(1)).dy;
    expect((offset1 - offset2).abs(), lessThan(0.5));
  });

  testWidgets('discount shows the struck-through reference price', (tester) async {
    await tester.pumpWidget(_app(children: [_card(originalPrice: 'AED 99')]));
    await tester.pumpAndSettle();
    expect(find.text('AED 99'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 393.0, 430.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('no overflow at $width px with text scale $scale', (tester) async {
        await tester.pumpWidget(_app(
          width: width,
          scale: scale,
          children: [
            _card(title: _longArabic, reviews: 3, originalPrice: 'AED 99'),
          ],
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
