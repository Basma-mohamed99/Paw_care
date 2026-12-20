import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/adopation_model.dart';
import '../../../models/rescue_model.dart';
import '../../../models/user_model.dart';

class FirestoreManger {
  static CollectionReference<UserModel> addUserCollection() {
    var collection = FirebaseFirestore.instance.collection('users').withConverter<UserModel>(
      fromFirestore: (snapshot, options) {
        var data = snapshot.data();
        return UserModel.fromFirestore(data!);
      },
      toFirestore: (user, options) {
        return user.toFirestore();
      },
    );
    return collection;
  }

  static adduser(UserModel user) async {
    var collection = addUserCollection();
    var doc = collection.doc(user.id);
    await doc.set(user);
  }

  static getuser(String userId) async {
    var collection = addUserCollection();
    var doc = collection.doc(userId);
    var snapshot = await doc.get();
    return snapshot.data();
  }

  static CollectionReference<RescueModel> addRescuedPostCollection() {
    return FirebaseFirestore.instance
        .collection("Rescue")
        .withConverter<RescueModel>(
      fromFirestore: (snapshot, options) {
        final data = snapshot.data()!;
        final rescue = RescueModel.fromFirestore(data);

        rescue.id = snapshot.id; // أهم سطر

        return rescue;
      },
      toFirestore: (rescue, options) {
        return rescue.toFirestore();
      },
    );
  }
  static Future<void> addRescue(RescueModel rescue) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('User is not logged in');
    }

    // حفظ Firebase UID لصاحب البوست
    rescue.userId = currentUser.uid;

    final collection = addRescuedPostCollection();
    final docRef = collection.doc();

    rescue.id = docRef.id;

    await docRef.set(rescue);
  }

  static CollectionReference<AdopationModel> addAdoptionCollection() {
    var collection = FirebaseFirestore.instance.collection("Adoption").withConverter<AdopationModel>(
      fromFirestore: (snapshot, options) {
        var data = snapshot.data();
        return AdopationModel.fromFirestore(data!);
      },
      toFirestore: (adoption, options) {
        return adoption.toFirestore();
      },
    );
    return collection;
  }

  static Future<void> addAdoption(AdopationModel adoption) async {
    var collection = addAdoptionCollection();
    var docRef = collection.doc();
    adoption.id = docRef.id;
    await docRef.set(adoption);
  }

  static Future<List<AdopationModel>> getAllAdopation() async {
    var collection = addAdoptionCollection();

    var querySnapshot = await collection.get();

    List<AdopationModel> adopationList = querySnapshot.docs
        .map<AdopationModel>((document) => document.data())
        .toList();

    print("Events Count: ${adopationList.length}");

    return adopationList;
  }
  static Future<List<RescueModel>> getAllRescued() async {
    var collection = addRescuedPostCollection();

    var querySnapshot = await collection.get();

    List<RescueModel> rescueList = querySnapshot.docs
        .map<RescueModel>((document) => document.data())
        .toList();
    for (var rescue in rescueList) {
      print('Rescue ID: ${rescue.id}');
    }

    print("Events Count: ${rescueList.length}");

    return rescueList;
  }
  static Future<List<AdopationModel>> getTypeAdopation(String type) async {
    var collection = addAdoptionCollection().where("animalType", isEqualTo: type);

    var querySnapshot = await collection.get();

    List<AdopationModel> adopationList = querySnapshot.docs
        .map<AdopationModel>((document) => document.data())
        .toList();

    print("Events Count: ${adopationList.length}");

    return adopationList;
  }
  static Future<void> deleteRescuePost  (String id)async{
    await addRescuedPostCollection().doc(id).delete();
  }
  static Future<void> deleteAdoptionPost  (String id)async{
    await addAdoptionCollection().doc(id).delete();
  }
}
