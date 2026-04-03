import 'package:equatable/equatable.dart';
import 'donor_model.dart';
import 'user_model.dart';

/// Authentication response containing user and tokens
class AuthResponseModel extends Equatable {
  final UserModel user;
  final DonorModel? donor;
  final String accessToken;
  final String refreshToken;

  const AuthResponseModel({
    required this.user,
    this.donor,
    required this.accessToken,
    required this.refreshToken,
  });

  static String _parseString(dynamic value, {String fallback = ''}) {
    if (value is String) {
      return value;
    }
    return fallback;
  }

  /// Factory constructor to create AuthResponseModel from JSON
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AuthResponseModel(
      user: UserModel.fromJson(userJson),
      donor: json['donor'] != null
          ? DonorModel.fromJson(json['donor'] as Map<String, dynamic>)
          : null,
      accessToken: _parseString(json['access']),
      refreshToken: _parseString(json['refresh']),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'donor': donor?.toJson(),
      'access': accessToken,
      'refresh': refreshToken,
    };
  }

  @override
  List<Object?> get props => [user, donor, accessToken, refreshToken];
}
