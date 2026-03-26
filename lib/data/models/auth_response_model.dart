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

  /// Factory constructor to create AuthResponseModel from JSON
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      user: UserModel.fromJson(json['user']),
      donor: json['donor'] != null
          ? DonorModel.fromJson(json['donor'] as Map<String, dynamic>)
          : null,
      accessToken: json['access'] as String,
      refreshToken: json['refresh'] as String,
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
