class Task {
  String title;
  bool isDone;
  DateTime date;

  Task({
    required this.title,
    required this.isDone,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        "title": title,
        "isDone": isDone,
        "date": date.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json["title"],
      isDone: json["isDone"],
      date: DateTime.parse(json["date"]),
    );
  }
}
