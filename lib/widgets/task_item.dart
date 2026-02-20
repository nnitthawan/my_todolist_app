import 'package:flutter/material.dart';
import 'action_button.dart';

class TaskItem extends StatelessWidget {
  final Map task;
  final ValueChanged<bool?> onCheck;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;

  const TaskItem({
    super.key,
    required this.task,
    required this.onCheck,
    required this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDone = task["isDone"] ?? false;
    final Color primaryColor = const Color(0xFF223B52);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isDone
            ? Colors.grey.withOpacity(0.2)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Checkbox(
            value: isDone,
            activeColor: primaryColor,
            onChanged: onCheck,
          ),

          Expanded(
            child: Text(
              task["title"],
              style: TextStyle(
                fontSize: 16,
                color: isDone ? Colors.grey : primaryColor,
                decoration:
                    isDone ? TextDecoration.lineThrough : TextDecoration.none,
              ),
            ),
          ),

          /// Edit
          ActionButton(
            icon: Icons.edit_outlined,
            color: isDone ? Colors.grey : primaryColor,
            background: primaryColor.withOpacity(0.08),
            onTap: isDone ? null : onEdit,
          ),

          const SizedBox(width: 6),

          /// Delete
          ActionButton(
            icon: Icons.delete_outline_rounded,
            color: Colors.redAccent,
            background: Colors.redAccent.withOpacity(0.08),
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
