import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/core/widgets/risk_badge.dart';
import 'package:smart_health_assistant/features/assessment/domain/models/risk_level.dart';

void main() {
  testWidgets('renders risk label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RiskBadge(RiskLevel.medium),
        ),
      ),
    );

    expect(find.text('Medium'), findsOneWidget);
  });
}
