import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:milestone_os/data/university_locations.dart';
import 'package:milestone_os/views/university_directory/university_globe.dart';

void main() {
  testWidgets('UniversityGlobe builds, can be dragged and tapped without '
      'exceptions', (tester) async {
    final names = universityLocations.keys.take(5).toList();
    var selected = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: UniversityGlobe(
              universityNames: names,
              onSelect: (hit) => selected = hit,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(UniversityGlobe), findsOneWidget);

    final center = tester.getCenter(find.byType(UniversityGlobe));
    await tester.dragFrom(center, const Offset(60, 20));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tapAt(center);
    await tester.pump();
    expect(tester.takeException(), isNull);

    // selected may be empty if no pin landed under the tap point; the
    // assertion here is only that tapping does not throw.
    expect(selected, isA<List<String>>());

    final zoomInFinder = find.byTooltip('Zoom in');
    expect(zoomInFinder, findsOneWidget);
    await tester.tap(zoomInFinder);
    // The ticker that drives rotation never stops, so pumpAndSettle would
    // hang; pump for a fixed duration that covers the zoom animation
    // instead.
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);

    final zoomOutFinder = find.byTooltip('Zoom out');
    expect(zoomOutFinder, findsOneWidget);
    await tester.tap(zoomOutFinder);
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
  });
}
