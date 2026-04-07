import 'package:cloud_firestore/cloud_firestore.dart';

class DonorModel {
  final String? id;
  final String fullName;
  final String phone;
  final String countryCode;
  final String locationAddress;
  final double locationLat;
  final double locationLng;
  final String homeDistrict;
  final String bloodGroup;
  final String pinHash;
  final bool isAvailable;
  final DateTime? lastDonatedDate;
  final DateTime? availableAfter;
  final String fcmToken;
  final DateTime registeredAt;

  DonorModel({
    this.id,
    required this.fullName,
    required this.phone,
    required this.countryCode,
    required this.locationAddress,
    required this.locationLat,
    required this.locationLng,
    required this.homeDistrict,
    required this.bloodGroup,
    required this.pinHash,
    required this.isAvailable,
    this.lastDonatedDate,
    this.availableAfter,
    required this.fcmToken,
    required this.registeredAt,
  });

  factory DonorModel.fromMap(Map<String, dynamic> map, String documentId) {
    return DonorModel(
      id: documentId,
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      countryCode: map['countryCode'] ?? '+88',
      locationAddress: map['locationAddress'] ?? '',
      locationLat: (map['locationLat'] ?? 0.0).toDouble(),
      locationLng: (map['locationLng'] ?? 0.0).toDouble(),
      homeDistrict: map['homeDistrict'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      pinHash: map['pinHash'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      lastDonatedDate: map['lastDonatedDate'] != null ? (map['lastDonatedDate'] as Timestamp).toDate() : null,
      availableAfter: map['availableAfter'] != null ? (map['availableAfter'] as Timestamp).toDate() : null,
      fcmToken: map['fcmToken'] ?? '',
      registeredAt: map['registeredAt'] != null ? (map['registeredAt'] as Timestamp).toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'countryCode': countryCode,
      'locationAddress': locationAddress,
      'locationLat': locationLat,
      'locationLng': locationLng,
      'homeDistrict': homeDistrict,
      'bloodGroup': bloodGroup,
      'pinHash': pinHash,
      'isAvailable': isAvailable,
      'lastDonatedDate': lastDonatedDate != null ? Timestamp.fromDate(lastDonatedDate!) : null,
      'availableAfter': availableAfter != null ? Timestamp.fromDate(availableAfter!) : null,
      'fcmToken': fcmToken,
      'registeredAt': Timestamp.fromDate(registeredAt),
    };
  }
}
