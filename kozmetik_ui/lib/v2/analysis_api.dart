import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

typedef AnalyzeLabel = Future<AnalysisReport> Function(String text);

enum AnalysisFailure implements Exception {
  configuration,
  timeout,
  connection,
  invalidInput,
  server,
  response,
}

enum MatchMethod { exact, alias, fuzzy, none }

enum MatchUncertainty { none, confirmationRequired, unmatched, invalid }

enum SourceStatus { verified, unverified, unknown }

enum ClaimStatus { insufficientEvidence, unknown }

enum AssessmentCategory { benefit, concern, neutral }

class IngredientTag {
  IngredientTag.fromJson(Map<String, dynamic> json)
    : code = json['code'] as String,
      explanation = json['explanation'] as String,
      useConditions = json['useConditions'] as String,
      sourceTitle = json['sourceTitle'] as String,
      sourceUrl = json['sourceUrl'] as String,
      level = json['evidenceLevel'] as String?,
      updated = json['updatedOn'] as String?,
      release = json['sourceRelease'] as String?,
      citation = json['citation'] as String;

  final String? level, updated, release;
  final String code,
      explanation,
      useConditions,
      sourceTitle,
      sourceUrl,
      citation;
}

class IngredientAssessment {
  IngredientAssessment.fromJson(Map<String, dynamic> json)
    : score = json['score'] as int?,
      category = switch (json['category']) {
        'BENEFIT' => AssessmentCategory.benefit,
        'CONCERN' => AssessmentCategory.concern,
        'NEUTRAL' => AssessmentCategory.neutral,
        _ => throw const FormatException('Unknown assessment category'),
      },
      tags = (json['tags'] as List)
          .map((tag) => IngredientTag.fromJson(tag as Map<String, dynamic>))
          .toList(growable: false);

  final int? score;
  final AssessmentCategory category;
  final List<IngredientTag> tags;
}

class ProductAssessment {
  ProductAssessment.fromJson(Map<String, dynamic> json)
    : score = (json['score'] as num?)?.toDouble(),
      scored = json['scoredIngredients'] as int,
      total = (json['totalIngredients'] ?? json['scoredIngredients']) as int,
      partial = json['partial'] == true,
      concerns = json['concerningIngredients'] as int,
      ruleVersion = json['ruleVersion'] as String;

  final double? score;
  final int scored, total, concerns;
  final bool partial;
  final String ruleVersion;
}

class Ingredient {
  const Ingredient(this.name, this.sourceRef, this.status, this.functions);

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    json['inciName'] as String,
    json['sourceRef'] as String,
    switch (json['sourceStatus']) {
      'VERIFIED' => SourceStatus.verified,
      'UNVERIFIED' => SourceStatus.unverified,
      _ => SourceStatus.unknown,
    },
    (json['reportedFunctions'] as List).cast<String>().toList(growable: false),
  );

  final String name;
  final String sourceRef;
  final SourceStatus status;
  final List<String> functions;
}

class MatchCandidate {
  const MatchCandidate(this.ingredient, this.similarity);

  factory MatchCandidate.fromJson(Map<String, dynamic> json) => MatchCandidate(
    Ingredient.fromJson(json['ingredient'] as Map<String, dynamic>),
    (json['similarity'] as num).toDouble(),
  );

  final Ingredient ingredient;
  final double similarity;
}

enum Concern { high, caution, low, unknown }

class AnalysisItem {
  const AnalysisItem({
    required this.fragments,
    required this.method,
    required this.similarity,
    required this.ingredient,
    required this.uncertainty,
    required this.candidates,
    required this.sensitivityMatch,
    this.assessment,
    this.concern = Concern.unknown,
    this.hasReview = false,
  });

  factory AnalysisItem.fromJson(Map<String, dynamic> json) => AnalysisItem(
    hasReview: json.containsKey('concern'),
    concern:
        json['ingredient'] == null ||
            json['assessment'] == null ||
            json['uncertainty'] != 'NONE'
        ? Concern.unknown
        : switch (json['concern']) {
            'HIGH' => Concern.high,
            'CAUTION' => Concern.caution,
            'LOW' => Concern.low,
            _ => Concern.unknown,
          },
    fragments: (json['fragments'] as List).cast<String>().toList(
      growable: false,
    ),
    method: switch (json['method']) {
      'EXACT' => MatchMethod.exact,
      'ALIAS' => MatchMethod.alias,
      'FUZZY' => MatchMethod.fuzzy,
      'NONE' => MatchMethod.none,
      _ => throw const FormatException('Unknown match method'),
    },
    similarity: (json['similarity'] as num?)?.toDouble(),
    ingredient: switch (json['ingredient']) {
      null => null,
      final Map<String, dynamic> value => Ingredient.fromJson(value),
      _ => throw const FormatException('Invalid ingredient'),
    },
    uncertainty: switch (json['uncertainty']) {
      'NONE' => MatchUncertainty.none,
      'CONFIRMATION_REQUIRED' => MatchUncertainty.confirmationRequired,
      'UNMATCHED' => MatchUncertainty.unmatched,
      'INVALID' => MatchUncertainty.invalid,
      _ => throw const FormatException('Unknown uncertainty'),
    },
    candidates: (json['candidates'] as List)
        .map((value) => MatchCandidate.fromJson(value as Map<String, dynamic>))
        .toList(growable: false),
    sensitivityMatch: json['sensitivityMatch'] as bool,
    assessment: switch (json['assessment']) {
      final Map<String, dynamic> value => IngredientAssessment.fromJson(value),
      _ => null,
    },
  );

