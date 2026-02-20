import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateBox extends StatelessWidget {
  final DateTime date;
  final DateTime selectedDate;
  final VoidCallback onTap;

  const DateBox({
    super.key,
    required this.date,
    required this.selectedDate,
    required this.onTap,
  });

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    
    final bool isSelected = _isSameDay(selectedDate, date);
    final bool isToday = _isSameDay(today, date);

    const Color primaryColor = Color(0xFF223B52);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 70,
        height: 110,
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor
              : isToday
              ? primaryColor.withValues(alpha: 0.15)
              : const Color(0xFFD4EFFA),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected || isToday ? primaryColor : Colors.transparent,
            width: 1.5,
          ),

          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              isToday
                  ? Text(
                      "Today",
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Colors.white : primaryColor,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  : Icon(
                      Icons.sunny,
                      size: 16,
                      color: isSelected ? Colors.white : primaryColor,
                    ),

              const SizedBox(height: 4),

              Text(
                DateFormat('EEE').format(date),
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected ? Colors.white : primaryColor,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                date.day.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
