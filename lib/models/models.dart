import 'package:flutter/material.dart';

enum CompetitionCategory {
  math,
  physics,
  essay,
  science,
  cs,
  general,
  business,
}

enum CompetitionStatus { open, closingSoon, upcoming, closed, completed }

enum MessageType { text, puzzle, rubric, solution }

enum CoachMode { essay, problem }

// ─── Palette helpers ──────────────────────────────────────────────────────────
// Colors and icons are stored as string keys in Firestore.
// These helpers resolve keys → Flutter types at runtime.

abstract final class AppPalette {
  // Fixed (not theme-split) — a user's chosen card color should stay the
  // same swatch across light/dark, so this mirrors the "Cognitive Boost"
  // dark-mode values, which read cleanly against both surfaces. Keep this
  // in sync with AppColorPalette.dark in core/theme.dart.
  static const colors = <String, Color>{
    'primary': Color(0xFF2DD4BF),
    'gold': Color(0xFFFF7A1A),
    'teal': Color(0xFF38BDF8),
    'emerald': Color(0xFF34D399),
    'violet': Color(0xFFA78BFA),
    'rose': Color(0xFFF87171),
    'amber': Color(0xFFD97706),
  };

  static const keys = [
    'primary',
    'gold',
    'teal',
    'emerald',
    'violet',
    'rose',
    'amber',
  ];

  static Color color(String key) => colors[key] ?? const Color(0xFF2DD4BF);
}

abstract final class AppIcons {
  static const subjects = <String, IconData>{
    'math': IconData(0xf532, fontFamily: 'MaterialIcons'), // functions
    'physics': IconData(0xf701, fontFamily: 'MaterialIcons'), // science
    'chemistry': IconData(0xe5b1, fontFamily: 'MaterialIcons'), // biotech
    'english': IconData(0xf827, fontFamily: 'MaterialIcons'), // menu_book
    'code': IconData(0xe23e, fontFamily: 'MaterialIcons'), // code
    'history': IconData(0xf7c5, fontFamily: 'MaterialIcons'), // history_edu
    'art': IconData(0xe3f5, fontFamily: 'MaterialIcons'), // palette
    'economics': IconData(0xe3b0, fontFamily: 'MaterialIcons'), // bar_chart
  };

  static const achievementMap = <String, IconData>{
    'trophy': IconData(0xe308, fontFamily: 'MaterialIcons'),
    'medal': IconData(0xef85, fontFamily: 'MaterialIcons'),
    'star': IconData(0xf06d, fontFamily: 'MaterialIcons'),
    'robot': IconData(0xf5ca, fontFamily: 'MaterialIcons'),
    'math': IconData(0xe109, fontFamily: 'MaterialIcons'),
    'science': IconData(0xf701, fontFamily: 'MaterialIcons'),
    'code': IconData(0xe23e, fontFamily: 'MaterialIcons'),
    'shield': IconData(0xf095, fontFamily: 'MaterialIcons'),
  };

  static const leadershipMap = <String, IconData>{
    'robot': IconData(0xf5ca, fontFamily: 'MaterialIcons'),
    'science': IconData(0xf701, fontFamily: 'MaterialIcons'),
    'school': IconData(0xe57f, fontFamily: 'MaterialIcons'),
    'group': IconData(0xe7ef, fontFamily: 'MaterialIcons'),
    'star': IconData(0xf06d, fontFamily: 'MaterialIcons'),
    'shield': IconData(0xf095, fontFamily: 'MaterialIcons'),
    'code': IconData(0xe23e, fontFamily: 'MaterialIcons'),
  };

  static const subjectKeys = [
    'math',
    'physics',
    'chemistry',
    'english',
    'code',
    'history',
    'art',
    'economics',
  ];
  static const achievementKeys = [
    'trophy',
    'medal',
    'star',
    'robot',
    'math',
    'science',
    'code',
    'shield',
  ];
  static const leadershipKeys = [
    'robot',
    'science',
    'school',
    'group',
    'star',
    'shield',
    'code',
  ];

  static IconData subject(String k) => subjects[k] ?? subjects['math']!;
  static IconData achievement(String k) =>
      achievementMap[k] ?? achievementMap['star']!;
  static IconData leadership(String k) =>
      leadershipMap[k] ?? leadershipMap['group']!;
}

// ─── User Profile ─────────────────────────────────────────────────────────────

class UserProfile {
  final String name;
  final String school;
  final String curriculum;
  final String yearLevel;
  final String initials;
  final List<String> interests;
  final String primaryGoal;
  final String targetUniversity;
  final bool portfolioPublic;
  // GCI fields — written separately (merge), read here for display.
  final int? gciScore;
  final DateTime? gciUpdatedAt;
  // Gamification fields — written separately via FirestoreService merge
  // calls (FieldValue.increment/arrayUnion), read here for display.
  final int currentStreak;
  final DateTime? lastActiveDate;
  final int totalXp;
  final List<String> earnedBadges;
  final int lastCelebratedStreakMilestone;
  final int lastCelebratedLevel;
  // Theme preference — 'dark' | 'light' | 'system'. Written separately via
  // FirestoreService.setThemeMode (merge), read here for display, following
  // the same pattern as the GCI/gamification fields above.
  final String themeMode;
  // Mascot / guided tour preferences — written separately via
  // FirestoreService.setHasSeenTour / setShowMascot (merge), read here for
  // display, following the same pattern as themeMode above.
  final bool hasSeenTour;
  final bool showMascot;
  // Leaderboard identity, opt-in only. leaderboardName is the user-chosen
  // pseudonym shown on public leaderboards; the real profile name is never
  // written there. null/false until the student opts in from Settings.
  final String? leaderboardName;
  final bool leaderboardOptIn;
  // Public member ID, "AV-" plus 6 characters (see lib/utils/member_id.dart).
  // Identifier only, never used for security. Claimed once, lazily, by
  // FirestoreService.claimMemberIdIfNeeded and never changed afterward.
  final String? memberId;

