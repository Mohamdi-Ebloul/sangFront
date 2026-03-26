import 'package:equatable/equatable.dart';
import 'user_model.dart';

/// Blood type choices
enum BloodType {
  aPos('A+'),
  aNeg('A-'),
  bPos('B+'),
  bNeg('B-'),
  abPos('AB+'),
  abNeg('AB-'),
  oPos('O+'),
  oNeg('O-');

  final String value;
  const BloodType(this.value);

  static BloodType fromString(String value) {
    return BloodType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => BloodType.oPos,
    );
  }
}

/// Donor profile model
class DonorModel extends Equatable {
  final int id;
  final UserModel user;
  final String bloodType;
  final String? dateNaissance;
  final String? lastDonationDate;
  final bool isEligible;
  final String restrictionReason;

  const DonorModel({
    required this.id,
    required this.user,
    required this.bloodType,
    this.lastDonationDate,
      this.dateNaissance,
    required this.isEligible,
    required this.restrictionReason,
  });

  /// Factory constructor to create DonorModel from JSON
  factory DonorModel.fromJson(Map<String, dynamic> json) {
    return DonorModel(
      id: json['id'] as int,
      user: UserModel.fromJson(json['user']),
      bloodType: json['blood_type'] as String,
      lastDonationDate: json['last_donation_date'] as String?,
      dateNaissance: json['date_naissance'] as String?,
      isEligible: json['is_eligible'] as bool? ?? true,
      restrictionReason: json['restriction_reason'] as String? ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'blood_type': bloodType,
      'last_donation_date': lastDonationDate,
      'date_naissance': dateNaissance,
      'is_eligible': isEligible,
      'restriction_reason': restrictionReason,
    };
  }

  /// Get blood type as enum
  BloodType getBloodTypeEnum() => BloodType.fromString(bloodType);

  @override
  List<Object?> get props => [
        id,
        user,
        bloodType,
        lastDonationDate,
        dateNaissance,
        isEligible,
        restrictionReason,
      ];
}
