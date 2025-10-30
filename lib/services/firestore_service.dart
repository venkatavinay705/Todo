import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';
import '../models/category_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Adds a user to Firestore
  Future<void> addUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Gets a user stream
  Stream<UserModel> streamUser(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((snap) => UserModel.fromMap(snap.data() as Map<String, dynamic>));

  /// Adds a new task
  Future<void> addTask(TaskModel task) async {
    try {
      await _db.collection('tasks').doc(task.id).set(task.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Updates a task
  Future<void> updateTask(TaskModel task) async {
    try {
      await _db.collection('tasks').doc(task.id).update(task.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Deletes a task
  Future<void> deleteTask(String taskId) async {
    try {
      await _db.collection('tasks').doc(taskId).delete();
    } catch (e) {
      rethrow;
    }
  }

  /// Streams all tasks for a user
  Stream<List<TaskModel>> streamTasks(String userId) =>
      _db.collection('tasks').where('userId', isEqualTo: userId).orderBy('dueDate').snapshots().map(
            (snap) => snap.docs.map((d) => TaskModel.fromMap(d.data() as Map<String, dynamic>)).toList(),
          );

  /// Streams filtered tasks for a user
  Stream<List<TaskModel>> streamFilteredTasks(String userId, {bool? completed, DateTime? day}) {
    Query query = _db.collection('tasks').where('userId', isEqualTo: userId);
    if (completed != null) query = query.where('isCompleted', isEqualTo: completed);
    if (day != null) {
      final start = Timestamp.fromDate(DateTime(day.year, day.month, day.day));
      final end = Timestamp.fromDate(DateTime(day.year, day.month, day.day, 23, 59, 59));
      query = query.where('dueDate', isGreaterThanOrEqualTo: start).where('dueDate', isLessThanOrEqualTo: end);
    }
    query = query.orderBy('dueDate');
    return query.snapshots().map((snap) => snap.docs.map((d) => TaskModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  /// Adds a category
  Future<void> addCategory(CategoryModel cat) async {
    try {
      await _db.collection('categories').doc(cat.id).set(cat.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Streams categories for a user
  Stream<List<CategoryModel>> streamCategories(String userId) =>
      _db.collection('categories').where('userId', isEqualTo: userId).snapshots().map(
            (snap) => snap.docs.map((d) => CategoryModel.fromMap(d.data() as Map<String, dynamic>)).toList(),
          );
}