  final bool hasReview;
  final Concern concern;
  final List<String> fragments;
  final MatchMethod method;
  final double? similarity;
  final Ingredient? ingredient;
  final MatchUncertainty uncertainty;
  final List<MatchCandidate> candidates;
  final bool sensitivityMatch;
  final IngredientAssessment? assessment;

  String get label => fragments.firstOrNull?.trim() ?? '';
}

class Coverage {
  Coverage.fromJson(Map<String, dynamic> json)
    : catalogSize = json['catalogSize'] as int,
      uniqueValid = json['uniqueValid'] as int,
      matched = json['matched'] as int,
      needsConfirmation = json['needsConfirmation'] as int,
      unmatched = json['unmatched'] as int,
      invalidFragments = json['invalidFragments'] as int,
      duplicateFragments = json['duplicateFragments'] as int;

  final int catalogSize, uniqueValid, matched, needsConfirmation, unmatched;
  final int invalidFragments, duplicateFragments;
}

class AnalysisReport {
  AnalysisReport.fromJson(Map<String, dynamic> json)
    : assessment = switch (json['productAssessment']) {
        final Map<String, dynamic> value => ProductAssessment.fromJson(value),
        _ => null,
      },
      items = (json['items'] as List)
          .map((value) => AnalysisItem.fromJson(value as Map<String, dynamic>))
          .toList(growable: false),
      coverage = Coverage.fromJson(json['coverage'] as Map<String, dynamic>),
      claims = (json['claims'] as Map<String, dynamic>).map(
        (name, value) => MapEntry(
          name,
          value == 'INSUFFICIENT_EVIDENCE'
              ? ClaimStatus.insufficientEvidence
              : ClaimStatus.unknown,
        ),
      ),
      limits = (json['limits'] as List).cast<String>().toList(growable: false);

  final List<AnalysisItem> items;
  final ProductAssessment? assessment;
  final Coverage coverage;
  final Map<String, ClaimStatus> claims;
  final List<String> limits;

  /// Read original spans in source order, consuming longer spans first.
  String applyCandidate(String text, AnalysisItem item, Ingredient candidate) {
    final spans = {
      for (final entry in items)
        for (final fragment in entry.fragments)
          if (fragment.isNotEmpty) fragment,
    }.toList()..sort((a, b) => b.length.compareTo(a.length));
    final fragments = item.fragments.toSet();
    final header = RegExp(
      r'^\s*(?:(?:[i1lİ]ngred[i1lİ]ents?|[iİ][çc][iİ]ndek[iİ]ler|bileşenler|composition|inci)[ \t]*(?:[:：]|\r?\n| - )\s*)?',
      caseSensitive: false,
      unicode: true,
    );
    final output = StringBuffer();
    var offset = 0;
    while (offset < text.length) {
      final span = spans
          .where((value) => text.startsWith(value, offset))
          .firstOrNull;
      if (span == null) {
        output.write(text[offset++]);
        continue;
      }
      if (fragments.contains(span)) {
        output
          ..write(header.stringMatch(span))
          ..write(candidate.name);
      } else {
        output.write(span);
      }
      offset += span.length;
    }
    return output.toString();
  }
}

Future<AnalysisReport> analyzeLabel(String text) {
  const base = String.fromEnvironment(
    'ANALYSIS_API_URL',
    defaultValue: 'http://localhost:8080',
  );
  final client = http.Client();
  return AnalysisApi(client, base).analyze(text).whenComplete(client.close);
}

class AnalysisApi {
  const AnalysisApi(
    this.client,
    this.baseUrl, {
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client client;
  final String baseUrl;
  final Duration timeout;

  Future<AnalysisReport> analyze(String text) async {
    final base = Uri.tryParse(baseUrl);
    if (base == null ||
        !{'http', 'https'}.contains(base.scheme) ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment) {
      throw AnalysisFailure.configuration;
    }
    final uri = base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/+$'), '')}/api/v1/analysis',
    );
    try {
      final response = await client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json, application/problem+json',
            },
            body: jsonEncode({'text': text}),
          )
          .timeout(timeout);
      if ({400, 413, 422}.contains(response.statusCode)) {
        throw AnalysisFailure.invalidInput;
      }
      if (response.statusCode >= 500 || response.statusCode == 429) {
        throw AnalysisFailure.server;
      }
      if (response.statusCode != 200) throw AnalysisFailure.response;
      return AnalysisReport.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    } on TimeoutException {
      throw AnalysisFailure.timeout;
    } on http.ClientException {
      throw AnalysisFailure.connection;
    } on FormatException {
      throw AnalysisFailure.response;
    } on TypeError {
      throw AnalysisFailure.response;
    }
  }
}
