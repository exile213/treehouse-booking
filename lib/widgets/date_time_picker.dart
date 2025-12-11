import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimePickerWidget extends StatelessWidget {
  final String label;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDateSelected;
  final bool showTime;
  final TimeOfDay? initialTime;
  final ValueChanged<TimeOfDay>? onTimeSelected;

  const DateTimePickerWidget({
    super.key,
    required this.label,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    required this.onDateSelected,
    this.showTime = false,
    this.initialTime,
    this.onTimeSelected,
  });

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime first = firstDate ?? now;
    final DateTime last = lastDate ?? now.add(const Duration(days: 365));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: first,
      lastDate: last,
      helpText: 'Select $label',
    );

    if (picked != null) {
      if (showTime && onTimeSelected != null) {
        // If time picker is enabled, select time after date
        final TimeOfDay? time = await showTimePicker(
          context: context,
          initialTime: initialTime ?? TimeOfDay.now(),
          helpText: 'Select time for $label',
        );

        if (time != null) {
          final DateTime dateTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
          onDateSelected(dateTime);
          onTimeSelected!(time);
        } else {
          // User canceled time picker, but date was selected
          final DateTime dateTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            initialTime?.hour ?? 0,
            initialTime?.minute ?? 0,
          );
          onDateSelected(dateTime);
        }
      } else {
        onDateSelected(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayText = 'Select $label';
    if (initialDate != null) {
      if (showTime) {
        displayText = DateFormat('MMM dd, yyyy hh:mm a').format(initialDate!);
      } else {
        displayText = DateFormat('MMM dd, yyyy').format(initialDate!);
      }
    }

    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(showTime ? Icons.calendar_today : Icons.calendar_today),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          border: const OutlineInputBorder(),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            color: initialDate != null
                ? Theme.of(context).textTheme.bodyLarge?.color
                : Theme.of(context).hintColor,
          ),
        ),
      ),
    );
  }
}

// Separate date picker widget
class DatePickerWidget extends StatelessWidget {
  final String label;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDateSelected;

  const DatePickerWidget({
    super.key,
    required this.label,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    required this.onDateSelected,
  });

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime first = firstDate ?? now;
    final DateTime last = lastDate ?? now.add(const Duration(days: 365));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: first,
      lastDate: last,
      helpText: 'Select $label',
    );

    if (picked != null) {
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayText = 'Select $label';
    if (initialDate != null) {
      displayText = DateFormat('MMM dd, yyyy').format(initialDate!);
    }

    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          border: const OutlineInputBorder(),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            color: initialDate != null
                ? Theme.of(context).textTheme.bodyLarge?.color
                : Theme.of(context).hintColor,
          ),
        ),
      ),
    );
  }
}

// Separate time picker widget
class TimePickerWidget extends StatelessWidget {
  final String label;
  final TimeOfDay? initialTime;
  final ValueChanged<TimeOfDay> onTimeSelected;

  const TimePickerWidget({
    super.key,
    required this.label,
    this.initialTime,
    required this.onTimeSelected,
  });

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      helpText: 'Select $label',
    );

    if (picked != null) {
      onTimeSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayText = 'Select $label';
    if (initialTime != null) {
      displayText = initialTime!.format(context);
    }

    return InkWell(
      onTap: () => _selectTime(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.access_time),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          border: const OutlineInputBorder(),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            color: initialTime != null
                ? Theme.of(context).textTheme.bodyLarge?.color
                : Theme.of(context).hintColor,
          ),
        ),
      ),
    );
  }
}




