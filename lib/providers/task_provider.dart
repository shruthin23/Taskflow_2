import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  String _searchQuery = '';

  List<Task> get tasks => _filteredTasks.isEmpty ? _tasks : _filteredTasks;
  List<Task> get allTasks => _tasks;
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.status == 'Completed').length;
  int get inProgressTasks =>
      _tasks.where((t) => t.status == 'In Progress').length;
  int get pendingTasks => _tasks.where((t) => t.status == 'Pending').length;

  TaskProvider() {
    _initializeWithSampleData();
    loadTasks();
  }

  // Initialize with sample data (for demo purposes)
  void _initializeWithSampleData() {
    _tasks = [
      Task(
        id: '1',
        title: 'Design Mobile App',
        description: 'Create UI mockups',
        priority: 'High',
        difficulty: 'Medium',
        status: 'In Progress',
      ),
      Task(
        id: '2',
        title: 'Review Pull Requests',
        description: 'Code review for features',
        priority: 'Medium',
        difficulty: 'Easy',
        status: 'Pending',
      ),
      Task(
        id: '3',
        title: 'Update Documentation',
        description: 'Write API docs',
        priority: 'Low',
        difficulty: 'Easy',
        status: 'Completed',
      ),
      Task(
        id: '4',
        title: 'Implement Payment Gateway',
        description: 'Integrate Stripe',
        priority: 'High',
        difficulty: 'Hard',
        status: 'In Progress',
      ),
      Task(
        id: '5',
        title: 'Setup CI/CD Pipeline',
        description: 'GitHub Actions',
        priority: 'Medium',
        difficulty: 'Hard',
        status: 'Pending',
      ),
    ];
  }

  /// Load tasks from SharedPreferences
  Future<void> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString('tasks');

      if (tasksJson != null) {
        final List<dynamic> decoded = jsonDecode(tasksJson);
        _tasks = decoded
            .map((item) => Task.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }
  }

  /// Save tasks to SharedPreferences
  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('tasks', tasksJson);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }

  /// Add a new task
  Future<void> addTask({
    required String title,
    required String description,
    required String priority,
    required String difficulty,
    DateTime? dueDate,
  }) async {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      priority: priority,
      difficulty: difficulty,
      dueDate: dueDate,
      status: 'Pending',
    );

    _tasks.add(newTask);
    await _saveToPrefs();
    notifyListeners();
  }

  /// Delete a task by ID
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveToPrefs();
    notifyListeners();
  }

  /// Toggle task status (Pending -> In Progress -> Completed -> Pending)
  Future<void> toggleTaskStatus(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      String newStatus;

      switch (task.status) {
        case 'Pending':
          newStatus = 'In Progress';
          break;
        case 'In Progress':
          newStatus = 'Completed';
          break;
        case 'Completed':
          newStatus = 'Pending';
          break;
        default:
          newStatus = 'Pending';
      }

      _tasks[taskIndex] = task.copyWith(status: newStatus);
      await _saveToPrefs();
      notifyListeners();
    }
  }

  /// Search tasks by query
  void searchTasks(String query) {
    _searchQuery = query.toLowerCase();

    if (_searchQuery.isEmpty) {
      _filteredTasks = [];
    } else {
      _filteredTasks = _tasks
          .where(
            (task) =>
                task.title.toLowerCase().contains(_searchQuery) ||
                task.description.toLowerCase().contains(_searchQuery),
          )
          .toList();
    }

    notifyListeners();
  }

  /// Filter tasks by status
  void filterTasksByStatus(String filter) {
    if (filter == 'All') {
      _filteredTasks = [];
    } else {
      _filteredTasks = _tasks.where((task) => task.status == filter).toList();
    }

    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    _filteredTasks = [];
    notifyListeners();
  }

  /// Get tasks by status
  List<Task> getTasksByStatus(String status) {
    return _tasks.where((task) => task.status == status).toList();
  }
}
