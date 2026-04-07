import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String? id;
  final String requesterName;
  final String requesterPhone;
  final String donorId;
  final String bloodGroup;
  final String locationAddress;
  final double locationLat;
  final double locationLng;
  final String status; // 'pending' | 'accepted' | 'cancelled'
  final String? cancellationReason;
  final DateTime timestamp;

  BloodRequestModel({
    this.id,
    required this.requesterName,
    required this.requesterPhone,
    required this.donorId,
    required this.bloodGroup,
    required this.locationAddress,
    required this.locationLat,
    required this.locationLng,
    required this.status,
    this.cancellationReason,
    required this.timestamp,
  });

  factory BloodRequestModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BloodRequestModel(
      id: documentId,
      requesterName: map['requesterName'] ?? '',
      requesterPhone: map['requesterPhone'] ?? '',
      donorId: map['donorId'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      locationAddress: map['locationAddress'] ?? '',
      locationLat: (map['locationLat'] ?? 0.0).toDouble(),
      locationLng: (map['locationLng'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      cancellationReason: map['cancellationReason'],
      timestamp: map['timestamp'] != null ? (map['timestamp'] as Timestamp).toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requesterName': requesterName,
      'requesterPhone': requesterPhone,
      'donorId': donorId,
      'bloodGroup': bloodGroup,
      'locationAddress': locationAddress,
      'locationLat': locationLat,
      'locationLng': locationLng,
      'status': status,
      'cancellationReason': cancellationReason,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
