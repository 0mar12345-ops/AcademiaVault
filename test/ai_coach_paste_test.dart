import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:milestone_os/models/models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/views/ai_coach/ai_coach_screen.dart';

void main() {
  // A 300x300 solid PNG: well above the 100 px tooSmall floor, so it
  // prepares successfully through the real prepareProblemImage pipeline.
  final validPngBytes = Uint8List.fromList(
    img.encodePng(img.Image(width: 300, height: 300)),
  );

  // The real paste listener only exists on web (see
  // clipboard_paste_listener.dart), so this test overrides
  // pasteImageListenerProvider with a fake registrar that captures the
  // canHandle/onImage callbacks AICoachScreen passes in, instead of
  // relying on a real browser "paste" event a VM test can't dispatch.
  // Calling the captured onImage directly simulates a paste.
  bool Function()? capturedCanHandle;
  void Function(Uint8List)? capturedOnImage;
  var cancelCount = 0;

  void Function() fakeRegistrar({
    required bool Function() canHandle,
    required void Function(Uint8List bytes) onImage,
  }) {
    capturedCanHandle = canHandle;
    capturedOnImage = onImage;
    return () => cancelCount++;
  }

  Future<void> pumpScreen(WidgetTester tester, {Size? size}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUidProvider.overrideWithValue(null),
          entitlementPlanProvider.overrideWith((ref) => Stream.value(null)),
          limitsConfigProvider.overrideWith((ref) => Stream.value(null)),
          aiCoachUsageCountProvider.overrideWith((ref) => Stream.value(0)),
          coachSessionsProvider.overrideWith(
            (ref) => Stream.value(<CoachSession>[]),
          ),
          pasteImageListenerProvider.overrideWithValue(fakeRegistrar),
        ],
        child: const MaterialApp(home: AICoachScreen()),
      ),
    );
    await tester.pump();
  }

  Future<void> switchToProblemMode(WidgetTester tester) async {
    await tester.tap(find.text('Problem Breakdown'));
    await tester.pump();
  }

  setUp(() {
    capturedCanHandle = null;
    capturedOnImage = null;
    cancelCount = 0;
  });

  testWidgets(
    'registers the paste listener on mount and cancels it on dispose',
    (tester) async {
      await pumpScreen(tester);
      expect(capturedCanHandle, isNotNull);
      expect(capturedOnImage, isNotNull);
      expect(cancelCount, 0);

      // Tearing down the whole tree disposes AICoachScreen's state.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(cancelCount, 1);
    },
  );

  testWidgets(
    'canHandle is false outside Problem Breakdown mode, true inside it',
    (tester) async {
      await pumpScreen(tester);
      // Essay Feedback is the default mode.
      expect(capturedCanHandle!(), isFalse);

      await switchToProblemMode(tester);
      expect(capturedCanHandle!(), isTrue);
    },
  );

  testWidgets(
    'pasting an image shows the preview card, same as picking one',
    (tester) async {
      await pumpScreen(tester);
      await switchToProblemMode(tester);
      expect(find.text('Add a photo'), findsOneWidget);

      capturedOnImage!(validPngBytes);
      await tester.pumpAndSettle();
      expect(find.text('Photo ready'), findsOneWidget);
      expect(find.text('Add a photo'), findsNothing);
    },
  );

  testWidgets(
    'pasting a non-image replacement is not simulated here (see '
    'clipboard_paste_test.dart for the pure selection logic), but a '
    'pasted image replaces an existing photo',
    (tester) async {
      await pumpScreen(tester);
      await switchToProblemMode(tester);

      capturedOnImage!(validPngBytes);
      await tester.pumpAndSettle();
      expect(find.text('Photo ready'), findsOneWidget);

      // Paste again: still shows exactly one "Photo ready" card, not two.
      capturedOnImage!(validPngBytes);
      await tester.pumpAndSettle();
      expect(find.text('Photo ready'), findsOneWidget);
    },
  );

  testWidgets('the Ctrl+V hint shows under Add a photo on wide screens', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(1024, 800));
    await switchToProblemMode(tester);
    expect(
      find.text('You can also paste a screenshot with Ctrl+V.'),
      findsOneWidget,
    );
  });

  testWidgets('no Ctrl+V hint on a narrow screen', (tester) async {
    await pumpScreen(tester, size: const Size(400, 800));
    await switchToProblemMode(tester);
    expect(
      find.text('You can also paste a screenshot with Ctrl+V.'),
      findsNothing,
    );
  });
}