  const UserProfile({
    required this.name,
    required this.school,
    required this.curriculum,
    required this.yearLevel,
    required this.initials,
    this.interests = const [],
    this.primaryGoal = '',
    this.targetUniversity = '',
    this.portfolioPublic = true,
    this.gciScore,
    this.gciUpdatedAt,
    this.currentStreak = 0,
    this.lastActiveDate,
    this.totalXp = 0,
    this.earnedBadges = const [],
    this.lastCelebratedStreakMilestone = 0,
    this.lastCelebratedLevel = 1,
    this.themeMode = 'dark',
    this.hasSeenTour = false,
    this.showMascot = true,
    this.leaderboardName,
    this.leaderboardOptIn = false,
    this.memberId,
  });

  static const defaults = UserProfile(
    name: '',
    school: '',
    curriculum: 'QCE',
    yearLevel: 'Year 12',
    initials: '',
  );

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] as String? ?? '',
    school: j['school'] as String? ?? '',
    curriculum: j['curriculum'] as String? ?? 'QCE',
    yearLevel: j['yearLevel'] as String? ?? 'Year 12',
    initials: j['initials'] as String? ?? '',
    interests: (j['interests'] as List<dynamic>?)?.cast<String>() ?? [],
    primaryGoal: j['primaryGoal'] as String? ?? '',
    targetUniversity: j['targetUniversity'] as String? ?? '',
    portfolioPublic: j['portfolioPublic'] as bool? ?? true,
    gciScore: j['gciScore'] as int?,
    gciUpdatedAt: j['gciUpdatedAt'] != null
        ? DateTime.fromMillisecondsSinceEpoch(j['gciUpdatedAt'] as int)
        : null,
    currentStreak: j['currentStreak'] as int? ?? 0,
    lastActiveDate: j['lastActiveDate'] != null
        ? DateTime.fromMillisecondsSinceEpoch(j['lastActiveDate'] as int)
        : null,
    totalXp: j['totalXp'] as int? ?? 0,
    earnedBadges: (j['earnedBadges'] as List<dynamic>?)?.cast<String>() ?? [],
    lastCelebratedStreakMilestone:
        j['lastCelebratedStreakMilestone'] as int? ?? 0,
    lastCelebratedLevel: j['lastCelebratedLevel'] as int? ?? 1,
    themeMode: j['themeMode'] as String? ?? 'dark',
    hasSeenTour: j['hasSeenTour'] as bool? ?? false,
    showMascot: j['showMascot'] as bool? ?? true,
    leaderboardName: j['leaderboardName'] as String?,
    leaderboardOptIn: j['leaderboardOptIn'] as bool? ?? false,
    memberId: j['memberId'] as String?,
  );

  // gciScore / gciUpdatedAt / gamification / themeMode / hasSeenTour /
  // showMascot fields are intentionally excluded here — they're written
  // separately via merge calls so that a full-profile save (onboarding,
  // Settings) never clobbers them.
  Map<String, dynamic> toJson() => {
    'name': name,
    'school': school,
    'curriculum': curriculum,
    'yearLevel': yearLevel,
    'initials': initials,
    'interests': interests,
    'primaryGoal': primaryGoal,
    'targetUniversity': targetUniversity,
    'portfolioPublic': portfolioPublic,
    'leaderboardName': leaderboardName,
    'leaderboardOptIn': leaderboardOptIn,
    if (memberId != null) 'memberId': memberId,
  };
}

// ─── Cookie Consent ───────────────────────────────────────────────────────────

class CookieConsent {
  final bool performance;
  final bool marketing;
  final DateTime decidedAt;

  const CookieConsent({
    this.performance = false,
    this.marketing = false,
    required this.decidedAt,
  });

