import 'package:flutter/material.dart';

import '../../features/assessment/domain/models/risk_level.dart';

class RiskBadge extends StatelessWidget {
  const RiskBadge(this.level, {super.key});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (level) {
      RiskLevel.low => ('Low', const Color(0xFF2E7D32)),
      RiskLevel.medium => ('Medium', const Color(0xFFB26A00)),
      RiskLevel.high => ('High', const Color(0xFFC62828)),
      RiskLevel.urgent => ('Urgent', const Color(0xFF8E1B1B)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
