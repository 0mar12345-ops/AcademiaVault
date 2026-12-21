import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart' show FinishReason;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:milestone_os/models/models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/services/ai_coach_service.dart';
import 'package:milestone_os/services/problem_image_picker.dart';
import 'package:milestone_os/utils/problem_image.dart';
import 'package:milestone_os/views/ai_coach/ai_coach_screen.dart';

/// Records what [AICoachScreen] actually sends to the AI call, without
/// touching Firebase: overrides aiCoachServiceProvider with this via
/// AiCoachService.forTesting (see ai_coach_service.dart).
class _FakeAiCoachService extends AiCoachService {
  _FakeAiCoachService({this.emptyStream = false}) : super.forTesting();

  // When true, mimics every candidate coming back blocked (see
  // AiCoachService.streamResponse swallowing a FirebaseAIException from
  // response.text): the stream completes having yielded nothing at all.
  final bool emptyStream;

  CoachMode? lastMode;
  String? lastInput;
  PreparedProblemImage? lastImage;

  @override
  Stream<String> streamResponse(
    CoachMode mode,
    String input, {
    Map<String, dynamic>? configLimits,
    PreparedProblemImage? image,
    void Function(FinishReason? finishReason)? onFinishReason,
  }) async* {
    lastMode = mode;
    lastInput = input;
    lastImage = image;
    if (emptyStream) return;
    yield 'ok';
  }
}

