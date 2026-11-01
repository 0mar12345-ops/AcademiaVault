import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/main.dart';

void main() {
  testWidgets('MilestoneOS renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MilestoneOSApp()));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
