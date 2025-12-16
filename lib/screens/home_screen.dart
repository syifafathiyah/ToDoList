import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_item.dart';
import 'add_todo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _addTodo(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTodoScreen(),
      ),
    );

    if (result != null && result is Todo) {
      context.read<TodoProvider>().addTodo(result);
    }
  }

  void _editTodo(BuildContext context, Todo todo) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTodoScreen(todo: todo),
      ),
    );

    if (result != null && result is Todo) {
      context.read<TodoProvider>().updateTodo(todo.id, result);
    }
  }

  void _toggleTodo(BuildContext context, String id) {
    context.read<TodoProvider>().toggleTodo(id);
  }

  void _deleteTodo(BuildContext context, Todo todo, int originalIndex) {
    final provider = context.read<TodoProvider>();

    // Hapus todo
    provider.deleteTodo(todo.id);

    // Tampilkan Snackbar dengan Undo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${todo.title} dihapus'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            // Kembalikan todo
            provider.restoreTodo(todo, originalIndex);
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Todo todo, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Yakin ingin menghapus "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTodo(context, todo, index);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todo List'),
        backgroundColor: Colors.green,
        actions: [
          // Tampilkan jumlah tugas aktif
          Consumer<TodoProvider>(
            builder: (context, provider, child) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'Aktif: ${provider.activeTodoCount}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Consumer<TodoProvider>(
            builder: (context, provider, child) {
              return Container(
                color: Colors.green.shade700,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _FilterButton(
                      label: 'All',
                      isSelected: provider.currentFilter == TodoFilter.all,
                      onPressed: () => provider.setFilter(TodoFilter.all),
                    ),
                    _FilterButton(
                      label: 'Active',
                      isSelected: provider.currentFilter == TodoFilter.active,
                      onPressed: () => provider.setFilter(TodoFilter.active),
                    ),
                    _FilterButton(
                      label: 'Done',
                      isSelected: provider.currentFilter == TodoFilter.done,
                      onPressed: () => provider.setFilter(TodoFilter.done),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, child) {
          final todos = provider.todos;

          if (todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.currentFilter == TodoFilter.all
                        ? 'Belum ada tugas!'
                        : provider.currentFilter == TodoFilter.active
                        ? 'Tidak ada tugas aktif'
                        : 'Belum ada tugas selesai',
                    style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tekan tombol + untuk menambah',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              // Cari index asli di list lengkap untuk undo
              final originalIndex = provider.totalTodoCount - 1;

              return TodoItem(
                todo: todo,
                onToggle: () => _toggleTodo(context, todo.id),
                onDelete: () => _showDeleteDialog(context, todo, originalIndex),
                onTap: () => _editTodo(context, todo),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTodo(context),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Widget untuk tombol filter
class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const _FilterButton({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: isSelected ? Colors.green.shade900 : Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: const RoundedRectangleBorder(),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}