  factory CookieConsent.fromJson(Map<String, dynamic> j) => CookieConsent(
    performance: j['performance'] as bool? ?? false,
    marketing: j['marketing'] as bool? ?? false,
    decidedAt: DateTime.fromMillisecondsSinceEpoch(
      j['decidedAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    ),
  );

  Map<String, dynamic> toJson() => {
    'performance': performance,
    'marketing': marketing,
    'decidedAt': decidedAt.millisecondsSinceEpoch,
  };
}

// ─── Portfolio Snapshot ───────────────────────────────────────────────────────

class PortfolioSnapshot {
  final String name;
  final String yearLevel;
  final List<String> interests;
  final int? gciScore;
  final bool portfolioPublic;
  final DateTime updatedAt;
  // Denormalised display snapshots — stored as raw maps for simplicity.
  final List<Map<String, dynamic>> subjects;
  final List<Map<String, dynamic>> achievements;
  final List<Map<String, dynamic>> leadership;
  final List<Map<String, dynamic>> competitions;

  const PortfolioSnapshot({
    required this.name,
    required this.yearLevel,
    required this.interests,
    this.gciScore,
    required this.portfolioPublic,
    required this.updatedAt,
    required this.subjects,
    required this.achievements,
    required this.leadership,
    required this.competitions,
  });

  factory PortfolioSnapshot.fromMap(Map<String, dynamic> m) {
    List<Map<String, dynamic>> mapList(String key) =>
        (m[key] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    return PortfolioSnapshot(
      name: m['name'] as String? ?? '',
      yearLevel: m['yearLevel'] as String? ?? '',
      interests: (m['interests'] as List<dynamic>?)?.cast<String>() ?? [],
      gciScore: m['gciScore'] as int?,
      portfolioPublic: m['portfolioPublic'] as bool? ?? true,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        m['updatedAt'] as int? ?? 0,
      ),
      subjects: mapList('subjects'),
      achievements: mapList('achievements'),
      leadership: mapList('leadership'),
      competitions: mapList('competitions'),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'yearLevel': yearLevel,
    'interests': interests,
    if (gciScore != null) 'gciScore': gciScore,
    'portfolioPublic': portfolioPublic,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
    'subjects': subjects,
    'achievements': achievements,
    'leadership': leadership,
    'competitions': competitions,
  };
}

// ─── LOR Token ───────────────────────────────────────────────────────────────

class LorToken {
  final String token;
  final String uid;
  final String studentName;
  final String teacherName;
  final String teacherEmail;
  final String context;
  final String highlights;
  final String status; // 'generating' | 'pending' | 'approved'
  final DateTime createdAt;
  final String? briefingPack;
  final String? lorDraft;
  final String? teacherSignedName;
  final DateTime? signedAt;

  const LorToken({
    required this.token,
    required this.uid,
    required this.studentName,
    required this.teacherName,
    required this.teacherEmail,
    required this.context,
    required this.highlights,
    required this.status,
    required this.createdAt,
    this.briefingPack,
    this.lorDraft,
    this.teacherSignedName,
    this.signedAt,
  });

  bool get isApproved => status == 'approved';
  bool get isGenerating => status == 'generating';

  factory LorToken.fromMap(String token, Map<String, dynamic> m) => LorToken(
    token: token,
    uid: m['uid'] as String? ?? '',
    studentName: m['studentName'] as String? ?? '',
    teacherName: m['teacherName'] as String? ?? '',
    teacherEmail: m['teacherEmail'] as String? ?? '',
    context: m['context'] as String? ?? '',
    highlights: m['highlights'] as String? ?? '',
    status: m['status'] as String? ?? 'pending',
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int? ?? 0),
    briefingPack: m['briefingPack'] as String?,
    lorDraft: m['lorDraft'] as String?,
    teacherSignedName: m['teacherSignedName'] as String?,
    signedAt: m['signedAt'] != null
        ? DateTime.fromMillisecondsSinceEpoch(m['signedAt'] as int)
        : null,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'studentName': studentName,
    'teacherName': teacherName,
    'teacherEmail': teacherEmail,
    'context': context,
    'highlights': highlights,
    'status': status,
    'createdAt': createdAt.millisecondsSinceEpoch,
    if (briefingPack != null) 'briefingPack': briefingPack,
    if (lorDraft != null) 'lorDraft': lorDraft,
    if (teacherSignedName != null) 'teacherSignedName': teacherSignedName,
    if (signedAt != null) 'signedAt': signedAt!.millisecondsSinceEpoch,
  };
}

// ─── GCI Leaderboard ─────────────────────────────────────────────────────────

class GciLeaderboardEntry {
  final String uid;
  final String leaderboardName;
  final int gciScore;
  final String schoolYear;
  final List<String> interests;
  final int subjectCount;
  final int achievementCount;
  final int leadershipCount;
  final int competitionCount;
  final int coachCount;

  const GciLeaderboardEntry({
    required this.uid,
    required this.leaderboardName,
    required this.gciScore,
    required this.schoolYear,
    required this.interests,
    required this.subjectCount,
    required this.achievementCount,
    required this.leadershipCount,
    required this.competitionCount,
    required this.coachCount,
  });

  String get displayName =>
      leaderboardName.isNotEmpty ? leaderboardName : 'Student';

  factory GciLeaderboardEntry.fromMap(String uid, Map<String, dynamic> m) =>
      GciLeaderboardEntry(
        uid: uid,
        leaderboardName: m['leaderboardName'] as String? ?? '',
        gciScore: m['gciScore'] as int? ?? 0,
        schoolYear: m['schoolYear'] as String? ?? '',
        interests: (m['interests'] as List<dynamic>?)?.cast<String>() ?? [],
        subjectCount: m['subjectCount'] as int? ?? 0,
        achievementCount: m['achievementCount'] as int? ?? 0,
        leadershipCount: m['leadershipCount'] as int? ?? 0,
        competitionCount: m['competitionCount'] as int? ?? 0,
        coachCount: m['coachCount'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
    'leaderboardName': leaderboardName,
    'gciScore': gciScore,
    'schoolYear': schoolYear,
    'interests': interests,
    'subjectCount': subjectCount,
    'achievementCount': achievementCount,
    'leadershipCount': leadershipCount,
    'competitionCount': competitionCount,
    'coachCount': coachCount,
  };
}

// ─── Study Battle Results ─────────────────────────────────────────────────────

class StudyBattleResult {
  final String id;
  final String uid;
  final String quizId;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final DateTime completedAt;
  final String leaderboardName;

  const StudyBattleResult({
    required this.id,
    required this.uid,
    required this.quizId,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.completedAt,
    required this.leaderboardName,
  });

  String get resolvedDisplayName =>
      leaderboardName.isNotEmpty ? leaderboardName : 'Student';

  // `completedAtMs` is a plain millisecond int converted from the stored
  // Firestore Timestamp by FirestoreService before this factory runs — same
  // pattern PortfolioView.fromMap relies on, so this model stays free of any
  // Firestore SDK types.
  factory StudyBattleResult.fromMap(String id, Map<String, dynamic> m) =>
      StudyBattleResult(
        id: id,
        uid: m['uid'] as String? ?? '',
        quizId: m['quizId'] as String? ?? '',
        score: m['score'] as int? ?? 0,
        correctCount: m['correctCount'] as int? ?? 0,
        totalQuestions: m['totalQuestions'] as int? ?? 0,
        completedAt: DateTime.fromMillisecondsSinceEpoch(
          m['completedAtMs'] as int? ?? 0,
        ),
        leaderboardName: m['leaderboardName'] as String? ?? '',
      );
}

// ─── Peer Rescue (anonymous peer help requests) ───────────────────────────────
// Requests live at /peer_rescue_requests/{id} with a /replies subcollection —
// same top-level-collection shape as study_battle_results and syndicates.
// Neither model carries a `uid` field — these documents are readable by any
// signed-in user, so authorship is never written here at all. The author is
// recorded only in the separate, client-unreadable peer_rescue_identity_map
// collection (see FirestoreService.createPeerRescueRequest/Reply), making
// anonymity a data-layer guarantee rather than a UI convention.

// Reuses the same topic categories already used by lib/data/quiz_data.dart,
// plus a General catch-all for anything that doesn't fit.
const List<String> kPeerRescueCategories = [
  'University Guidance',
  'Competitions',
  'Scholarships',
  'Study Skills',
  'General',
];

enum PeerRescueStatus {
  open,
  resolved;

  String get label => switch (this) {
    PeerRescueStatus.open => 'Open',
    PeerRescueStatus.resolved => 'Resolved',
  };
}

class PeerRescueRequest {
  final String? id;
  final String text;
  final String category;
  final PeerRescueStatus status;
  final DateTime createdAt;

  const PeerRescueRequest({
    this.id,
    required this.text,
    required this.category,
    required this.status,
    required this.createdAt,
  });

  // `createdAtMs` is a plain millisecond int converted from the stored
  // Firestore Timestamp by FirestoreService before this factory runs — same
  // convention as StudyBattleResult.fromMap.
  factory PeerRescueRequest.fromMap(String id, Map<String, dynamic> m) =>
      PeerRescueRequest(
        id: id,
        text: m['text'] as String? ?? '',
        category: m['category'] as String? ?? 'General',
        status: PeerRescueStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String? ?? 'open'),
          orElse: () => PeerRescueStatus.open,
        ),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          m['createdAtMs'] as int? ?? 0,
        ),
      );
}

