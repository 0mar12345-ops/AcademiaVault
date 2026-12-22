import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/services/sat_content_service.dart';

const _roadmapJson = '''
{
  "units": [
    {
      "id": "algebra",
      "title": "Algebra",
      "lessons": [
        {"id": "l1", "title": "Lesson 1", "summary": "Summary one."}
      ]
    }
  ]
}
''';

const _lessonJson = '''
{
  "id": "l1",
  "title": "Lesson 1",
  "intro": "An intro card.",
  "questions": [
    {
      "id": "q1",
      "prompt": "Solve for \$x\$: \$x = 1\$",
      "options": [
        {"id": "a", "text": "1"},
        {"id": "b", "text": "2"},
        {"id": "c", "text": "3"},
        {"id": "d", "text": "4"}
      ],
      "correctOptionId": "a",
      "hint": "No work needed.",
      "explanation": "x is already isolated.",
      "difficulty": "easy",
      "skill": "identity"
    }
  ]
}
''';

/// A minimal fake [AssetBundle] that serves fixed strings for two asset
/// paths and counts how many times each was loaded, to prove the service's
/// in-memory cache avoids re-reading on a second call.
class _FakeAssetBundle extends CachingAssetBundle {
  int roadmapLoads = 0;
  int lessonLoads = 0;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'assets/sat/roadmap.json') {
      roadmapLoads++;
      return _roadmapJson;
    }
    if (key == 'assets/sat/algebra/l1.json') {
      lessonLoads++;
      return _lessonJson;
    }
    throw FlutterError('Unexpected asset requested: $key');
  }

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(await loadString(key))));
}

void main() {
  test('loadRoadmap parses the roadmap and caches the result', () async {
    final bundle = _FakeAssetBundle();
    final service = SatContentService(bundle: bundle);

    final first = await service.loadRoadmap();
    final second = await service.loadRoadmap();

    expect(first.units.single.id, 'algebra');
    expect(identical(first, second), isTrue);
    expect(bundle.roadmapLoads, 1);
  });

  test('loadLesson parses the lesson and caches the result', () async {
    final bundle = _FakeAssetBundle();
    final service = SatContentService(bundle: bundle);

    final first = await service.loadLesson('algebra', 'l1');
    final second = await service.loadLesson('algebra', 'l1');

    expect(first.id, 'l1');
    expect(first.questions, hasLength(1));
    expect(identical(first, second), isTrue);
    expect(bundle.lessonLoads, 1);
  });
}
