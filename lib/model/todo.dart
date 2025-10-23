class Todo {

  final int? id;
  final String title;
  final int? userId;
  final DateTime? createdAt;
  final String? description;
  final DateTime? dueDate;
  final String category;
  bool completed;

  Todo( {
    this.userId,
    this.createdAt,
    this.id,
    required this.title,
    this.description,
    this.dueDate,
    required this.category,
    this.completed = false,
  });

  Todo copyWith({
    int? id,
    String? title,
    int? userId,
    DateTime? createdAt,
    String? description,
    DateTime? dueDate,
    String? category,
    bool? completed,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      completed: completed ?? this.completed,
    );
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    // log("DEBUG: Raw JSON => $json");

    return Todo(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      completed: json['completed'] is bool
          ? json['completed']
          : json['completed'].toString().toLowerCase() == 'true',
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'category': category,
      'completed': completed,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}