import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../models/task.dart';

class TaskController extends GetxController {

  final RxList<Task> _tasks = <Task>[].obs;
  Timer? _refreshTimer;

  
  List<Task> get tasks => _getSortedTasks();

  @override
  void onInit() {
    super.onInit();

    _initializeSampleTasks();
    _startRefreshTimer();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _tasks.refresh();
    });
  }

  void forceRefresh() {
    _tasks.refresh();
  }

  void _initializeSampleTasks() {
    _tasks.addAll([
      Task(
        id: '1043',
        title: 'Arrange Pickup',
        description: 'Arrange Pickup',
        assignee: 'Sandhya',
        type: TaskType.order,
        priority: TaskPriority.high,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Task(
        id: '2559',
        title: 'Adhoc Task',
        description: 'Adhoc Task',
        assignee: 'Arman',
        type: TaskType.entity,
        priority: TaskPriority.medium,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Task(
        id: '1020',
        title: 'Collect Payment',
        description: 'Collect Payment',
        assignee: 'Sandhya',
        type: TaskType.order,
        priority: TaskPriority.high,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Task(
        id: '194',
        title: 'Arrange Delivery',
        description: 'Arrange Delivery',
        assignee: 'Prashant',
        type: TaskType.order,
        priority: TaskPriority.medium,
        status: TaskStatus.completed,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
      ),
      Task(
        id: '2184',
        title: 'Share Company Profile',
        description: 'Share Company Profile',
        assignee: 'Asif Khan K',
        type: TaskType.entity,
        priority: TaskPriority.medium,
        status: TaskStatus.completed,
        startDate: DateTime.now().subtract(const Duration(days: 8)),
      ),
      Task(
        id: '472',
        title: 'Add Followup',
        description: 'Add Followup',
        assignee: 'Avik',
        type: TaskType.entity,
        priority: TaskPriority.medium,
        status: TaskStatus.completed,
        startDate: DateTime.now().subtract(const Duration(days: 6)),
      ),
      Task(
        id: '3563',
        title: 'Convert Enquiry',
        description: 'Convert Enquiry',
        assignee: 'Prashant',
        type: TaskType.enquiry,
        priority: TaskPriority.medium,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().add(const Duration(days: 1)),
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
      Task(
        id: '176',
        title: 'Arrange Pickup',
        description: 'Arrange Pickup',
        assignee: 'Prashant',
        type: TaskType.order,
        priority: TaskPriority.high,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().add(const Duration(days: 2)),
        dueDate: DateTime.now().add(const Duration(days: 4)),
      ),
      Task(
        id: '2001',
        title: 'Follow up Call',
        description: 'Follow up Call',
        assignee: 'Sarah',
        type: TaskType.enquiry,
        priority: TaskPriority.medium,
        status: TaskStatus.notStarted,
        startDate: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 1)),
      ),
      Task(
        id: '2002',
        title: 'Process Order',
        description: 'Process Order',
        assignee: 'Mike',
        type: TaskType.order,
        priority: TaskPriority.high,
        status: TaskStatus.notStarted,
        startDate: DateTime.now().add(const Duration(days: 1)),
        dueDate: DateTime.now().add(const Duration(days: 5)),
      ),
    ]);
  }


  void startTask(String taskId) {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1 && _tasks[taskIndex].status == TaskStatus.notStarted) {
      _tasks[taskIndex] = _tasks[taskIndex].copyWith(
        status: TaskStatus.started,
      );
      forceRefresh();
      Get.snackbar(
        'Task Started',
        'Task ${_tasks[taskIndex].typePrefix}${_tasks[taskIndex].id} has been started',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }


  void completeTask(String taskId) {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1 && _tasks[taskIndex].status == TaskStatus.started) {
      _tasks[taskIndex] = _tasks[taskIndex].copyWith(
        status: TaskStatus.completed,
      );
      forceRefresh();
      Get.snackbar(
        'Task Completed',
        'Task ${_tasks[taskIndex].typePrefix}${_tasks[taskIndex].id} has been completed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }


  void updateTaskStartDate(String taskId, DateTime newDate) {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      _tasks[taskIndex] = _tasks[taskIndex].copyWith(
        startDate: newDate,
      );
      forceRefresh();
      Get.snackbar(
        'Date Updated',
        'Start date for Task ${_tasks[taskIndex].typePrefix}${_tasks[taskIndex].id} has been updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  List<Task> _getSortedTasks() {
    final taskList = _tasks.toList();
    taskList.sort((a, b) {
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) {
        return 1;
      }
      if (b.status == TaskStatus.completed && a.status != TaskStatus.completed) {
        return -1;
      }
      
      if (a.isOverdue && !b.isOverdue) {
        return -1;
      }
      if (b.isOverdue && !a.isOverdue) {
        return 1;
      }
      
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }
      if (a.dueDate != null && b.dueDate == null) {
        return -1;
      }
      if (b.dueDate != null && a.dueDate == null) {
        return 1;
      }
      
      return a.startDate.compareTo(b.startDate);
    });
    return taskList;
  }

  void updateTaskDueDate(String taskId, DateTime newDueDate) {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      _tasks[taskIndex] = _tasks[taskIndex].copyWith(
        dueDate: newDueDate,
      );
      forceRefresh();
      Get.snackbar(
        'Due Date Updated',
        'Due date for Task ${_tasks[taskIndex].typePrefix}${_tasks[taskIndex].id} has been updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.purple.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Task? getTaskById(String taskId) {
    try {
      return _tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }


  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }


  List<Task> getOverdueTasks() {
    return _tasks.where((task) => task.isOverdue).toList();
  }
}
