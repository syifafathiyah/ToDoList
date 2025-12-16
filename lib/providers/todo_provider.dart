import 'package:flutter/material.dart';
import '../models/todo.dart';

enum TodoFilter { all, active, done }

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;

  // Getter untuk todos berdasarkan filter
  List<Todo> get todos {
    switch (_currentFilter) {
      case TodoFilter.active:
        return _todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.done:
        return _todos.where((todo) => todo.isCompleted).toList();
      case TodoFilter.all:
      default:
        return _todos;
    }
  }

  // Getter untuk filter saat ini
  TodoFilter get currentFilter => _currentFilter;

  // Getter untuk jumlah tugas aktif
  int get activeTodoCount {
    return _todos.where((todo) => !todo.isCompleted).length;
  }

  // Getter untuk total todos
  int get totalTodoCount => _todos.length;

  // Tambah todo
  void addTodo(Todo todo) {
    _todos.add(todo);
    notifyListeners();
  }

  // Update todo
  void updateTodo(String id, Todo updatedTodo) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index] = updatedTodo;
      notifyListeners();
    }
  }

  // Toggle completed
  void toggleTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].toggleCompleted();
      notifyListeners();
    }
  }

  // Hapus todo
  void deleteTodo(String id) {
    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
  }

  // Ganti filter
  void setFilter(TodoFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  // Restore todo (untuk undo)
  void restoreTodo(Todo todo, int index) {
    _todos.insert(index, todo);
    notifyListeners();
  }
}