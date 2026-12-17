import 'package:travex/models/json_helpers.dart';

/// `seller_profiles`
class SellerProfileModel {
  final int id;
  final int userId;
  final String displayName;
  final String? sellerType;
  final String? description;
  final String? phoneContact;
  final String verificationStatus;
  final String status;
  final DateTime? verifiedAt;
  final int? verifiedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SellerProfileModel({
    required this.id,
    required this.userId,
    required this.displayName,
    this.sellerType,
    this.description,
    this.phoneContact,
    this.verificationStatus = 'pending',
    this.status = 'active',
    this.verifiedAt,
    this.verifiedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory SellerProfileModel.fromJson(Map<String, dynamic> json) => SellerProfileModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        displayName: asString(json['display_name']) ?? '',
        sellerType: asString(json['seller_type']),
        description: asString(json['description']),
        phoneContact: asString(json['phone_contact']),
        verificationStatus: asString(json['verification_status']) ?? 'pending',
        status: asString(json['status']) ?? 'active',
        verifiedAt: asDate(json['verified_at']),
        verifiedBy: asInt(json['verified_by']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'display_name': displayName,
        'seller_type': sellerType,
        'description': description,
        'phone_contact': phoneContact,
        'verification_status': verificationStatus,
        'status': status,
        'verified_at': verifiedAt?.toIso8601String(),
        'verified_by': verifiedBy,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  /// Champs acceptés par `POST` et `PUT /v1/seller-profile`.
  Map<String, dynamic> toRequest() => {
        'display_name': displayName,
        'seller_type': sellerType,
        'description': description,
        'phone_contact': phoneContact,
      };

  /// Le backend n'autorise une boutique que si le profil est `approved` et `active`.
  bool get canCreateShop =>
      verificationStatus == 'approved' && status == 'active';

  String get verificationLabel {
    switch (verificationStatus) {
      case 'approved':
        return 'Approuvé';
      case 'rejected':
        return 'Refusé';
      default:
        return 'En attente d’approbation';
    }
  }
}
