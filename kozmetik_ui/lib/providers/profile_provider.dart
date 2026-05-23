/// Cilt profili state provider'ları.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

/// Cilt tipi provider.
final skinTypeProvider = StateProvider<String?>((ref) => null);

/// Alerjen listesi provider.
final allergiesProvider = StateProvider<List<String>>((ref) => []);

/// Profil güncelleme fonksiyonu.
Future<bool> updateUserProfile({
  required String skinType,
  required List<String> allergies,
}) async {
  try {
    await ApiService.updateProfile(
      skinType: skinType,
      allergies: allergies,
    );
    return true;
  } catch (e) {
    return false;
  }
}
