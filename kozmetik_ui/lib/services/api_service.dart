/// FastAPI backend ile HTTP iletişim servisi.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/user_model.dart';
import '../models/analysis_result_model.dart';
import 'auth_service.dart';

class ApiService {
  static const String _baseUrl = AppConstants.apiBaseUrl;

  /// Yetkilendirilmiş istekler için header'ları hazırla.
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ─── Auth ─────────────────────────────────────────────────────

  /// Kayıt ol — token döndürür.
  static Future<String> register(String email, String password, {String? phone}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl${AppConstants.registerEndpoint}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        if (phone != null) 'phone': phone,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final token = data['access_token'];
      await AuthService.saveToken(token);
      await AuthService.saveEmail(email);
      return token;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Kayıt başarısız');
    }
  }

  /// Giriş yap — token döndürür.
  static Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl${AppConstants.loginEndpoint}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['access_token'];
      await AuthService.saveToken(token);
      await AuthService.saveEmail(email);
      return token;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Giriş başarısız');
    }
  }

  // ─── Profil ───────────────────────────────────────────────────

  /// Kullanıcı profilini getir.
  static Future<UserModel> getProfile() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl${AppConstants.profileEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Profil alınamadı');
    }
  }

  /// Profil güncelle (cilt tipi, alerjenler).
  static Future<UserModel> updateProfile({
    String? skinType,
    List<String>? allergies,
  }) async {
    final headers = await _authHeaders();
    final body = <String, dynamic>{};
    if (skinType != null) body['skin_type'] = skinType;
    if (allergies != null) body['allergies'] = allergies;

    final response = await http.put(
      Uri.parse('$_baseUrl${AppConstants.profileEndpoint}'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Profil güncellenemedi');
    }
  }

  // ─── Analiz ───────────────────────────────────────────────────

  /// OCR metnini analiz et.
  static Future<AnalysisResultModel> analyzeIngredients(
    String scannedText, {
    String? productCategory,
    String? productName,
  }) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl${AppConstants.analyzeEndpoint}'),
      headers: headers,
      body: jsonEncode({
        'scanned_text': scannedText,
        if (productCategory != null) 'product_category': productCategory,
        if (productName != null) 'product_name': productName,
      }),
    );

    if (response.statusCode == 200) {
      return AnalysisResultModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Analiz başarısız');
    }
  }

  // ─── Geçmiş ──────────────────────────────────────────────────

  /// Tarama geçmişini getir.
  static Future<List<Map<String, dynamic>>> getScanHistory({int limit = 20}) async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl${AppConstants.historyEndpoint}?limit=$limit'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['items'] ?? []);
    } else {
      throw Exception('Geçmiş alınamadı');
    }
  }
}