class PeerRescueReply {
  final String id;
  final String text;
  final DateTime createdAt;
  final int helpfulCount;

  const PeerRescueReply({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.helpfulCount,
  });

  factory PeerRescueReply.fromMap(String id, Map<String, dynamic> m) =>
      PeerRescueReply(
        id: id,
        text: m['text'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          m['createdAtMs'] as int? ?? 0,
        ),
        helpfulCount: m['helpfulCount'] as int? ?? 0,
      );
}

// ─── Subject ──────────────────────────────────────────────────────────────────

class Subject {
  final String? id;
  final String name;
  final String code;
  final double score;
  final double maxScore;
  final String colorKey;
  final String iconKey;

  const Subject({
    this.id,
    required this.name,
    required this.code,
    required this.score,
    required this.maxScore,
    this.colorKey = 'primary',
    this.iconKey = 'math',
  });

  Color get accentColor => AppPalette.color(colorKey);
  IconData get icon => AppIcons.subject(iconKey);

  double get percentage => score / maxScore;
  String get grade {
    final p = percentage * 100;
    if (p >= 90) return 'A+';
    if (p >= 85) return 'A';
    if (p >= 80) return 'B+';
    if (p >= 75) return 'B';
    if (p >= 70) return 'C+';
    return 'C';
  }

  factory Subject.fromMap(String id, Map<String, dynamic> m) => Subject(
    id: id,
    name: m['name'] as String? ?? '',
    code: m['code'] as String? ?? '',
    score: (m['score'] as num?)?.toDouble() ?? 0,
    maxScore: (m['maxScore'] as num?)?.toDouble() ?? 100,
    colorKey: m['colorKey'] as String? ?? 'primary',
    iconKey: m['iconKey'] as String? ?? 'math',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'code': code,
    'score': score,
    'maxScore': maxScore,
    'colorKey': colorKey,
    'iconKey': iconKey,
  };

  Subject copyWith({
    String? id,
    String? name,
    String? code,
    double? score,
    double? maxScore,
    String? colorKey,
    String? iconKey,
  }) => Subject(
    id: id ?? this.id,
    name: name ?? this.name,
    code: code ?? this.code,
    score: score ?? this.score,
    maxScore: maxScore ?? this.maxScore,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
  );
}

// ─── Achievement ──────────────────────────────────────────────────────────────

class Achievement {
  final String? id;
  final String title;
  final String organization;
  final String description;
  final DateTime date;
  final String colorKey;
  final String iconKey;
  final String level;

  static const levels = [
    'School',
    'Regional',
    'State',
    'National',
    'International',
  ];

  const Achievement({
    this.id,
    required this.title,
    required this.organization,
    required this.description,
    required this.date,
    this.colorKey = 'gold',
    this.iconKey = 'trophy',
    required this.level,
  });

  Color get accentColor => AppPalette.color(colorKey);
  IconData get icon => AppIcons.achievement(iconKey);

