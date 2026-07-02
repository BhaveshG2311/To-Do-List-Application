import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/task_service.dart';
import '../services/auth_service.dart';
import '../models/task_model.dart';
import 'add_task_page.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskService _taskService = TaskService();
  List<TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _taskService.getActiveTasks().listen((tasks) {
      if (mounted) {
        setState(() {
          _tasks = tasks;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;

    final user = AuthService().getCurrentUser();
    final username = user?.displayName ?? "User";

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tasks"),
        backgroundColor: Colors.deepPurple,
      ),

      drawer: const AppDrawer(),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskPage()),
          );
        },
      ),

      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome $username 👋",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Active Tasks",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Task list
          Expanded(
            child: total == 0
                ? const Center(
              child: Text(
                "No active tasks yet",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: total,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                final isDelayed =
                    !task.isCompleted && task.dateTime.isBefore(DateTime.now());

                return TaskTile(
                  task: task,
                  onToggle: (value) async {
                    if (value == null) return;

                    final updatedTask = TaskModel(
                      id: task.id,
                      title: task.title,
                      description: task.description,
                      dateTime: task.dateTime,
                      isCompleted: value,
                      isImportant: task.isImportant,
                    );

                    await _taskService.completeTask(updatedTask);
                  },
                  onDelete: () async {
                    await _taskService.moveToTrash(task);
                  },
                  onImportantToggle: () async {
                    await _taskService.toggleImportant(task);
                  },
                  isDelayed: isDelayed,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final Function(bool?) onToggle;
  final VoidCallback onDelete;
  final VoidCallback onImportantToggle;
  final bool isDelayed;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onImportantToggle,
    required this.isDelayed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: isDark
            ? []
            : [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Checkbox(
          activeColor: Colors.deepPurple,
          value: task.isCompleted,
          onChanged: onToggle,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          DateFormat('dd MMM yyyy – hh:mm a').format(task.dateTime),
          style: TextStyle(
            color: isDelayed
                ? Colors.red
                : isDark
                ? Colors.grey[400]
                : Colors.grey,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Important Star
            IconButton(
              icon: Icon(
                task.isImportant ? Icons.star : Icons.star_border,
                color: task.isImportant ? Colors.amber : Colors.grey,
              ),
              onPressed: onImportantToggle,
            ),

            // Trash
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}