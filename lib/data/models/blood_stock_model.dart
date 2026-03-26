import 'package:equatable/equatable.dart';

/// Blood stock model representing blood inventory
class BloodStockModel extends Equatable {
  final int id;
  final String bloodType;
  final int quantity;
  final String lastUpdated;

  const BloodStockModel({
    required this.id,
    required this.bloodType,
    required this.quantity,
    required this.lastUpdated,
  });

  /// Factory constructor to create BloodStockModel from JSON
  factory BloodStockModel.fromJson(Map<String, dynamic> json) {
    return BloodStockModel(
      id: json['id'] as int,
      bloodType: json['blood_type'] as String,
      quantity: json['quantity'] as int? ?? 0,
      lastUpdated: json['last_updated'] as String,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'blood_type': bloodType,
      'quantity': quantity,
      'last_updated': lastUpdated,
    };
  }

  @override
  List<Object?> get props => [id, bloodType, quantity, lastUpdated];
}