  factory Achievement.fromMap(String id, Map<String, dynamic> m) => Achievement(
    id: id,
    title: m['title'] as String? ?? '',
    organization: m['organization'] as String? ?? '',
    description: m['description'] as String? ?? '',
    date: DateTime.fromMillisecondsSinceEpoch(m['dateMs'] as int? ?? 0),
    colorKey: m['colorKey'] as String? ?? 'gold',
    iconKey: m['iconKey'] as String? ?? 'trophy',
    level: m['level'] as String? ?? 'School',
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'organization': organization,
    'description': description,
    'dateMs': date.millisecondsSinceEpoch,
    'colorKey': colorKey,
    'iconKey': iconKey,
    'level': level,
  };

  Achievement copyWith({
    String? id,
    String? title,
    String? organization,
    String? description,
    DateTime? date,
    String? colorKey,
    String? iconKey,
    String? level,
  }) => Achievement(
    id: id ?? this.id,
    title: title ?? this.title,
    organization: organization ?? this.organization,
    description: description ?? this.description,
    date: date ?? this.date,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
    level: level ?? this.level,
  );
}

// ─── LeadershipRole ───────────────────────────────────────────────────────────

class LeadershipRole {
  final String? id;
  final String role;
  final String organization;
  final String period;
  final String colorKey;
  final String iconKey;
  final int memberCount;

  const LeadershipRole({
    this.id,
    required this.role,
    required this.organization,
    required this.period,
    this.colorKey = 'primary',
    this.iconKey = 'group',
    required this.memberCount,
  });

  Color get accentColor => AppPalette.color(colorKey);
  IconData get icon => AppIcons.leadership(iconKey);

  factory LeadershipRole.fromMap(String id, Map<String, dynamic> m) =>
      LeadershipRole(
        id: id,
        role: m['role'] as String? ?? '',
        organization: m['organization'] as String? ?? '',
        period: m['period'] as String? ?? '',
        colorKey: m['colorKey'] as String? ?? 'primary',
        iconKey: m['iconKey'] as String? ?? 'group',
        memberCount: m['memberCount'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
    'role': role,
    'organization': organization,
    'period': period,
    'colorKey': colorKey,
    'iconKey': iconKey,
    'memberCount': memberCount,
  };

  LeadershipRole copyWith({
    String? id,
    String? role,
    String? organization,
    String? period,
    String? colorKey,
    String? iconKey,
    int? memberCount,
  }) => LeadershipRole(
    id: id ?? this.id,
    role: role ?? this.role,
    organization: organization ?? this.organization,
    period: period ?? this.period,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
    memberCount: memberCount ?? this.memberCount,
  );
}

// ─── Competition ──────────────────────────────────────────────────────────────

class Competition {
  final String name;
  final String organizer;
  final String description;
  final CompetitionCategory category;
  final String categoryKey; // raw key from source data, e.g. 'arts', 'cs'
  final CompetitionStatus status;
  final DateTime? registrationDeadline;
  final DateTime competitionDate;
  final String? prize;
  final String difficulty;
  final String? url;

  const Competition({
    required this.name,
    required this.organizer,
    required this.description,
    required this.category,
    required this.categoryKey,
    required this.status,
    this.registrationDeadline,
    required this.competitionDate,
    this.prize,
    required this.difficulty,
    this.url,
  });
}

// ─── My Competitions ──────────────────────────────────────────────────────────

class MyCompetition {
  final String? id;
  final String name;
  final DateTime deadline;
  final String? url;
  final String categoryKey;
  final DateTime savedAt;

  const MyCompetition({
    this.id,
    required this.name,
    required this.deadline,
    required this.url,
    required this.categoryKey,
    required this.savedAt,
  });

  int get daysUntil => deadline.difference(DateTime.now()).inDays;
  bool get isPast => deadline.isBefore(DateTime.now());
  bool get isUrgent => !isPast && daysUntil <= 30;

  factory MyCompetition.fromMap(String id, Map<String, dynamic> m) =>
      MyCompetition(
        id: id,
        name: m['name'] as String,
        deadline: DateTime.fromMillisecondsSinceEpoch(m['deadlineMs'] as int),
        url: m['url'] as String?,
        categoryKey: m['categoryKey'] as String? ?? 'general',
        savedAt: DateTime.fromMillisecondsSinceEpoch(m['savedAtMs'] as int),
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'deadlineMs': deadline.millisecondsSinceEpoch,
    'url': url,
    'categoryKey': categoryKey,
    'savedAtMs': savedAt.millisecondsSinceEpoch,
  };
}

// ─── Chat ─────────────────────────────────────────────────────────────────────

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final MessageType type;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.type = MessageType.text,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'] as String,
    content: j['content'] as String,
    isUser: j['isUser'] as bool,
    timestamp: DateTime.fromMillisecondsSinceEpoch(j['ts'] as int),
    type: MessageType.values[j['type'] as int? ?? 0],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'isUser': isUser,
    'ts': timestamp.millisecondsSinceEpoch,
    'type': type.index,
  };
}

// ─── Coach Sessions ───────────────────────────────────────────────────────────

class CoachSession {
  final String? id;
  final CoachMode mode;
  final String input;
  final String response;
  final DateTime timestamp;

  /// The 0-based indexes of this session's Quick check questions whose XP
  /// has already been awarded, ever, so reopening the session from history
  /// (or any other remount) can never award the same question's XP twice.
  /// Read back from the legacy single-question `xpAwarded` bool when an
  /// older session predates this field, so old history items stay correct
  /// (treated as question index 0).
  final Set<int> xpAwardedIndexes;

  /// The chosen choice index for each Quick check question this session's
  /// student has ever answered (0-based question index -> chosen choice
  /// index), persisted so the one-attempt rule survives a reload or a
  /// history tile being collapsed and reopened. Firestore map keys are
  /// always strings, so these are parsed back to ints here. Older sessions
  /// that predate this field read back as empty, which is correct: they
  /// have no recorded answers, only (possibly) a legacy xpAwardedIndexes
  /// entry.
  final Map<int, int> quizAnswers;

