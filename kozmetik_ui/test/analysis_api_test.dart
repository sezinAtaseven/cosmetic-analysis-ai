import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kozmetik_ui/v2/analysis_api.dart';

const ingredient = {
  'inciName': 'Glycerin',
  'sourceRef': 'ingredients.json#row=3',
  'sourceStatus': 'UNVERIFIED',
  'reportedFunctions': ['humectant'],
};

Map<String, Object?> responseFixture({
  bool matched = false,
  bool empty = false,
}) => {
  'items': empty
      ? []
      : [
          {
            'fragments': [matched ? 'Glycerin' : 'Glycerln'],
            'method': matched ? 'EXACT' : 'FUZZY',
            'similarity': matched ? 1.0 : .875,
            'ingredient': matched ? ingredient : null,
            'uncertainty': matched ? 'NONE' : 'CONFIRMATION_REQUIRED',
            'candidates': matched
                ? []
                : [
                    {'ingredient': ingredient, 'similarity': .875},
                  ],
            'sensitivityMatch': false,
          },
        ],
  'coverage': {
    'catalogSize': empty ? 0 : 106,
    'uniqueValid': empty ? 0 : 1,
    'matched': matched ? 1 : 0,
    'needsConfirmation': matched || empty ? 0 : 1,
    'unmatched': 0,
    'invalidFragments': 0,
    'duplicateFragments': 0,
  },
  'claims': {
    'vegan': 'INSUFFICIENT_EVIDENCE',
    'organic': 'INSUFFICIENT_EVIDENCE',
    'natural': 'INSUFFICIENT_EVIDENCE',
  },
  'limits': ['Coverage concerns catalog matches.'],
};

AnalysisReport reportFixture({bool matched = false, bool empty = false}) =>
    AnalysisReport.fromJson(responseFixture(matched: matched, empty: empty));

void main() {
  test(
    'Posts the Java contract and reads source, candidate and claims',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://api.example.test/api/v1/analysis',
        );
        expect(jsonDecode(request.body), {'text': 'Glycerln'});
        return http.Response(jsonEncode(responseFixture()), 200);
      });
      final result = await AnalysisApi(
        client,
        'https://api.example.test/',
      ).analyze('Glycerln');
      final item = result.items.single;
      expect(item.ingredient, isNull);
      expect(item.candidates.single.ingredient.status, SourceStatus.unverified);
      expect(item.candidates.single.similarity, .875);
      expect(result.claims['vegan'], ClaimStatus.insufficientEvidence);
      expect(result.coverage.needsConfirmation, 1);
    },
  );

  test(
    'Reports timeout, transport, validation, server, and malformed replies',
    () async {
      Future<void> check(MockClient client, AnalysisFailure failure) =>
          expectLater(
            AnalysisApi(
              client,
              'https://api.example.test',
              timeout: const Duration(milliseconds: 10),
            ).analyze('Aqua'),
            throwsA(failure),
          );
      await check(
        MockClient((_) async => http.Response('bad', 400)),
        AnalysisFailure.invalidInput,
      );
      await check(
        MockClient((_) async => http.Response('bad', 503)),
        AnalysisFailure.server,
      );
      await check(
        MockClient((_) async => http.Response('bad', 200)),
        AnalysisFailure.response,
      );
      await check(
        MockClient((_) async => throw http.ClientException('offline')),
        AnalysisFailure.connection,
      );
      await check(
        MockClient(
          (_) => Future.delayed(
            const Duration(milliseconds: 100),
            () => http.Response('{}', 200),
          ),
        ),
        AnalysisFailure.timeout,
      );
      await expectLater(
        AnalysisApi(
          MockClient((_) async => http.Response('', 200)),
          'file://example.test',
        ).analyze('Aqua'),
        throwsA(AnalysisFailure.configuration),
      );
    },
  );

  test(
    'Candidate confirmation preserves separators and complete neighboring spans',
    () {
      final fixture = responseFixture();
      final items = fixture['items'] as List<Map<String, Object?>>;
      items.first['fragments'] = ['Ingredients: Glycerln', ' Glycerln'];
      items.add({
        ...items.first,
        'fragments': [' (Glycerln, Aqua)'],
      });
      final report = AnalysisReport.fromJson(fixture);
      final item = report.items.first;
      expect(
        report.applyCandidate(
          'Ingredients: Glycerln, (Glycerln, Aqua); Glycerln',
          item,
          item.candidates.single.ingredient,
        ),
        'Ingredients: Glycerin, (Glycerln, Aqua); Glycerin',
      );
    },
  );
}
