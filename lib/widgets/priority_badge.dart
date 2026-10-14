import 'package:flutter/material.dart';
import '../models/snag_model.dart';

class PriorityBadge extends StatelessWidget {
  final String priority;

  const PriorityBadge({
    super.key,
    required this.priority,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    switch (priority) {
      case SnagPriority.high:
        bg = const Color(0xFFFEF2F2); // Light red
        fg = const Color(0xFFDC2626); // Red
        icon = Icons.priority_high;
        break;
      case SnagPriority.medium:
        bg = const Color(0xFFFFF7ED); // Light orange
        fg = const Color(0xFFEA580C); // Orange
        icon = Icons.remove;
        break;
      case SnagPriority.low:
      default:
        bg = const Color(0xFFF0FDF4); // Light green
        fg = const Color(0xFF16A34A); // Green
        icon = Icons.arrow_downward;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 3),
          Text(
            priority,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
