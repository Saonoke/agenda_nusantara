class Task {
  int? id;
  String title;
  String description;
  String deadline;
  bool isImportant;
  bool isDone;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.isImportant,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline,
      'isImportant': isImportant ? 1 : 0,
      'isDone': isDone ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      deadline: map['deadline'] as String,
      isImportant: (map['isImportant'] as int) == 1,
      isDone: (map['isDone'] as int) == 1,
    );
  }
}
