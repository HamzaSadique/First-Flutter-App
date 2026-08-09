import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Todo App';

  // Priority colors
  static const Color highPriorityColor = Colors.red;
  static const Color mediumPriorityColor = Colors.orange;
  static const Color lowPriorityColor = Colors.green;

  // Get color based on priority
  static Color getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return highPriorityColor;
      case 'medium':
        return mediumPriorityColor;
      case 'low':
        return lowPriorityColor;
      default:
        return mediumPriorityColor;
    }
  }

  // Get icon based on priority
  static IconData getPriorityIcon(String priority) {
    switch (priority) {
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.drag_handle;
      case 'low':
        return Icons.low_priority;
      default:
        return Icons.drag_handle;
    }
  }
}