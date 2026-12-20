import 'package:cloud_firestore/cloud_firestore.dart';

class AdopationModel {
  String? id;
  String? userId;
  String? ownerName;
  String name;
  String animalType;
  String breed;
  String age;
  String gender;
  bool isVaccinated;
  String location;
  String about;
  String phone;
  String imageUrl; // الصورة كنص base64
  String status;
  Timestamp? createdAt;

  AdopationModel({
    this.id,
    this.userId,
    this.ownerName,
    required this.name,
    required this.animalType,
    required this.breed,
    required this.age,
    required this.gender,
    required this.isVaccinated,
    required this.location,
    required this.about,
    required this.phone,
    required this.imageUrl,
    this.status = 'Available',
    this.createdAt,
  });

  factory AdopationModel.fromFirestore(Map<String, dynamic> data) {
    return AdopationModel(
      id: data['id'],
      userId: data['userId'],
      ownerName: data['ownerName'],
      name: data['name'] ?? '',
      animalType: data['animalType'] ?? '',
      breed: data['breed'] ?? '',
      age: data['age'] ?? '',
      gender: data['gender'] ?? '',
      isVaccinated: data['isVaccinated'] ?? false,
      location: data['location'] ?? '',
      about: data['about'] ?? '',
      phone: data['phone'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      status: data['status'] ?? 'Available',
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'ownerName': ownerName,
      'name': name,
      'animalType': animalType,
      'breed': breed,
      'age': age,
      'gender': gender,
      'isVaccinated': isVaccinated,
      'location': location,
      'about': about,
      'phone': phone,
      'imageUrl': imageUrl,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
