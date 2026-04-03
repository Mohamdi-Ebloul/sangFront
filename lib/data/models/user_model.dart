import 'package:equatable/equatable.dart';

/// User model representing an authenticated user
class UserModel extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String? dateNaissance;
  final String wilaya;
  final String? deviceToken;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.dateNaissance,
    required this.wilaya,
    this.deviceToken,
  });

  static int _parseId(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  /// Factory constructor to create UserModel from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _parseId(json['id']),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      dateNaissance: json['date_naissance'] as String?,
      wilaya: json['wilaya'] as String? ?? '',
      deviceToken: json['device_token'] as String?,
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'date_naissance': dateNaissance,
      'wilaya': wilaya,
      'device_token': deviceToken,
    };
  }

  /// Create a copy of UserModel with modified fields
  UserModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? dateNaissance,
    String? wilaya,
    String? deviceToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      wilaya: wilaya ?? this.wilaya,
      deviceToken: deviceToken ?? this.deviceToken,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        dateNaissance,
        wilaya,
        deviceToken,
      ];
}
