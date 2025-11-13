import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/local_storage.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Task> _tasks = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    loadData();
  }

  Future<void> loadData() async {
    _tasks = await LocalStorage.loadTasks();
    setState(() {});
  }

  Future<void> addTask(String title, String desc) async {
    if (title.trim().isEmpty) return;

    final newTask = Task(
      title: title.trim(),
      description: desc.trim().isEmpty ? 'No description' : desc.trim(),
      date: DateTime.now().toString(),
    );

    setState(() {
      _tasks.add(newTask);
    });
    await LocalStorage.saveTasks(_tasks);
  }

  Future<void> toggleTask(int index) async {
    setState(() {
      _tasks[index].done = !_tasks[index].done;
    });
    await LocalStorage.saveTasks(_tasks);
  }

  Future<void> deleteTask(Task task) async {
    setState(() {
      _tasks.remove(task);
    });
    await LocalStorage.saveTasks(_tasks);
  }

  void showAddTaskDialog() {
    _titleController.clear();
    _descController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: "Task Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                hintText: "Description ",
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await addTask(_titleController.text, _descController.text);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTasks = _tasks.where((t) => !t.done).toList();
    final completedTasks = _tasks.where((t) => t.done).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "!! Home Screen !!",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(text: "Active"),
            Tab(text: "Completed"),
          ],
        ),
        actions: [
          Row(
            children: [
              const Icon(Icons.light_mode, size: 18),
              Switch(value: widget.isDark, onChanged: widget.onThemeChanged),
              const Icon(Icons.dark_mode, size: 18),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent.shade200,
        onPressed: showAddTaskDialog,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTaskList(activeTasks), _buildTaskList(completedTasks)],
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text("No tasks yet", style: TextStyle(fontSize: 16)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.redAccent,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => deleteTask(task),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Checkbox(
                value: task.done,
                onChanged: (_) => toggleTask(_tasks.indexOf(task)),
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.done
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description.isNotEmpty)
                    Text(task.description, maxLines: 2),
                  const SizedBox(height: 4),
                  Text(
                    "Added on: ${task.date.split('.')[0]}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => deleteTask(task),
              ),
            ),
          ),
        );
      },
    );
  }
}
