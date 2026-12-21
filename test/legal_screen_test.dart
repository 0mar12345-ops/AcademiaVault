import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/views/legal/legal_screen.dart';

void main() {
  testWidgets(
    'the Privacy Policy screen contains the photo-upload disclosures',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PrivacyScreen()));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'the photo is resized on your device and sent to Google Gemini',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'your inputs, including any photo you choose to send, are '
          'processed by Google\'s AI systems',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Photos you send to the Coach are not kept by us, so deleting '
          'your coaching history or account removes everything we hold '
          'from them.',
        ),
        findsOneWidget,
      );
    },
  );
}
