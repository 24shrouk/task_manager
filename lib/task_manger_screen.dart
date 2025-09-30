import 'package:flutter/material.dart';
import 'package:task_manager/task_model.dart';

class TaskManager extends StatefulWidget {
  const TaskManager({super.key});

  @override
  State<TaskManager> createState() => _TaskManagerState();
}

class _TaskManagerState extends State<TaskManager> {
  List<Task> tasks = [
    Task("Finish Flutter project"),
    Task("Prepare for meeting"),
    Task("Read about state management"),
  ];

  Task? recentlyDeletedTask;
  int? recentlyDeletedIndex;

  final TextEditingController _taskController = TextEditingController();

  Future<bool> _confirmDismiss(BuildContext context, Task task) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text("Confirm Deletion"),
            content: Text("Are you sure you want to delete \"${task.title}\"?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Color(0xffFD7094)),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xffFEEEEC),
                ),
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Color(0xffFD7094)),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _deleteTask(int index) {
    setState(() {
      recentlyDeletedTask = tasks[index];
      recentlyDeletedIndex = index;
      tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        margin: const EdgeInsets.only(bottom: 200, left: 20, right: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        animation: CurvedAnimation(
          parent: kAlwaysCompleteAnimation,
          curve: Curves.easeInOutCirc,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Color(0xffFFB5BB),
        content: const Text(
          "Task deleted",
          style: TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          textColor: Colors.white,
          label: "UNDO",
          onPressed: () {
            if (recentlyDeletedTask != null && recentlyDeletedIndex != null) {
              setState(() {
                tasks.insert(recentlyDeletedIndex!, recentlyDeletedTask!);
              });
              _sortTasks();
            }
          },
        ),
      ),
    );
  }

  void _addTask() {
    final newTask = _taskController.text.trim();
    if (newTask.isNotEmpty) {
      setState(() {
        tasks.add(Task(newTask));
        _sortTasks();
      });
      _taskController.clear();
    }
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          "Add New Task",
          style: TextStyle(color: Color(0xffFE7F9B)),
        ),
        content: TextField(
          maxLines: null,
          controller: _taskController,
          decoration: const InputDecoration(
            hintText: "Enter your task",
            hintStyle: TextStyle(color: Color.fromARGB(255, 211, 207, 207)),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xffFFB5BB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xffFFB5BB)),
            ),
          ),
          onSubmitted: (_) {
            _addTask();
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _taskController.clear();
              Navigator.pop(context);
            },
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color(0xffFD7094)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xffFEEEEC)),
            onPressed: () {
              _addTask();
              Navigator.pop(context);
            },
            child: const Text(
              "Add",
              style: TextStyle(color: Color(0xffFD7094)),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleTask(int index) {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
      _sortTasks();
    });
  }

  void _sortTasks() {
    tasks.sort((a, b) {
      if (a.isDone == b.isDone) return 0;
      return a.isDone ? 1 : -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasCompleted = tasks.any((task) => task.isDone);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Task Manager",
          style: TextStyle(color: Color(0xffffffff)),
        ),
        backgroundColor: Color(0xffFFA6AF),
      ),
      body: ReorderableListView.builder(
        itemCount: tasks.length,
        proxyDecorator: (child, index, animation) {
          return AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final scale = 1 + (0.07 * animation.value);
              final elevation = 2 * animation.value;
              return Transform.scale(
                scale: scale,
                child: Material(
                  color: Colors.white,
                  elevation: elevation,
                  borderRadius: BorderRadius.circular(25),
                  child: child,
                ),
              );
            },
            child: child,
          );
        },
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex--;
            final task = tasks.removeAt(oldIndex);
            tasks.insert(newIndex, task);
          });
          _sortTasks();
        },
        itemBuilder: (context, index) {
          if (hasCompleted) {
            final firstCompletedIndex = tasks.indexWhere((t) => t.isDone);
            if (index == firstCompletedIndex) {
              return Column(
                key: ValueKey("completed_header"),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      "Completed",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  _buildTaskTile(tasks[index]),
                ],
              );
            }
          }
          return _buildTaskTile(tasks[index]);
        },
      ),

      floatingActionButton: FloatingActionButton(
        foregroundColor: Color(0xffffffff),
        onPressed: _showAddTaskDialog,
        backgroundColor: Color(0xffFE7F9B),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    return Dismissible(
      key: Key(task.title),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) => _confirmDismiss(context, task),
      onDismissed: (direction) =>
          _deleteTask(tasks.indexWhere((t) => t.title == task.title)),
      background: Container(
        color: Color(0xffFFA6AF),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: EdgeInsets.all(16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xffffffff),
          boxShadow: [
            BoxShadow(
              color: Color(0xffFFB5BB),
              blurRadius: 0.2,
              spreadRadius: 0.2,
            ),
          ],
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Checkbox(
              side: BorderSide(color: Color(0xffFFB5BB)),

              activeColor: Color(0xffFFB5BB),
              value: task.isDone,
              onChanged: (_) => _toggleTask(tasks.indexOf(task)),
            ),
            Text(
              task.title,
              style: TextStyle(
                decoration: task.isDone ? TextDecoration.lineThrough : null,
                decorationColor: task.isDone ? Colors.black26 : null,
                decorationThickness: 2,
                color: task.isDone ? Colors.grey : Colors.black45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