  const CoachSession({
    this.id,
    required this.mode,
    required this.input,
    required this.response,
    required this.timestamp,
    this.xpAwardedIndexes = const {},
    this.quizAnswers = const {},
  });

  factory CoachSession.fromMap(String id, Map<String, dynamic> m) {
    final rawIndexes = m['xpAwardedIndexes'] as List<dynamic>?;
    final indexes = rawIndexes != null
        ? rawIndexes.map((e) => e as int).toSet()
        : (m['xpAwarded'] == true ? {0} : <int>{});
    final rawAnswers = m['quizAnswers'] as Map<String, dynamic>?;
    final answers = rawAnswers != null
        ? rawAnswers.map(
            (k, v) => MapEntry(int.parse(k), v as int),
          )
        : <int, int>{};
    return CoachSession(
      id: id,
      mode: m['mode'] == 'problem' ? CoachMode.problem : CoachMode.essay,
      input: m['input'] as String? ?? '',
      response: m['response'] as String? ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(m['ts'] as int? ?? 0),
      xpAwardedIndexes: indexes,
      quizAnswers: answers,
    );
  }

  Map<String, dynamic> toMap() => {
    'mode': mode == CoachMode.essay ? 'essay' : 'problem',
    'input': input,
    'response': response,
    'ts': timestamp.millisecondsSinceEpoch,
    'xpAwardedIndexes': xpAwardedIndexes.toList(),
    'quizAnswers': quizAnswers.map((k, v) => MapEntry(k.toString(), v)),
  };
}

// ─── Syndicates ───────────────────────────────────────────────────────────────

class Syndicate {
  final String? id;
  final String name;
  final String description;
  final List<String> memberUids;
  final String createdBy;
  final DateTime createdAt;
  final String? competitionName;

  const Syndicate({
    this.id,
    required this.name,
    required this.description,
    required this.memberUids,
    required this.createdBy,
    required this.createdAt,
    this.competitionName,
  });

  int get memberCount => memberUids.length;

  factory Syndicate.fromMap(String id, Map<String, dynamic> m) => Syndicate(
    id: id,
    name: m['name'] as String? ?? '',
    description: m['description'] as String? ?? '',
    memberUids: (m['memberUids'] as List<dynamic>?)?.cast<String>() ?? [],
    createdBy: m['createdBy'] as String? ?? '',
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int? ?? 0),
    competitionName: m['competitionName'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'memberUids': memberUids,
    'createdBy': createdBy,
    'createdAt': createdAt.millisecondsSinceEpoch,
    if (competitionName != null) 'competitionName': competitionName,
  };
}

// ─── Intelligence Report ─────────────────────────────────────────────────────

class IntelligenceAction {
  final String title;
  final String body;

  const IntelligenceAction({required this.title, required this.body});

  factory IntelligenceAction.fromMap(Map<String, dynamic> m) =>
      IntelligenceAction(
        title: m['title'] as String? ?? '',
        body: m['body'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'title': title, 'body': body};
}

class IntelligenceReport {
  final int overallScore;
  final String calibration;
  final int academicScore;
  final int competitionScore;
  final int leadershipScore;
  final int uniquenessScore;
  final String strengths;
  final String gaps;
  final List<IntelligenceAction> actions;
  final DateTime generatedAt;
  final String rawText;

  const IntelligenceReport({
    required this.overallScore,
    required this.calibration,
    required this.academicScore,
    required this.competitionScore,
    required this.leadershipScore,
    required this.uniquenessScore,
    required this.strengths,
    required this.gaps,
    required this.actions,
    required this.generatedAt,
    required this.rawText,
  });

  factory IntelligenceReport.fromMap(Map<String, dynamic> m) =>
      IntelligenceReport(
        overallScore: m['overallScore'] as int? ?? 0,
        calibration: m['calibration'] as String? ?? '',
        academicScore: m['academicScore'] as int? ?? 0,
        competitionScore: m['competitionScore'] as int? ?? 0,
        leadershipScore: m['leadershipScore'] as int? ?? 0,
        uniquenessScore: m['uniquenessScore'] as int? ?? 0,
        strengths: m['strengths'] as String? ?? '',
        gaps: m['gaps'] as String? ?? '',
        actions:
            (m['actions'] as List<dynamic>?)
                ?.map(
                  (a) => IntelligenceAction.fromMap(a as Map<String, dynamic>),
                )
                .toList() ??
            [],
        generatedAt: DateTime.fromMillisecondsSinceEpoch(
          m['generatedAt'] as int? ?? 0,
        ),
        rawText: m['rawText'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
    'overallScore': overallScore,
    'calibration': calibration,
    'academicScore': academicScore,
    'competitionScore': competitionScore,
    'leadershipScore': leadershipScore,
    'uniquenessScore': uniquenessScore,
    'strengths': strengths,
    'gaps': gaps,
    'actions': actions.map((a) => a.toMap()).toList(),
    'generatedAt': generatedAt.millisecondsSinceEpoch,
    'rawText': rawText,
  };
}

// ─── Shield Analysis ──────────────────────────────────────────────────────────

class ShieldChecklistItem {
  final String category;
  final String status; // VERIFIED | WARNING | CRITICAL
  final String title;
  final String detail;
  final String actionPrompt;

  const ShieldChecklistItem({
    required this.category,
    required this.status,
    required this.title,
    required this.detail,
    required this.actionPrompt,
  });

