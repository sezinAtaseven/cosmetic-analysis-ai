/// Kullanıcı veri modeli.

class UserModel {
  final int? id;
  final String email;
  final String? phone;
  final String? skinType;
  final List<String> allergies;
  final String? token;

  UserModel({
    this.id,
    required this.email,
    this.phone,
    this.skinType,
    this.allergies = const [],
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'] ?? '',
      phone: json['phone'],
      skinType: json['skin_type'],
      allergies: List<String>.from(json['allergies'] ?? []),
      token: json['access_token'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'phone': phone,
    'skin_type': skinType,
    'allergies': allergies,
  };

  UserModel copyWith({
    int? id,
    String? email,
    String? phone,
    String? skinType,
    List<String>? allergies,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      skinType: skinType ?? this.skinType,
      allergies: allergies ?? this.allergies,
      token: token ?? this.token,
    );
  }
}
