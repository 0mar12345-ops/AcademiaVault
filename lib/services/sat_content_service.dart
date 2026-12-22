import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sat_models.dart';

/// Loads SAT Math Center content (the roadmap and individual lessons) from
/// assets/sat via an [AssetBundle]. The bundle is injectable so a test can
/// supply a fake bundle instead of the real rootBundle (see
/// test/sat_content_service_test.dart). Parsed results are cached in
/// memory, keyed by asset path, so repeated reads (for example revisiting
/// the same lesson) never re-parse the JSON.
class SatContentService {
  SatContentService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  SatRoadmap? _roadmapCache;
  final _lessonCache = <String, SatLesson>{};

  Future<SatRoadmap> loadRoadmap() async {
    final cached = _roadmapCache;
    if (cached != null) return cached;
    final raw = await _bundle.loadString('assets/sat/roadmap.json');
    final roadmap = SatRoadmap.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    _roadmapCache = roadmap;
    return roadmap;
  }

  Future<SatLesson> loadLesson(String unitId, String lessonId) async {
    final cacheKey = '$unitId/$lessonId';
    final cached = _lessonCache[cacheKey];
    if (cached != null) return cached;
    final raw = await _bundle.loadString(
      'assets/sat/$unitId/$lessonId.json',
    );
    final lesson = SatLesson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _lessonCache[cacheKey] = lesson;
    return lesson;
  }
}
