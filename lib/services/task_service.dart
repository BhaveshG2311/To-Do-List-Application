import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';
import 'notification_service.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final NotificationService _notificationService = NotificationService();

  CollectionReference get _taskCollection =>
      _firestore.collection('users').doc(uid).collection('tasks');

  // ADD TASK
  Future<void> addTask(TaskModel task) async {
    final docRef = await _taskCollection.add(task.toMap());
    _notificationService.scheduleNotification(
      docRef.id.hashCode,
      "Task Reminder",
      task.title,
      task.dateTime,
    );
  }

  // UPDATE TASK
  Future<void> updateTask(String id, TaskModel task) async {
    await _taskCollection.doc(id).update(task.toMap());
    _notificationService.scheduleNotification(
      id.hashCode,
      "Task Updated",
      task.title,
      task.dateTime,
    );
  }

  // ACTIVE TASKS (not trashed)
  Stream<List<TaskModel>> getActiveTasks() {
    return _taskCollection
        .where('isTrashed', isEqualTo: false)
        .where('isCompleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TaskModel.fromDoc(doc)).toList());
  }

  // COMPLETED TASKS
  Stream<List<TaskModel>> getCompletedTasks() {
    return _taskCollection
        .where('isCompleted', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TaskModel.fromDoc(doc)).toList());
  }

  // IMPORTANT TASKS
  Stream<List<TaskModel>> getImportantTasks() {
    return _taskCollection
        .where('isImportant', isEqualTo: true)
        .where('isTrashed', isEqualTo: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TaskModel.fromDoc(doc)).toList());
  }

  // TRASHED TASKS
  Stream<List<TaskModel>> getTrashedTasks() {
    return _taskCollection
        .where('isTrashed', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TaskModel.fromDoc(doc)).toList());
  }

  // COMPLETE TASK
  Future<void> completeTask(TaskModel task) async {
    final now = DateTime.now();
    final bool delayed = now.isAfter(task.dateTime);
    await _taskCollection.doc(task.id).update({
      'isCompleted': true,
      'completedAt': Timestamp.fromDate(now),
      'wasDelayed': delayed,
    });
  }

  // DELETE TASK (move to trash)
  Future<void> moveToTrash(TaskModel task) async {
    await _taskCollection.doc(task.id).update({
      'isTrashed': true,
    });
  }

  // MARK/UNMARK IMPORTANT
  Future<void> toggleImportant(TaskModel task) async {
    await _taskCollection.doc(task.id).update({
      'isImportant': !task.isImportant,
    });
  }

  // PERMANENT DELETE
  Future<void> deleteTask(String id) async {
    await _taskCollection.doc(id).delete();
  }
}