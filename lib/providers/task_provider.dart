import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import 'dart:async';

class TaskProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  bool isLoading = false;
  StreamSubscription<QuerySnapshot>? _taskSubscription;

  // Real-time Firestore listener
void listenToTasks(String userId) {
  isLoading = true;
  notifyListeners();

  debugPrint('🔍 Listening to tasks for userId: $userId');

  _taskSubscription?.cancel(); // Prevent double listeners

  _taskSubscription = _firestore
      .collection('tasks')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .listen((snapshot) {
    debugPrint('✅ TASK SNAPSHOT: ${snapshot.docs.length} docs received');
    if (snapshot.docs.isNotEmpty) {
      debugPrint('📄 First doc: ${snapshot.docs.first.data()}');
    }

    _tasks = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      debugPrint('🧩 Task Data: $data');
      return TaskModel.fromMap(data);
    }).toList();

    isLoading = false;
    notifyListeners();
  }, onError: (e) {
    debugPrint('❌ Error listening to tasks: $e');
    isLoading = false;
    notifyListeners();
  });
  // Stop showing loader immediately while waiting for first event
  isLoading = false;
  notifyListeners();
}


  // Add a task
  Future<void> addTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).set(task.toMap());
    } catch (e) {
      debugPrint('Error adding task: $e');
      rethrow;
    }
  }

  // Update a task
  Future<void> updateTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).update(task.toMap());
    } catch (e) {
      debugPrint('Error updating task: $e');
      rethrow;
    }
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }

  // Stop listening (e.g., on logout)
  void disposeListener() {
    _taskSubscription?.cancel();
    _taskSubscription = null;
  }

  @override
  void dispose() {
    disposeListener();
    super.dispose();
  }
}
