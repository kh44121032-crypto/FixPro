/// Status Badge Widget
///
/// Colored badge for booking status
/// - Pending (amber)
/// - Confirmed (green)
/// - Completed (grey)
/// - Declined (red)

import 'package:flutter/material.dart';
import '../models/booking.dart';

class StatusBadge extends StatelessWidget {
  final BookingStatus status;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize,
    this.padding,
  });

  Color get backgroundColor {
    switch (status) {
      case BookingStatus.pending:
        return Colors.amber.withValues(alpha: 0.1);
      case BookingStatus.confirmed:
        return Colors.green.withValues(alpha: 0.1);
      case BookingStatus.completed:
        return Colors.grey.withValues(alpha: 0.1);
      case BookingStatus.declined:
        return Colors.red.withValues(alpha: 0.1);
    }
  }

  Color get textColor {
    switch (status) {
      case BookingStatus.pending:
        return Colors.amber;
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.completed:
        return Colors.grey;
      case BookingStatus.declined:
        return Colors.red;
    }
  }

  String get text {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.declined:
        return 'Declined';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
