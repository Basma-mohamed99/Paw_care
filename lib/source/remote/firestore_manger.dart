import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/adopation_model.dart';
import '../../../models/rescue_model.dart';
import '../../../models/user_model.dart';

class FirestoreManger {
  // ====================== Users ======================

  static CollectionReference<UserModel> addUserCollection() {
    return FirebaseFirestore.instance
        .collection('users')
        .withConverter<UserModel>(
      fromFirestore: (snapshot, options) {
        final data = snapshot.data();
        return UserModel.fromFirestore(data!);
      },
      toFirestore: (user, options) {
        return user.toFirestore();
      },
    );
  }

  static Future<void> adduser(UserModel user) async {
    final collection = addUserCollection();
    final doc = collection.doc(user.id);
    await doc.set(user);
  }

  static Future<UserModel?> getuser(String userId) async {
    final collection = addUserCollection();
    final doc = collection.doc(userId);
    final snapshot = await doc.get();
    return snapshot.data();
  }

  /// Stream ليوزر واحد (بيتحدث لوحده لما بياناته تتغير)
  static Stream<UserModel?> streamUser(String userId) {
    return addUserCollection()
        .doc(userId)
        .snapshots()
        .map((snapshot) => snapshot.data());
  }

  // ====================== Rescue ======================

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

  static Future<List<RescueModel>> getAllRescued() async {
    final querySnapshot = await addRescuedPostCollection().get();
    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }

  /// Stream لكل بوستات الـ Rescue
  static Stream<List<RescueModel>> streamAllRescued() {
    return addRescuedPostCollection()
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  static Future<void> deleteRescuePost(String id) async {
    await addRescuedPostCollection().doc(id).delete();
  }

  // ====================== Adoption ======================

  static CollectionReference<AdopationModel> addAdoptionCollection() {
    return FirebaseFirestore.instance
        .collection("Adoption")
        .withConverter<AdopationModel>(
      fromFirestore: (snapshot, options) {
        final data = snapshot.data()!;
        final adoption = AdopationModel.fromFirestore(data);
        adoption.id = snapshot.id;
        return adoption;
      },
      toFirestore: (adoption, options) {
        return adoption.toFirestore();
      },
    );
  }

  static Future<void> addAdoption(AdopationModel adoption) async {
    final collection = addAdoptionCollection();
    final docRef = collection.doc();
    adoption.id = docRef.id;
    await docRef.set(adoption);
  }

  static Future<List<AdopationModel>> getAllAdopation() async {
    final querySnapshot = await addAdoptionCollection().get();
    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }

  static Future<List<AdopationModel>> getTypeAdopation(String type) async {
    final querySnapshot = await addAdoptionCollection()
        .where("animalType", isEqualTo: type)
        .get();
    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }

  /// Stream لكل بوستات الـ Adoption
  static Stream<List<AdopationModel>> streamAllAdoption() {
    return addAdoptionCollection()
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Stream لبوستات الـ Adoption حسب نوع الحيوان
  static Stream<List<AdopationModel>> streamTypeAdoption(String type) {
    return addAdoptionCollection()
        .where("animalType", isEqualTo: type)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  static Future<void> deleteAdoptionPost(String id) async {
    await addAdoptionCollection().doc(id).delete();
  }
}