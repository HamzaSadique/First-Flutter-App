import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_card.dart';
import 'login_screen.dart';
import 'add_todo_screen.dart';
import 'edit_todo_screen.dart';
import '../models/todo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'all'; // 'all', 'pending', 'completed'

  @override
  void initState() {
    super.initState();
    // Fetch todos when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoProvider>().fetchTodos();
    });
  }

  // Get filtered todos
  List<Todo> _getFilteredTodos(TodoProvider provider) {
    switch (_filter) {
      case 'pending':
        return provider.pendingTodos;
      case 'completed':
        return provider.completedTodos;
      default:
        return provider.todos;
    }
  }

  // Logout handler
  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final todoProvider = context.watch<TodoProvider>();
    final filteredTodos = _getFilteredTodos(todoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todos'),
        automaticallyImplyLeading: false,
        actions: [
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // User info
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              children: [
                const Icon(Icons.person, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Welcome, ${authProvider.user?.name ?? "User"}!',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Completed', 'completed'),
              ],
            ),
          ),

          // Stats
          if (todoProvider.todos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatChip('Total', todoProvider.todos.length, Colors.blue),
                  _buildStatChip('Pending', todoProvider.pendingTodos.length, Colors.orange),
                  _buildStatChip('Done', todoProvider.completedTodos.length, Colors.green),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Todo list
          Expanded(
            child: todoProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredTodos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.task_alt, size: 80, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'No ${_filter == 'all' ? '' : _filter} todos',
                              style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => todoProvider.fetchTodos(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredTodos.length,
                          itemBuilder: (context, index) {
                            final todo = filteredTodos[index];
                            return TodoCard(
                              todo: todo,
                              onToggle: () => todoProvider.toggleTodo(todo.id),
                              onEdit: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditTodoScreen(todo: todo),
                                  ),
                                );
                              },
                              onDelete: () async {
                                // Show confirmation dialog
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Todo'),
                                    content: const Text('Are you sure?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  todoProvider.deleteTodo(todo.id);
                                }
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      // Add todo button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTodoScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Filter chip widget
  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => setState(() => _filter = value),
      selectedColor: Colors.blue[100],
    );
  }

  // Stat chip widget
  Widget _buildStatChip(String label, int count, Color color) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: color.withOpacity(0.2),
        radius: 12,
        child: Text(
          count.toString(),
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
        ),
      ),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}