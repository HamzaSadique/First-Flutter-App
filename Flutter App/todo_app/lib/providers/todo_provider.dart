import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/api_service.dart';

class TodoProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Todo> _todos = []; // List of todos
  bool _isLoading = false; // Loading state
  String? _error; // Error message

  // Getters
  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered lists
  List<Todo> get pendingTodos =>
      _todos.where((todo) => !todo.completed).toList();

  List<Todo> get completedTodos =>
      _todos.where((todo) => todo.completed).toList();

  // ========== FETCH ALL TODOS ==========
  Future<void> fetchTodos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/todos');
      final List<dynamic> todoList = response['data'] ?? [];

      _todos = todoList.map((todo) => Todo.fromJson(todo)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== CREATE TODO ==========
  Future<bool> createTodo({
    required String title,
    required String description,
    required String priority,
  }) async {
    try {
      final response = await _apiService.post('/todos', {
        'title': title,
        'description': description,
        'priority': priority,
      });

      final newTodo = Todo.fromJson(response['data']['todo']);
      _todos.insert(0, newTodo); // Add at top (newest first)
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ========== UPDATE TODO ==========
  Future<bool> updateTodo(String id, Map<String, dynamic> updates) async {
    try {
      final response = await _apiService.put('/todos/$id', updates);
      final updatedTodo = Todo.fromJson(response['data']['todo']);

      final index = _todos.indexWhere((todo) => todo.id == id);
      if (index != -1) {
        _todos[index] = updatedTodo;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ========== TOGGLE COMPLETE ==========
  Future<void> toggleTodo(String id) async {
    try {
      await _apiService.patch('/todos/$id/toggle');

      // Update UI immediately (optimistic update)
      final index = _todos.indexWhere((todo) => todo.id == id);
      if (index != -1) {
        _todos[index] = _todos[index].copyWith(
          completed: !_todos[index].completed,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      await fetchTodos(); // Refresh on error
    }
  }

  // ========== DELETE TODO ==========
  Future<bool> deleteTodo(String id) async {
    try {
      await _apiService.delete('/todos/$id');
      _todos.removeWhere((todo) => todo.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}