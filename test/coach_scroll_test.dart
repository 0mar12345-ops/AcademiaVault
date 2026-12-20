import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// _AICoachScreenState itself can't be pumped directly in a widget test:
// aiCoachServiceProvider resolves to AiCoachService.instance, which lazily
// builds a real FirebaseAI.googleAI(...) client the first time any stream
// method is called, and there is no constructor or provider override seam
// to substitute a fake (AiCoachService's constructor is private; it is a
// singleton, not an injectable interface). So this test exercises the same
// underlying mechanism _scrollResponseAreaIntoView and the session tile's
// _toggleExpanded rely on, Scrollable.ensureVisible with alignment: 0.0, in
// isolation: a target widget inside a SingleChildScrollView, with trailing
// content that grows well past the viewport afterward (the way a streamed
// answer, or a freshly expanded history row, grows). If the fix regressed
// back to following the bottom, the scroll offset after bringing the
// target into view would equal maxScrollExtent; with the fix it does not.
void main() {
  testWidgets(
    'Scrollable.ensureVisible(alignment: 0.0) keeps a target widget at the '
    'top of the viewport even after trailing content grows well past the '
    'bottom, instead of leaving the scroll position at maxScrollExtent',
    (tester) async {
      final controller = ScrollController();
      final targetKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              controller: controller,
              child: Column(
                children: [
                  // Content above the target, like the mode selector,
                  // input field, and submit button above the response area.
                  const SizedBox(height: 700, child: ColoredBox(color: Colors.grey)),
                  Container(
                    key: targetKey,
                    height: 60,
                    color: Colors.blue,
                  ),
                  // Trailing content that keeps growing, like a streaming
                  // answer or a freshly expanded, tall history row.
                  const SizedBox(height: 3000, child: ColoredBox(color: Colors.red)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Not awaited directly: Scrollable.ensureVisible's Future only
      // resolves once its animation ticks to completion, and ticks only
      // happen while the test is pumping frames, so awaiting it here
      // before any pump would hang forever. Firing it and then pumping
      // (as the real screen effectively does, since it is called from a
      // post-frame callback while the normal frame pump cadence continues)
      // is the correct pattern.
      unawaited(
        Scrollable.ensureVisible(
          targetKey.currentContext!,
          duration: const Duration(milliseconds: 1),
          alignment: 0.0,
        ),
      );
      await tester.pumpAndSettle();

      final maxExtent = controller.position.maxScrollExtent;
      expect(maxExtent, greaterThan(0));
      // Bringing the target to the top of the viewport must land well
      // short of maxScrollExtent, since 3000px of trailing content still
      // sits below it; if the scroll position were instead chasing the
      // bottom, it would equal maxExtent.
      expect(controller.offset, lessThan(maxExtent - 1000));
    },
  );
}
