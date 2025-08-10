import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/task.dart';
import '../controllers/task_controller.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final TaskController taskController = Get.find<TaskController>();

    return Opacity(
      opacity: task.status == TaskStatus.completed ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 1),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: Stack(
          children: [

            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _buildLeftBorder(),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${task.typePrefix}${task.id}',
                      style: const TextStyle(
                        color: Color(0xFF3B82F6),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    _buildStatusWidget(),
                  ],
                ),

                const SizedBox(height: 4),


                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                ),

                const SizedBox(height: 6),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [

                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            task.assignee,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          if (task.priority == TaskPriority.high) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: const Text(
                                'High Priority',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),


                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => _showDatePicker(context, taskController),
                              child: Text(
                                _getStartDateText(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFF6B7280),
                                  decoration: _canEditDate() ? TextDecoration.underline : null,
                                ),
                              ),
                            ),

                            if (task.status == TaskStatus.notStarted) ...[
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => _showDatePicker(context, taskController),
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        _buildActionButton(taskController),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),

      )
    );
  }

  void _showDatePicker(BuildContext context, TaskController taskController) {

    if (!_canEditDate()) return;

    showDatePicker(
      context: context,
      initialDate: task.startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3B82F6),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    ).then((selectedDate) {
      if (selectedDate != null) {
        taskController.updateTaskStartDate(task.id, selectedDate);
      }
    });
  }

  Widget _buildLeftBorder() {

    if (task.dueDate != null && task.status == TaskStatus.notStarted && !task.isOverdue) {
      return CustomPaint(
        painter: DottedBorderPainter(
          color: const Color(0xFF6B7280),
          width: 4,
        ),
        child: Container(width: 4),
      );
    }


    return Container(
      width: 4,
      color: _getLeftBorderColor(),
    );
  }

  BorderSide _getLeftBorderSide() {

    if (task.dueDate != null && task.status == TaskStatus.notStarted && !task.isOverdue) {
      return BorderSide(
        color: const Color(0xFF6B7280),
        width: 4,
        style: BorderStyle.solid,
      );
    }


    return BorderSide(
      color: _getLeftBorderColor(),
      width: 4,
      style: BorderStyle.solid,
    );
  }

  Color _getLeftBorderColor() {

    if (task.isOverdue && task.status == TaskStatus.notStarted) {
      return const Color(0xFF8B5CF6);
    }


    if (task.status == TaskStatus.completed) {
      return const Color(0xFF10B981);
    }


    switch (task.type) {
      case TaskType.order:
        return const Color(0xFF3B82F6);
      case TaskType.entity:
        return const Color(0xFF8B5CF6);
      case TaskType.enquiry:
        return const Color(0xFFF59E0B);
    }
  }



  Widget _buildStatusWidget() {
    if (task.status == TaskStatus.notStarted && task.isOverdue) {
      return Text(
        'Overdue - ${_getOverdueTime()}',
        style: const TextStyle(
          color: Color(0xFFEF4444),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      );
    } else if (task.status == TaskStatus.completed) {
      return Text(
        'Completed: ${_getCompletedDate()}',
        style: const TextStyle(
          color: Color(0xFF10B981),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      );
    } else if (task.dueDate != null && task.status == TaskStatus.notStarted) {
      return Text(
        'Due ${_getDueDateText()}',
        style: const TextStyle(
          color: Color(0xFFF59E0B),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  String _getStartDateText() {
    if (task.status == TaskStatus.completed) {
      return 'Started: ${DateFormat('MMM d').format(task.startDate)}';
    } else {
      return 'Start: ${DateFormat('MMM d').format(task.startDate)}';
    }
  }

  bool _canEditDate() {

    return task.status == TaskStatus.notStarted || task.status == TaskStatus.started;
  }

  Widget _buildActionButton(TaskController taskController) {
    if (task.status == TaskStatus.notStarted) {
      return GestureDetector(
        onTap: () => taskController.startTask(task.id),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.play_circle_outline,
              color: const Color(0xFF3B82F6),
              size: 14,
            ),
            const SizedBox(width: 4),
            const Text(
              'Start Task',
              style: TextStyle(
                color: Color(0xFF3B82F6),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    } else if (task.status == TaskStatus.started) {
      return GestureDetector(
        onTap: () => taskController.completeTask(task.id),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Color(0xFF10B981),
              size: 14,
            ),
            const SizedBox(width: 4),
            const Text(
              'Mark as complete',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  String _getOverdueTime() {
    final now = DateTime.now();
    final overdueDate = task.dueDate ?? task.startDate;
    final difference = now.difference(overdueDate);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ${difference.inHours % 24}h';
    } else {
      return '${difference.inHours}h ${difference.inMinutes % 60}m';
    }
  }

  String _getCompletedDate() {

    final completedDate = task.startDate.add(Duration(days: (task.id.hashCode % 5) + 1));
    return DateFormat('MMM d').format(completedDate);
  }

  String _getDueDateText() {
    if (task.dueDate == null) return '';
    final now = DateTime.now();
    final dueDate = task.dueDate!;
    final difference = dueDate.difference(now);

    if (difference.inDays == 1) {
      return 'Tomorrow';
    } else if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays > 1) {
      return 'in ${difference.inDays} days';
    } else {
      return 'Overdue';
    }
  }
}


class DottedBorderPainter extends CustomPainter {
  final Color color;
  final double width;
  final double dashHeight;
  final double dashSpace;

  DottedBorderPainter({
    required this.color,
    required this.width,
    this.dashHeight = 4,
    this.dashSpace = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.fill;

    double startY = 0;
    while (startY < size.height) {
      canvas.drawRect(
        Rect.fromLTWH(0, startY, width, dashHeight.clamp(0, size.height - startY)),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}