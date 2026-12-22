import 'package:cloud_firestore/cloud_firestore.dart';

class RescueModel {
  String? id;
  String? userId;
  String? reporterName;
  String? animalType;
  String? description;
  String? urgency;
  String? status;
  double? latitude;
  double? longitude;
  String? phone;
  String? imageUrl;
  Timestamp? createdAt;

  RescueModel({
    this.id,
    this.userId,
    this.reporterName,
    this.animalType,
    this.description,
    this.urgency,
    this.status,
    this.latitude,
    this.longitude,
    this.phone,
    this.imageUrl,
    this.createdAt,
  });

  RescueModel.fromFirestore(Map<String, dynamic> data) {
    id = data['id'];
    userId = data['userId'];
    reporterName = data['reporterName'];
    animalType = data['animalType'];
    description = data['description'];
    urgency = data['urgency'];
    status = data['status'];
    latitude = (data['latitude'] as num?)?.toDouble();
    longitude = (data['longitude'] as num?)?.toDouble();
    phone = data['phone'];
    imageUrl = data['imageUrl'];
    createdAt = data['createdAt'];
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'reporterName': reporterName,
      'animalType': animalType,
      'description': description,
      'urgency': urgency,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
    };
  }
}