/// Uygulama sabitleri — API URL'leri, renkler, enum'lar.

class AppConstants {
  // API Base URL'leri
  static const String apiBaseUrlAndroid = 'http://192.168.1.113:8000';
  static const String apiBaseUrlIos = 'http://localhost:8000';
  static const String apiBaseUrl = apiBaseUrlAndroid; // Varsayılan: Android

  // API Endpoint'leri
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String profileEndpoint = '/profile/';
  static const String analyzeEndpoint = '/analyze';
  static const String historyEndpoint = '/profile/history';

  // Cilt Tipleri
  static const Map<String, String> skinTypes = {
    'dry': 'Kuru',
    'oily': 'Yağlı',
    'combination': 'Karma',
    'sensitive': 'Hassas',
  };

  // Cilt Tipi İkonları
  static const Map<String, String> skinTypeEmojis = {
    'dry': '🏜️',
    'oily': '💧',
    'combination': '🔄',
    'sensitive': '🌸',
  };

  // Hassasiyetler / Alerjenler
  static const List<Map<String, String>> commonAllergens = [
    {'id': 'fragrance', 'name': 'Parfüm / Koku', 'emoji': '🌺'},
    {'id': 'paraben', 'name': 'Paraben', 'emoji': '⚗️'},
    {'id': 'sulfate', 'name': 'Sülfat', 'emoji': '🧪'},
    {'id': 'alcohol', 'name': 'Alkol', 'emoji': '🍶'},
    {'id': 'silicone', 'name': 'Silikon', 'emoji': '💎'},
    {'id': 'nickel', 'name': 'Nikel', 'emoji': '🔩'},
    {'id': 'lanolin', 'name': 'Lanolin', 'emoji': '🐑'},
    {'id': 'colorant', 'name': 'Boya / Renklendirici', 'emoji': '🎨'},
    {'id': 'essential_oil', 'name': 'Esansiyel Yağ', 'emoji': '🫒'},
    {'id': 'preservative', 'name': 'Koruyucu', 'emoji': '🛡️'},
  ];

  // Cilt Rahatsızlıkları
  static const List<Map<String, String>> skinConditions = [
    {'id': 'rosacea', 'name': 'Rosacea (Gül Hastalığı)', 'emoji': '🌹'},
    {'id': 'psoriasis', 'name': 'Sedef Hastalığı', 'emoji': '🩹'},
    {'id': 'eczema', 'name': 'Egzama', 'emoji': '🤲'},
    {'id': 'acne', 'name': 'Akne', 'emoji': '😤'},
    {'id': 'dermatitis', 'name': 'Dermatit', 'emoji': '🏥'},
  ];

  // Ürün Kategorileri
  static const Map<String, String> productCategories = {
    'moisturizer': 'Nemlendirici',
    'cleanser': 'Temizleyici',
    'shampoo': 'Şampuan',
    'conditioner': 'Saç Kremi',
    'sunscreen': 'Güneş Kremi',
    'serum': 'Serum',
    'toner': 'Tonik',
    'mask': 'Maske',
    'makeup': 'Makyaj',
    'other': 'Diğer',
  };
}
