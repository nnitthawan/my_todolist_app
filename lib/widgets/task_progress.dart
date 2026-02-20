import 'package:flutter/material.dart';

class TaskProgress extends StatelessWidget {
  final int total;
  final int completed;

  const TaskProgress({
    super.key,
    required this.total,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    double progress = total == 0 ? 0 : completed / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 6),
        Text("${(progress * 100).toInt()}% ($completed/$total completed)")
      ],
    );
  }
}
