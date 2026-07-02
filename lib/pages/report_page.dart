import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../services/task_service.dart';
import '../models/task_model.dart';
import '../widgets/app_drawer.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final TaskService _taskService = TaskService();

  List<TaskModel> _activeTasks = [];
  List<TaskModel> _completedTasks = [];

  @override
  void initState() {
    super.initState();

    _taskService.getActiveTasks().listen((tasks) {
      if (mounted) {
        setState(() {
          _activeTasks = tasks;
        });
      }
    });

    _taskService.getCompletedTasks().listen((tasks) {
      if (mounted) {
        setState(() {
          _completedTasks = tasks;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _activeTasks.length + _completedTasks.length;

    final completedOnTime = _completedTasks
        .where((task) => task.wasDelayed == false)
        .length;

    final delayed = _completedTasks
        .where((task) => task.wasDelayed == true)
        .length;

    final pending = _activeTasks.length;

    final completionPercent =
    total == 0 ? 0.0 : completedOnTime / total;

    final productivityScore =
    total == 0 ? 0 : ((completedOnTime / total) * 100).toInt();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        backgroundColor: Colors.deepPurple,
      ),
      endDrawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // 🔥 Circular Productivity Indicator
            CircularPercentIndicator(
              radius: 90,
              lineWidth: 15,
              percent: completionPercent,
              animation: true,
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$productivityScore%",
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple),
                  ),
                  const Text("On-Time Rate"),
                ],
              ),
              progressColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade100,
              circularStrokeCap: CircularStrokeCap.round,
            ),

            const SizedBox(height: 30),

            _buildCard("Total Tasks", total, Colors.blue),
            const SizedBox(height: 15),
            _buildCard("Completed On Time", completedOnTime, Colors.green),
            const SizedBox(height: 15),
            _buildCard("Delayed Tasks", delayed, Colors.red),
            const SizedBox(height: 15),
            _buildCard("Pending Tasks", pending, Colors.orange),

            const SizedBox(height: 30),

            _buildPerformanceMessage(productivityScore),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, int value, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color),
          ),
          Text(
            value.toString(),
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMessage(int score) {
    String message;
    Color color;

    if (score >= 80) {
      message = "🔥 Excellent Productivity!";
      color = Colors.green;
    } else if (score >= 50) {
      message = "👍 Good Progress, Keep Improving!";
      color = Colors.orange;
    } else {
      message = "⚠️ Needs Improvement!";
      color = Colors.red;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color),
        ),
      ),
    );
  }
}