class Task {
  String title;
  String description;
  String date;
  bool done;

  Task({
    required this.title,
    required this.description,
    required this.date,
    this.done = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'done': done,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'],
      description: map['description'],
      date: map['date'],
      done: map['done'],
    );
  }
}