  factory ShieldChecklistItem.fromMap(Map<String, dynamic> m) =>
      ShieldChecklistItem(
        category: m['category'] as String? ?? '',
        status: m['status'] as String? ?? 'WARNING',
        title: m['title'] as String? ?? '',
        detail: m['detail'] as String? ?? '',
        actionPrompt: m['actionPrompt'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
    'category': category,
    'status': status,
    'title': title,
    'detail': detail,
    'actionPrompt': actionPrompt,
  };
}

class ShieldAnalysis {
  final String? id;
  final String universityName;
  final String programName;
  final String overallStatus; // STRONG | CAUTION | CRITICAL
  final List<ShieldChecklistItem> checklist;
  final int narrativeCoherencyScore;
  final String? narrativeGap;
  final String topPriorityAction;
  final DateTime timestamp;

  const ShieldAnalysis({
    this.id,
    required this.universityName,
    required this.programName,
    required this.overallStatus,
    required this.checklist,
    required this.narrativeCoherencyScore,
    this.narrativeGap,
    required this.topPriorityAction,
    required this.timestamp,
  });

  factory ShieldAnalysis.fromMap(String id, Map<String, dynamic> m) =>
      ShieldAnalysis(
        id: id,
        universityName: m['universityName'] as String? ?? '',
        programName: m['programName'] as String? ?? '',
        overallStatus: m['overallStatus'] as String? ?? 'CAUTION',
        checklist: (m['checklist'] as List<dynamic>? ?? [])
            .map(
              (e) => ShieldChecklistItem.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        narrativeCoherencyScore: m['narrativeCoherencyScore'] as int? ?? 50,
        narrativeGap: m['narrativeGap'] as String?,
        topPriorityAction: m['topPriorityAction'] as String? ?? '',
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          m['timestampMs'] as int? ?? 0,
        ),
      );

  Map<String, dynamic> toMap() => {
    'universityName': universityName,
    'programName': programName,
    'overallStatus': overallStatus,
    'checklist': checklist.map((c) => c.toMap()).toList(),
    'narrativeCoherencyScore': narrativeCoherencyScore,
    if (narrativeGap != null) 'narrativeGap': narrativeGap,
    'topPriorityAction': topPriorityAction,
    'timestampMs': timestamp.millisecondsSinceEpoch,
  };
}

// ─── University Match ─────────────────────────────────────────────────────────

class UniversityMatchResult {
  final String universityName;
  final int readinessScore; // 0-100
  final List<String> strengths; // 2-3 items
  final List<String> gaps; // 2-3 items
  final String nextStep;

  const UniversityMatchResult({
    required this.universityName,
    required this.readinessScore,
    required this.strengths,
    required this.gaps,
    required this.nextStep,
  });

  factory UniversityMatchResult.fromMap(Map<String, dynamic> m) =>
      UniversityMatchResult(
        universityName: m['universityName'] as String? ?? '',
        readinessScore: m['readinessScore'] as int? ?? 0,
        strengths: (m['strengths'] as List<dynamic>?)?.cast<String>() ?? [],
        gaps: (m['gaps'] as List<dynamic>?)?.cast<String>() ?? [],
        nextStep: m['nextStep'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
    'universityName': universityName,
    'readinessScore': readinessScore,
    'strengths': strengths,
    'gaps': gaps,
    'nextStep': nextStep,
  };
}

class UniversityMatchReport {
  final String? id;
  final List<UniversityMatchResult> results;
  final List<String> customUniversities;
  final DateTime generatedAt;

  const UniversityMatchReport({
    this.id,
    required this.results,
    this.customUniversities = const [],
    required this.generatedAt,
  });

  factory UniversityMatchReport.fromMap(String id, Map<String, dynamic> m) =>
      UniversityMatchReport(
        id: id,
        results: (m['results'] as List<dynamic>? ?? [])
            .map(
              (e) => UniversityMatchResult.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        customUniversities:
            (m['customUniversities'] as List<dynamic>?)?.cast<String>() ?? [],
        generatedAt: DateTime.fromMillisecondsSinceEpoch(
          m['generatedAt'] as int? ?? 0,
        ),
      );

  Map<String, dynamic> toMap() => {
    'results': results.map((r) => r.toMap()).toList(),
    'customUniversities': customUniversities,
    'generatedAt': generatedAt.millisecondsSinceEpoch,
  };
}

// ─── Profile Simulator ───────────────────────────────────────────────────────

class SimulatorGoal {
  final String? id;
  final String description;
  final bool completed;
  final DateTime savedAt;

  const SimulatorGoal({
    this.id,
    required this.description,
    this.completed = false,
    required this.savedAt,
  });

  factory SimulatorGoal.fromMap(String id, Map<String, dynamic> m) =>
      SimulatorGoal(
        id: id,
        description: m['description'] as String? ?? '',
        completed: m['completed'] as bool? ?? false,
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          m['savedAtMs'] as int? ?? 0,
        ),
      );

  Map<String, dynamic> toMap() => {
    'description': description,
    'completed': completed,
    'savedAtMs': savedAt.millisecondsSinceEpoch,
  };

  SimulatorGoal copyWith({bool? completed}) => SimulatorGoal(
    id: id,
    description: description,
    completed: completed ?? this.completed,
    savedAt: savedAt,
  );
}

class SimulationCategoryDelta {
  final String category;
  final int currentScore;
  final int projectedScore;
  final int delta;
  final String explanation;

  const SimulationCategoryDelta({
    required this.category,
    required this.currentScore,
    required this.projectedScore,
    required this.delta,
    required this.explanation,
  });

