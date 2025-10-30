import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class CategoryProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  List<CategoryModel> categories = [];
  bool isLoading = false;
  String? error;

  /// Streams all categories for the user, updates on change
  void listenToCategories(String userId) {
    _firestore.streamCategories(userId).listen((data) {
      categories = data;
      notifyListeners();
    });
  }

  Future<void> addCategory(CategoryModel cat) async {
    _start();
    try {
      await _firestore.addCategory(cat);
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  void _start() {
    isLoading = true;
    error = null;
    notifyListeners();
  }

  void _end() {
    isLoading = false;
    notifyListeners();
  }
}