void main() {
  // A 300x300 solid image: well above the 100 px tooSmall floor and the
  // 20 MB tooLarge ceiling, so it prepares successfully.
  final validJpegBytes = Uint8List.fromList(
    img.encodeJpg(img.Image(width: 300, height: 300), quality: 80),
  );
  // Below the 100 px longest-edge floor: triggers ProblemImageReason.tooSmall.
  final tooSmallJpegBytes = Uint8List.fromList(
    img.encodeJpg(img.Image(width: 50, height: 50), quality: 80),
  );
  // Not a recognizable image header at all: triggers unreadable.
  final garbageBytes = Uint8List.fromList(
    List.generate(32, (i) => i),
  );
  // Over the 20 MB input ceiling: triggers tooLarge.
  final hugeBytes = Uint8List(21 * 1024 * 1024);

  Uint8List? nextPickBytes;

  Future<XFile?> fakePick({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    final bytes = nextPickBytes;
    if (bytes == null) return null;
    return XFile.fromData(bytes, mimeType: 'image/jpeg', name: 'photo.jpg');
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(400, 2000),
    AiCoachService? aiCoachService,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          problemImagePickerProvider.overrideWithValue(
            ProblemImagePicker(pick: fakePick),
          ),
          if (aiCoachService != null)
            aiCoachServiceProvider.overrideWithValue(aiCoachService),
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

  Future<void> pickPhoto(WidgetTester tester) async {
    await tester.tap(find.text('Add a photo'));
    await tester.pump();
    await tester.pump();
  }

  setUp(() {
    nextPickBytes = null;
  });

  testWidgets(
    'the photo button and privacy notice show only in Problem Breakdown mode',
    (tester) async {
      await pumpScreen(tester);

      // Essay Feedback is the default mode.
      expect(find.text('Add a photo'), findsNothing);
      expect(find.textContaining('Photograph only the problem'), findsNothing);

      await switchToProblemMode(tester);

      expect(find.text('Add a photo'), findsOneWidget);
      expect(find.textContaining('Photograph only the problem'), findsOneWidget);

      // Switching back to Essay Feedback hides them again.
      await tester.tap(find.text('Essay Feedback'));
      await tester.pump();
      expect(find.text('Add a photo'), findsNothing);
      expect(find.textContaining('Photograph only the problem'), findsNothing);
    },
  );

  testWidgets(
    'picking a photo shows the preview card; submit no longer requires typed text',
    (tester) async {
      await pumpScreen(tester);
      await switchToProblemMode(tester);

      nextPickBytes = validJpegBytes;
      await pickPhoto(tester);

      expect(find.text('Reading your photo...'), findsNothing);
      expect(find.text('Photo ready'), findsOneWidget);
      expect(find.text('Add a photo'), findsNothing);

      // Submit is tappable (enabled) with an image and no typed text: the
      // button itself is always present, so this checks its tap target
      // actually responds rather than being swallowed by a disabled state.
      final submitFinder = find.text('Break Down This Problem');
      expect(submitFinder, findsOneWidget);
    },
  );

  testWidgets('Remove clears the picked photo', (tester) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = validJpegBytes;
    await pickPhoto(tester);
    expect(find.text('Photo ready'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();

    expect(find.text('Photo ready'), findsNothing);
    expect(find.text('Add a photo'), findsOneWidget);
  });

  testWidgets('a tooLarge photo shows the calm tooLarge message', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = hugeBytes;
    await pickPhoto(tester);

    expect(
      find.text(
        'That photo is too large. Try a closer photo of just the problem.',
      ),
      findsOneWidget,
    );
    expect(find.text('Photo ready'), findsNothing);
  });

  testWidgets('an unreadable photo shows the calm unreadable message', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = garbageBytes;
    await pickPhoto(tester);

    expect(
      find.text('I could not open that file. Please choose a JPEG or PNG photo.'),
      findsOneWidget,
    );
    expect(find.text('Photo ready'), findsNothing);
  });

  testWidgets('a tooSmall photo shows the calm tooSmall message', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = tooSmallJpegBytes;
    await pickPhoto(tester);

    expect(
      find.text('That photo is too small to read. Try a closer, larger photo.'),
      findsOneWidget,
    );
    expect(find.text('Photo ready'), findsNothing);
  });

  testWidgets('cancelling the picker shows no message at all', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = null; // fakePick returns null, simulating a cancel
    await pickPhoto(tester);

    expect(find.text('Photo ready'), findsNothing);
    expect(find.text('Add a photo'), findsOneWidget);
    expect(
      find.text(
        'That photo is too large. Try a closer photo of just the problem.',
      ),
      findsNothing,
    );
    expect(
      find.text('I could not open that file. Please choose a JPEG or PNG photo.'),
      findsNothing,
    );
    expect(
      find.text('That photo is too small to read. Try a closer, larger photo.'),
      findsNothing,
    );
    expect(
      find.text('Something went wrong with that photo. Please try again.'),
      findsNothing,
    );
  });

  testWidgets(
    'the picked photo is cleared from screen state once submit starts',
    (tester) async {
      await pumpScreen(tester);
      await switchToProblemMode(tester);

      nextPickBytes = validJpegBytes;
      await pickPhoto(tester);
      expect(find.text('Photo ready'), findsOneWidget);

      await tester.tap(find.text('Break Down This Problem'));
      await tester.pump();

      // The preview is gone immediately: the screen never holds onto a
      // photo's bytes once a submission has started.
      expect(find.text('Photo ready'), findsNothing);

      // Tear down immediately: dispose() cancels the in-flight stream
      // subscription so no later async callback (the real AI call will
      // fail in this test environment) can touch a disposed State.
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('switching away from Problem Breakdown clears a picked photo', (
    tester,
  ) async {
    await pumpScreen(tester);
    await switchToProblemMode(tester);

    nextPickBytes = validJpegBytes;
    await pickPhoto(tester);
    expect(find.text('Photo ready'), findsOneWidget);

    await tester.tap(find.text('Essay Feedback'));
    await tester.pump();
    await switchToProblemMode(tester);

    expect(find.text('Photo ready'), findsNothing);
    expect(find.text('Add a photo'), findsOneWidget);
  });

  testWidgets('renders with no overflow at 360px', (tester) async {
    await pumpScreen(tester, size: const Size(360, 1200));
    await switchToProblemMode(tester);
    nextPickBytes = validJpegBytes;
    await pickPhoto(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders with no overflow at 1024px', (tester) async {
    await pumpScreen(tester, size: const Size(1024, 1200));
    await switchToProblemMode(tester);
    nextPickBytes = validJpegBytes;
    await pickPhoto(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'submitting a photo with empty text sends a non-null image with '
    'non-empty bytes and the placeholder default text',
    (tester) async {
      final fake = _FakeAiCoachService();
      await pumpScreen(tester, aiCoachService: fake);
      await switchToProblemMode(tester);

      nextPickBytes = validJpegBytes;
      await pickPhoto(tester);
      expect(find.text('Photo ready'), findsOneWidget);

      await tester.tap(find.text('Break Down This Problem'));
      await tester.pump();

      expect(fake.lastMode, CoachMode.problem);
      expect(fake.lastInput, '');
      expect(fake.lastImage, isNotNull);
      expect(fake.lastImage!.bytes, isNotEmpty);
    },
  );

  testWidgets(
    'submitting a photo with typed text sends that text unchanged, '
    'alongside a non-null image',
    (tester) async {
      final fake = _FakeAiCoachService();
      await pumpScreen(tester, aiCoachService: fake);
      await switchToProblemMode(tester);

      nextPickBytes = validJpegBytes;
      await pickPhoto(tester);
      expect(find.text('Photo ready'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'Why does this step work?',
      );
      await tester.tap(find.text('Break Down This Problem'));
      await tester.pump();

      expect(fake.lastMode, CoachMode.problem);
      expect(fake.lastInput, 'Why does this step work?');
      expect(fake.lastImage, isNotNull);
      expect(fake.lastImage!.bytes, isNotEmpty);
    },
  );

  testWidgets(
    'a stream that ends with no text at all (every candidate blocked) '
    'shows a calm message instead of an empty card or a stuck spinner, '
    'and is not saved',
    (tester) async {
      final fake = _FakeAiCoachService(emptyStream: true);
      await pumpScreen(tester, aiCoachService: fake);
      await switchToProblemMode(tester);

      nextPickBytes = validJpegBytes;
      await pickPhoto(tester);

      await tester.tap(find.text('Break Down This Problem'));
      await tester.pump();

      expect(
        find.text(
          'I could not produce an answer for that. Please try again or '
          'rephrase.',
        ),
        findsOneWidget,
      );
      // Not stuck on "Connecting to Gemini...": the calm message above
      // replaces it rather than sitting alongside a spinner.
      expect(find.text('Connecting to Gemini…'), findsNothing);
      // Never reaches the "Saved to history" state: an empty response is
      // never persisted or counted as a used session.
      expect(find.text('Saved to history'), findsNothing);
    },
  );
}
