enum TaskStatus {
  notStarted,
  started,
  completed,
}

enum TaskPriority {
  low,
  medium,
  high,
}

enum TaskType {
  order,
  entity,
  enquiry,
}

class Task {
  final String id;
  final String title;
  final String description;
  final String assignee;
  final TaskType type;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime startDate;
  final DateTime? dueDate;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.type,
    required this.priority,
    required this.status,
    required this.startDate,
    this.dueDate,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? assignee,
    TaskType? type,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? startDate,
    DateTime? dueDate,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  String get statusText {
    switch (status) {
      case TaskStatus.notStarted:
        return 'Not Started';
      case TaskStatus.started:
        return 'Started';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  String get priorityText {
    switch (priority) {
      case TaskPriority.low:
        return 'Low Priority';
      case TaskPriority.medium:
        return 'Medium Priority';
      case TaskPriority.high:
        return 'High Priority';
    }
  }

  String get typePrefix {
    switch (type) {
      case TaskType.order:
        return 'Order-';
      case TaskType.entity:
        return 'Entity-';
      case TaskType.enquiry:
        return 'Enquiry-';
    }
  }

  bool get isOverdue {
    if (status == TaskStatus.completed) {
      return false;
    }
    
    final now = DateTime.now();
    
    if (dueDate != null) {
      return now.isAfter(dueDate!);
    }
    
    return now.isAfter(startDate);
  }
}
