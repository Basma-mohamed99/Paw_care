import 'package:flutter/material.dart';

// عدّل المسارات حسب مكان الملف عندك
import '../models/rescue_model.dart';
import '../source/remote/firestore_manger.dart';

class RescueProvider extends ChangeNotifier {
  List<RescueModel> rescues = [];
  bool isLoading = false;
  String? error;

  // بيبقى true لما يحصل Create أو Delete، علشان الشاشة تحمّل الداتا تاني
  bool needsRefresh = false;

  // تحميل كل البلاغات من Firestore
  Future<void> loadRescues() async {
    if (isLoading) return; // يمنع تحميلين مع بعض
    needsRefresh = false; // الـ flag يرجع false أول ما نبدأ
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final list = await FirestoreManger.getAllRescued();
      // الأحدث الأول
      list.sort((a, b) {
        final ta = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final tb = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return tb.compareTo(ta);
      });
      rescues = list;
    } catch (e) {
      error = e.toString();
      debugPrint('LOAD RESCUES ERROR: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // إضافة بلاغ
  Future<void> addRescue(RescueModel rescue) async {
    await FirestoreManger.addRescue(rescue);
    needsRefresh = true; // علّم إن فيه تغيير
    notifyListeners();
  }

  // حذف بلاغ
  Future<void> deleteRescue(String id) async {
    await FirestoreManger.deleteRescuePost(id);
    needsRefresh = true;
    notifyListeners();
  }
}
