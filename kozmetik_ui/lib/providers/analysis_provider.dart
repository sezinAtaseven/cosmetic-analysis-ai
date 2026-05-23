/// Analiz sonuçları state provider'ları.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/analysis_result_model.dart';
import '../services/api_service.dart';

/// Mevcut analiz sonucu provider.
final analysisResultProvider = StateProvider<AnalysisResultModel?>((ref) => null);

/// Analiz yükleniyor mu?
final analysisLoadingProvider = StateProvider<bool>((ref) => false);

/// Tarama geçmişi provider.
final scanHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    return await ApiService.getScanHistory();
  } catch (e) {
    return [];
  }
});
