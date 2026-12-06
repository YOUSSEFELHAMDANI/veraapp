import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veraapp/core/app_localizations.dart';
import 'package:veraapp/theme/vera_tokens.dart';
import 'package:veraapp/widgets/vera_expandable_description.dart';

String _shown(WidgetTester tester) => tester.widget<SelectableText>(find.byType(SelectableText)).data!;

String _text(int length) {
  const sentence = 'وصف المنتج يحتوي على تفاصيل مهمة للعميل. Product detail line. ';
  final buffer = StringBuffer();
  while (buffer.length < length) {
    buffer.write(sentence);
  }
  return buffer.toString().substring(0, length);
}

Widget _app(Widget child, {Locale locale = const Locale('en'), double width = 390, double scale = 1}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(extensions: const [VeraColors.light]),
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: page!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(width: width, child: Padding(padding: const EdgeInsets.all(16), child: child)),
      ),
    ),
  );
}

void main() {
  for (final length in [50, 500, 2000, 5000]) {
    testWidgets('$length characters: full text is never cut by default', (tester) async {
      final text = _text(length);
      await tester.pumpWidget(_app(VeraExpandableDescription(text: text)));
      await tester.pumpAndSettle();

      if (length <= 1200) {
        expect(_shown(tester), text.trim());
        expect(find.text('Read More'), findsNothing);
      } else {
        expect(find.text('Read More'), findsOneWidget);
        await tester.ensureVisible(find.text('Read More'));
        await tester.tap(find.text('Read More'));
        await tester.pumpAndSettle();
        expect(_shown(tester), text.trim());
        expect(find.text('Show Less'), findsOneWidget);
      }
    });
  }

  testWidgets('long text collapses with an explicit preview before expanding', (tester) async {
    final text = _text(5000);
    await tester.pumpWidget(_app(VeraExpandableDescription(text: text)));
    await tester.pumpAndSettle();
    final shown = _shown(tester);
    expect(shown.endsWith('…'), isTrue);
    expect(shown.length, lessThan(text.length));
  });

  testWidgets('empty description renders nothing', (tester) async {
    await tester.pumpWidget(_app(const VeraExpandableDescription(text: '   ')));
    expect(find.byType(SelectableText), findsNothing);
  });

  for (final width in [320.0, 360.0, 430.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('no overflow at width $width with text scale $scale (Arabic, 5000 chars)', (tester) async {
        await tester.pumpWidget(_app(
          VeraExpandableDescription(text: _text(5000)),
          locale: const Locale('ar'),
          width: width,
          scale: scale,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
