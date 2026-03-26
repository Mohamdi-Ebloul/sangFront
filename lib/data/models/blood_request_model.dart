import 'package:equatable/equatable.dart';
import 'user_model.dart';

/// Blood request status
enum RequestStatus {
  pending('pending'),
  completed('completed');

  final String value;
  const RequestStatus(this.value);

  static RequestStatus fromString(String value) {
    return RequestStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => RequestStatus.pending,
    );
  }
}

/// Blood request model
class BloodRequestModel extends Equatable {
  final int id;
  final String patientName;
  final String bloodType;
  final String wilaya;
  final String hospital;
  final String status;
  final String createdAt;
  final UserModel? requestedBy;

  const BloodRequestModel({
    required this.id,
    required this.patientName,
    required this.bloodType,
    required this.wilaya,
    required this.hospital,
    required this.status,
    required this.createdAt,
    this.requestedBy,
  });

  /// Factory constructor to create BloodRequestModel from JSON
  factory BloodRequestModel.fromJson(Map<String, dynamic> json) {
    return BloodRequestModel(
      id: json['id'] as int,
      patientName: json['patient_name'] as String,
      bloodType: json['blood_type'] as String,
      wilaya: json['wilaya'] as String,
      hospital: json['hospital'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] as String,
      requestedBy: json['requested_by'] != null
          ? UserModel.fromJson(json['requested_by'])
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient_name': patientName,
      'blood_type': bloodType,
      'wilaya': wilaya,
      'hospital': hospital,
      'status': status,
      'created_at': createdAt,
      'requested_by': requestedBy?.toJson(),
    };
  }

  /// Get status as enum
  RequestStatus getStatusEnum() => RequestStatus.fromString(status);

  /// Check if request is pending
  bool isPending() => status == 'pending';

  @override
  List<Object?> get props => [
        id,
        patientName,
        bloodType,
        wilaya,
        hospital,
        status,
        createdAt,
        requestedBy,
      ];
}
