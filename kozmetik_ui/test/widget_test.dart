import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kozmetik_ui/main.dart';
import 'package:kozmetik_ui/v2/analysis_api.dart';

import 'package:kozmetik_ui/v2/workspace.dart' show ingredientSection;
import 'analysis_api_test.dart' show reportFixture, responseFixture;

Future<void> press(WidgetTester tester, String text) async {
  final label = find.text(text).last;
  final tile = find.ancestor(of: label, matching: find.byType(ListTile));
  final target = tile.evaluate().isEmpty ? label : tile;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  test(
    'Extracts Turkish and English label sections but keeps unmarked lists',
    () {
      expect(
        ingredientSection(
          'Krem\nİÇİNDEKİLER: Aqua, Glycerin.\nKullanım: sürün',
        ),
        'Aqua, Glycerin',
      );
      expect(
        ingredientSection(
          'Brand\nIngredients\nWater, Parfum. Directions: apply',
        ),
        'Water, Parfum',
      );
      expect(ingredientSection('Aqua, CI 77491'), 'Aqua, CI 77491');
    },
  );
  test('Unconfirmed OCR cannot inherit a green review', () {
    final item =
        (responseFixture()['items'] as List).first as Map<String, Object?>;
    item['concern'] = 'LOW';
    expect(AnalysisItem.fromJson(item).concern, Concern.unknown);
  });

  testWidgets('Shows the score and reviewed tags on the results page', (
    tester,
  ) async {
    final fixture = responseFixture(matched: true)
      ..['productAssessment'] = {
        'score': 2,
        'scoredIngredients': 1,
        'concerningIngredients': 0,
        'ruleVersion': '1',
      };
    final items = fixture['items'] as List<Map<String, Object?>>;
    items.first['assessment'] = {
      'score': 2,
      'category': 'BENEFIT',
      'tags': [
        {
          'code': 'HUMECTANT',
          'explanation': 'Gliserin su tutar.',
          'useConditions': '',
          'sourceTitle': 'CIR',
          'sourceUrl': 'https://www.cir-safety.org/',
          'citation': 'Fixture',
        },
      ],
    };
    await tester.pumpWidget(
      KozmetikApp(analyze: (_) async => AnalysisReport.fromJson(fixture)),
    );
    await tester.pumpAndSettle();
    await press(tester, 'İçerik gir');
    await tester.enterText(find.byType(TextFormField), 'Glycerin');
    await press(tester, 'Analiz et');
    expect(find.text('2,00 / 5'), findsOneWidget);
    expect(find.text('Yararlı özellikler'), findsOneWidget);
    expect(find.textContaining('Nem tutucu'), findsOneWidget);
  });

  testWidgets('Manual entry validates, confirms a suggestion and resubmits', (
    tester,
  ) async {
    final sent = <String>[];
    await tester.pumpWidget(
      KozmetikApp(
        analyze: (text) async {
          sent.add(text);
          return reportFixture(matched: text == 'Glycerin');
        },
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, 'İçerik gir');
    await press(tester, 'Analiz et');
    expect(find.text('Analiz için bir içerik listesi gir.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Glycerln');
    await press(tester, 'Analiz et');
    expect(find.text('Kontrol gerektiren adlar'), findsOneWidget);
    await press(tester, 'Glycerln');
    await press(tester, 'Glycerin adını kullan');
    expect(find.text('Glycerin'), findsOneWidget);
    await press(tester, 'Yeniden analiz et');
    expect(sent, ['Glycerln', 'Glycerin']);
    await press(tester, 'Glycerin');
    expect(find.text('Kaynak doğrulanmadı'), findsOneWidget);
  });

  testWidgets(
    'Shows loading, retains text on timeout, then explains an empty catalog',
    (tester) async {
      final pending = Completer<AnalysisReport>();
      var attempts = 0;
      await tester.pumpWidget(
        KozmetikApp(
          analyze: (_) {
            attempts++;
            return attempts == 1
                ? pending.future
                : Future.value(reportFixture(empty: true));
          },
        ),
      );
      await tester.pumpAndSettle();
      await press(tester, 'İçerik gir');
      await tester.enterText(find.byType(TextFormField), 'Aqua');
      await tester.tap(find.text('Analiz et'));
      await tester.pump();
      expect(find.text('Katalog eşleşmeleri aranıyor…'), findsOneWidget);
      pending.completeError(AnalysisFailure.timeout);
      await tester.pumpAndSettle();
      expect(find.text('Aqua'), findsOneWidget);
      await press(tester, 'Yeniden dene');
      expect(
        find.textContaining('veritabanındaki katalog boş'),
        findsOneWidget,
      );
    },
  );

  testWidgets('OCR text can be corrected and does not auto-submit', (
    tester,
  ) async {
    final sources = <ImageSource>[];
    await tester.pumpWidget(
      KozmetikApp(
        analyze: (_) => throw StateError('unexpected submission'),
        scan: (source) async {
          sources.add(source);
          return 'Glycerln';
        },
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, 'Tarama seçenekleri');
    await press(tester, 'Galeriden seç');
    expect(find.text('Taranan metni kontrol et'), findsOneWidget);
    expect(find.text('Glycerln'), findsOneWidget);
    expect(sources, [ImageSource.gallery]);
  });

  testWidgets(
    'Desktop fallback offers manual entry',
    (tester) async {
      await tester.pumpWidget(const KozmetikApp());
      await tester.pumpAndSettle();
      await press(tester, 'Platform bilgisi');
      expect(find.textContaining('henüz desteklenmiyor'), findsOneWidget);
      await press(tester, 'Manuel giriş yap');
      expect(find.byType(TextFormField), findsOneWidget);
    },
    variant: TargetPlatformVariant({TargetPlatform.windows}),
  );

  testWidgets(
    'Home supports large text, semantic targets, contrast and keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(const KozmetikApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        // Move through the visible app bar and into the first task with Tab.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(TextFormField), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );
}
