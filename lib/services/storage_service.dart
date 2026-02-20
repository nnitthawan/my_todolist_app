import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {

  static Future<void> saveTasks(List<Map<String, dynamic>> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("tasks", jsonEncode(tasks));
  }

  static Future<List<Map<String, dynamic>>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("tasks");

    if (data != null) {
      final decoded = jsonDecode(data);
      return List<Map<String, dynamic>>.from(decoded);
    }
    return [];
  }
}
