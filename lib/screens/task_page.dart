import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/date_box.dart';
import '../widgets/task_item.dart';
import '../widgets/task_progress.dart';
import '../services/storage_service.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<Map<String, dynamic>> tasks = [];
  DateTime selectedDate = DateTime.now();

  final ScrollController _scrollController = ScrollController();
  final int totalDays = 30;

  final Color primaryColor = const Color(0xFF223B52);

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks.where((task) {
      if (task["date"] == null) return false;

      DateTime taskDate = DateTime.parse(task["date"]);
      return taskDate.year == selectedDate.year &&
          taskDate.month == selectedDate.month &&
          taskDate.day == selectedDate.day;
    }).toList();

    filteredTasks.sort((a, b) {
      if (a["isDone"] == b["isDone"]) return 0;
      return a["isDone"] ? 1 : -1;
    });

    int total = filteredTasks.length;
    int completed = filteredTasks
        .where((task) => task["isDone"] == true)
        .length;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/bg-app-none.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.55),
              BlendMode.lighten,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Todo Tasks",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF223B52),
                  ),
                ),

                Text(
                  DateFormat('MMMM d, yyyy').format(selectedDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF223B52),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: scrollToToday,
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: const Text("Today"),
                    ),
                  ],
                ),

                SizedBox(
                  height: 140,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      double boxWidth = constraints.maxWidth / 5;

                      return ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: totalDays,
                        itemBuilder: (context, index) {
                          DateTime date = DateTime.now().add(
                            Duration(days: -2 + index),
                          );

                          DateTime previousDate = DateTime.now().add(
                            Duration(days: -2 + index - 1),
                          );

                          bool isNewMonth =
                              index > 0 && previousDate.month != date.month;

                          Widget dateBoxWidget = SizedBox(
                            width: boxWidth,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: DateBox(
                                  date: date,
                                  selectedDate: selectedDate,
                                  onTap: () {
                                    setState(() {
                                      selectedDate = date;
                                    });
                                  },
                                ),
                              ),
                            ),
                          );

                          if (isNewMonth) {
                            return SizedBox(
                              width: boxWidth,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),

                                  SizedBox(
                                    height: 16,
                                    child: isNewMonth
                                        ? Text(
                                            DateFormat('MMM').format(date),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: Color(0xFF223B52),
                                            ),
                                          )
                                        : null,
                                  ),

                                  const SizedBox(height: 6),

                                  dateBoxWidget,
                                ],
                              ),
                            );
                          }

                          return dateBoxWidget;
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "To Do",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF223B52),
                  ),
                ),

                const SizedBox(height: 10),

                ///Progress Bar
                TaskProgress(total: total, completed: completed),

                const SizedBox(height: 12),

                Expanded(
                  child: filteredTasks.isEmpty
                      ? Center(
                          child: Text(
                            "No tasks for ${DateFormat('MMMM d').format(selectedDate)} :)",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            final actualIndex = tasks.indexOf(task);

                            return TaskItem(
                              task: task,
                              onCheck: (value) {
                                setState(() {
                                  tasks[actualIndex]["isDone"] = value ?? false;
                                });
                                saveTasks();
                              },
                              onEdit: task["isDone"] == true
                                  ? null
                                  : () =>
                                        _showEditTaskDialog(task, actualIndex),
                              onDelete: () => _confirmDelete(actualIndex),
                            );
                          },
                        ),
                ),

                Align(
                  alignment: Alignment.bottomRight,
                  child: FloatingActionButton(
                    backgroundColor: primaryColor,
                    onPressed: _showAddTaskDialog,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  final BorderRadius dialogRadius = BorderRadius.circular(12);
  final BorderRadius buttonRadius = BorderRadius.circular(8);
  final BorderRadius inputRadius = BorderRadius.circular(10);

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE3F1F7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Delete Task"),
        content: Text.rich(
          TextSpan(
            style: const TextStyle(color: Colors.black, fontSize: 14),
            children: [
              const TextSpan(text: "Are you sure to delete "),
              TextSpan(
                text: '"${tasks[index]["title"]}"',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF223B52),
                ),
              ),
              const TextSpan(text: "?"),
            ],
          ),
        ),

        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () {
              setState(() {
                tasks.removeAt(index);
              });
              saveTasks();
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE3F1F7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Add New Task"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Enter task",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          autofocus: true,
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  tasks.add({
                    "title": controller.text.trim(),
                    "isDone": false,
                    "date": selectedDate.toIso8601String(),
                  });
                });
                saveTasks();
                Navigator.pop(context);
              }
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(Map<String, dynamic> task, int index) {
    final controller = TextEditingController(text: task["title"]);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE3F1F7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Edit Task"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Update task",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          autofocus: true,
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  tasks[index]["title"] = controller.text.trim();
                });
                saveTasks();
                Navigator.pop(context);
              }
            },
            child: const Text("Update", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void scrollToToday() {
    final todayIndex = 2;

    setState(() {
      selectedDate = DateTime.now();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final screenWidth = MediaQuery.of(context).size.width;
      final boxWidth = screenWidth / 5;

      final offset =
          (todayIndex * boxWidth) - (screenWidth / 2) + (boxWidth / 2);

      _scrollController.animateTo(
        offset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> saveTasks() async {
    await StorageService.saveTasks(tasks);
  }

  Future<void> loadTasks() async {
    final loadedTasks = await StorageService.loadTasks();

    setState(() {
      tasks = loadedTasks;
    });
  }
}