  factory SimulationCategoryDelta.fromMap(Map<String, dynamic> m) =>
      SimulationCategoryDelta(
        category: m['category'] as String? ?? '',
        currentScore: m['currentScore'] as int? ?? 0,
        projectedScore: m['projectedScore'] as int? ?? 0,
        delta: m['delta'] as int? ?? 0,
        explanation: m['explanation'] as String? ?? '',
      );
}

class SimulationResult {
  final int currentTotal;
  final int projectedTotal;
  final List<SimulationCategoryDelta> categoryDeltas;
  final String combinedExplanation;

  const SimulationResult({
    required this.currentTotal,
    required this.projectedTotal,
    required this.categoryDeltas,
    required this.combinedExplanation,
  });

  int get delta => projectedTotal - currentTotal;

  factory SimulationResult.fromMap(Map<String, dynamic> m) => SimulationResult(
    currentTotal: m['currentTotal'] as int? ?? 0,
    projectedTotal: m['projectedTotal'] as int? ?? 0,
    categoryDeltas: (m['categoryDeltas'] as List<dynamic>? ?? [])
        .map(
          (e) => SimulationCategoryDelta.fromMap(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList(),
    combinedExplanation: m['combinedExplanation'] as String? ?? '',
  );
}

// ─── My Scholarships ─────────────────────────────────────────────────────────

class MyScholarship {
  final String? id;
  final String name;
  final String provider;
  final DateTime deadline;
  final String? url;
  final String region;
  final String category;
  final DateTime savedAt;

  const MyScholarship({
    this.id,
    required this.name,
    required this.provider,
    required this.deadline,
    this.url,
    required this.region,
    required this.category,
    required this.savedAt,
  });

  int get daysUntil => deadline.difference(DateTime.now()).inDays;
  bool get isPast => deadline.isBefore(DateTime.now());

  factory MyScholarship.fromMap(String id, Map<String, dynamic> m) =>
      MyScholarship(
        id: id,
        name: m['name'] as String? ?? '',
        provider: m['provider'] as String? ?? '',
        deadline: DateTime.fromMillisecondsSinceEpoch(m['deadlineMs'] as int),
        url: m['url'] as String?,
        region: m['region'] as String? ?? 'Global',
        category: m['category'] as String? ?? 'merit',
        savedAt: DateTime.fromMillisecondsSinceEpoch(m['savedAtMs'] as int),
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'provider': provider,
    'deadlineMs': deadline.millisecondsSinceEpoch,
    'url': url,
    'region': region,
    'category': category,
    'savedAtMs': savedAt.millisecondsSinceEpoch,
  };
}

// ─── University Applications ──────────────────────────────────────────────────

enum ApplicationStatus {
  researching,
  preparing,
  submitted,
  interview,
  offer,
  accepted,
  rejected;

  String get label => switch (this) {
    ApplicationStatus.researching => 'Researching',
    ApplicationStatus.preparing => 'Preparing',
    ApplicationStatus.submitted => 'Submitted',
    ApplicationStatus.interview => 'Interview',
    ApplicationStatus.offer => 'Offer',
    ApplicationStatus.accepted => 'Accepted',
    ApplicationStatus.rejected => 'Rejected',
  };
}

class UniversityApplication {
  final String? id;
  final String name;
  final String program;
  final DateTime deadline;
  final String? portalUrl;
  final ApplicationStatus status;
  final DateTime savedAt;

  const UniversityApplication({
    this.id,
    required this.name,
    required this.program,
    required this.deadline,
    this.portalUrl,
    required this.status,
    required this.savedAt,
  });

  factory UniversityApplication.fromMap(String id, Map<String, dynamic> m) =>
      UniversityApplication(
        id: id,
        name: m['name'] as String,
        program: m['program'] as String,
        deadline: DateTime.fromMillisecondsSinceEpoch(m['deadlineMs'] as int),
        portalUrl: m['portalUrl'] as String?,
        status: ApplicationStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String? ?? 'researching'),
          orElse: () => ApplicationStatus.researching,
        ),
        savedAt: DateTime.fromMillisecondsSinceEpoch(m['savedAtMs'] as int),
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'program': program,
    'deadlineMs': deadline.millisecondsSinceEpoch,
    'portalUrl': portalUrl,
    'status': status.name,
    'savedAtMs': savedAt.millisecondsSinceEpoch,
  };

  UniversityApplication copyWith({
    String? id,
    String? name,
    String? program,
    DateTime? deadline,
    String? portalUrl,
    ApplicationStatus? status,
  }) => UniversityApplication(
    id: id ?? this.id,
    name: name ?? this.name,
    program: program ?? this.program,
    deadline: deadline ?? this.deadline,
    portalUrl: portalUrl ?? this.portalUrl,
    status: status ?? this.status,
    savedAt: savedAt,
  );
}

// ─── Portfolio View ───────────────────────────────────────────────────────────

class PortfolioView {
  final String id;
  final DateTime timestamp;
  final String? viewerLocation;
  final int? duration;
  final String sessionId;

  const PortfolioView({
    required this.id,
    required this.timestamp,
    this.viewerLocation,
    this.duration,
    required this.sessionId,
  });

  factory PortfolioView.fromMap(String id, Map<String, dynamic> m) =>
      PortfolioView(
        id: id,
        timestamp: m['timestampMs'] != null
            ? DateTime.fromMillisecondsSinceEpoch(m['timestampMs'] as int)
            : DateTime.now(),
        viewerLocation: m['viewerLocation'] as String?,
        duration: m['duration'] as int?,
        sessionId: m['sessionId'] as String? ?? '',
      );
}
