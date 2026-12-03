import 'package:flutter/material.dart';

import '../logic/rules.dart';

class StatusChip extends StatelessWidget {
  final Status status;

  const StatusChip({super.key, required this.status});

  Color colorFor(Status status) {
    switch (status) {
      case Status.expired:
        return Colors.red;
      case Status.soon:
        return Colors.orange;
      case Status.ok:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorFor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel(status),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
