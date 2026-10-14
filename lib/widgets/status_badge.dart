import 'package:flutter/material.dart';
import '../models/snag_model.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    switch (status) {
      case SnagStatus.open:
        bg = const Color(0xFFEFF6FF); // Light blue
        fg = const Color(0xFF1D4ED8); // Blue
        icon = Icons.radio_button_unchecked;
        break;
      case SnagStatus.inProgress:
        bg = const Color(0xFFFFFBEB); // Light amber
        fg = const Color(0xFFB45309); // Amber
        icon = Icons.pending_outlined;
        break;
      case SnagStatus.completed:
        bg = const Color(0xFFF5F3FF); // Light purple
        fg = const Color(0xFF6D28D9); // Purple
        icon = Icons.assignment_turned_in_outlined;
        break;
      case SnagStatus.closed:
        bg = const Color(0xFFECFDF5); // Light green
        fg = const Color(0xFF047857); // Green
        icon = Icons.check_circle_outline;
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        fg = const Color(0xFF4B5563);
        icon = Icons.help_outline;
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: fg.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
            Text(
              status,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
