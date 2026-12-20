import 'package:cloud_firestore/cloud_firestore.dart';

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
    var collection = FirebaseFirestore.instance.collection("Rescue").withConverter<RescueModel>(
      fromFirestore: (snapshot, options) {
        var data = snapshot.data();
        return RescueModel.fromFirestore(data!);
      },
      toFirestore: (rescue, options) {
        return rescue.toFirestore();
      },
    );
    return collection;
  }

  static Future<void> addRescue(RescueModel rescue) async {
    // كان بيستخدم addUserCollection (collection اليوزر) بالغلط
    var collection = addRescuedPostCollection();
    await collection.add(rescue); // Firestore بيعمل id تلقائي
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
    var doc = collection.doc(); // id تلقائي
    adoption.id = doc.id;       // نخزنه جوه الدوكيومنت كمان
    await doc.set(adoption);
  }
}
