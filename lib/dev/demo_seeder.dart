import '../data/competitions_data.dart';
import '../data/scholarships_data.dart';
import '../data/universities_data.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

// Same djb2 hash gci_screen.dart's private _anonymousId uses for the public
// leaderboard entry — duplicated here (rather than exported) since that
// function is intentionally kept file-private, deterministic either way.
String _anonymousId(String uid) {
  var h = uid.codeUnits.fold<int>(
    5381,
    (h, c) => ((h << 5) + h + c) & 0xFFFFFFFF,
  );
  return h.toRadixString(16).padLeft(8, '0');
}

/// Demo data seeder for taking clean screenshots. Populates the current
/// user's Firestore documents with a realistic, impressive profile.
/// Triggered from a kDebugMode-only button in Settings — safe to delete
/// this file and its call site once no longer needed.
///
/// Idempotent: safe to run repeatedly against the same account without
/// creating duplicates. `subjects`/`achievements`/`leadership`/
/// `universityApplications` use Firestore auto-generated IDs (via `.add()`),
/// so unlike `myCompetitions`/`myScholarships` (which already overwrite a
/// deterministic name-derived doc ID) a second run would otherwise append
/// duplicate documents rather than replace them — this clears each of those
/// four collections first. XP uses FirestoreService.addXp's increment
/// semantics, so this reads the current value and only adds the shortfall
/// rather than adding the full amount every run. Study Battle results are
/// also per-attempt auto-ID documents, so existing seeded results for the
/// same quiz are deleted before adding the new one.
Future<void> seedDemoData(FirestoreService fs, String uid) async {
  // Named (not "demoName"/"Demo Student") deliberately — this is seeded as a
  // dedicated public-facing demo account rather than a private dev-testing
  // tool, and a specific plausible persona reads as more genuine than an
  // obviously-fake placeholder. Kept distinct from the `name` loop variable
  // used below for competitions/scholarships/applications.
  const demoName = 'Amelia Chen';
  const yearLevel = 'Year 13';
  const interests = ['Computer Science', 'Mathematics', 'Debating'];

  await fs.saveProfile(
    uid,
    const UserProfile(
      name: demoName,
      school: 'Dubai College',
      curriculum: 'A-Level',
      yearLevel: yearLevel,
      initials: 'AC',
      interests: interests,
      primaryGoal: 'Read Computer Science at a top-10 global university',
      targetUniversity: 'University of Oxford',
      portfolioPublic: true,
    ),
  );

  // Clear anything a previous run of this seeder already added to the four
  // auto-ID collections below, so re-running never appends duplicates. `id`
  // is nullable on these models (null only for not-yet-saved instances
  // constructed in-memory) — always populated here since these come
  // straight from a Firestore read.
  for (final s in await fs.subjectsStream(uid).first) {
    if (s.id != null) await fs.deleteSubject(uid, s.id!);
  }
  for (final a in await fs.achievementsStream(uid).first) {
    if (a.id != null) await fs.deleteAchievement(uid, a.id!);
  }
  for (final l in await fs.leadershipStream(uid).first) {
    if (l.id != null) await fs.deleteLeadershipRole(uid, l.id!);
  }
  for (final ap in await fs.universityApplicationsStream(uid).first) {
    if (ap.id != null) await fs.deleteUniversityApplication(uid, ap.id!);
  }

  const subjects = [
    Subject(
      name: 'Mathematics',
      code: 'MATH301',
      score: 97,
      maxScore: 100,
      colorKey: 'primary',
      iconKey: 'math',
    ),
    Subject(
      name: 'Computer Science',
      code: 'CS302',
      score: 95,
      maxScore: 100,
      colorKey: 'teal',
      iconKey: 'code',
    ),
    Subject(
      name: 'Physics',
      code: 'PHY303',
      score: 91,
      maxScore: 100,
      colorKey: 'violet',
      iconKey: 'physics',
    ),
    Subject(
      name: 'Chemistry',
      code: 'CHEM304',
      score: 88,
      maxScore: 100,
      colorKey: 'emerald',
      iconKey: 'chemistry',
    ),
    Subject(
      name: 'English Literature',
      code: 'ENG305',
      score: 86,
      maxScore: 100,
      colorKey: 'rose',
      iconKey: 'english',
    ),
  ];
  for (final s in subjects) {
    await fs.addSubject(uid, s);
  }

  final achievements = [
    Achievement(
      title: 'Global Finalist - International Youth Math Challenge',
      organization: 'IYMC',
      description:
          'Placed in the top 20 of over 4,000 entrants worldwide, competing against students from 60+ countries in the final round.',
      date: DateTime(2026, 3, 12),
      level: 'International',
      colorKey: 'gold',
      iconKey: 'trophy',
    ),
    Achievement(
      title: 'National Science Fair - 1st Place, Engineering Category',
      organization: 'UAE Ministry of Education',
      description:
          'Awarded first place for an original robotics research project, judged by a national panel of engineers and academics.',
      date: DateTime(2025, 11, 20),
      level: 'National',
      colorKey: 'emerald',
      iconKey: 'medal',
    ),
    Achievement(
      title: 'School Debate Championship - Winner',
      organization: 'Dubai College',
      description:
          'Captained the winning team across six rounds of competitive debate on current affairs and policy.',
      date: DateTime(2025, 5, 8),
      level: 'School',
      colorKey: 'violet',
      iconKey: 'star',
    ),
  ];
  for (final a in achievements) {
    await fs.addAchievement(uid, a);
  }

  final leadership = [
    LeadershipRole(
      role: 'President',
      organization: 'Computer Science Society',
      period: 'Sep 2025 – Present',
      memberCount: 45,
      colorKey: 'teal',
      iconKey: 'code',
    ),
    LeadershipRole(
      role: 'Founder',
      organization: 'Peer Tutoring Initiative',
      period: 'Jan 2025 – Present',
      memberCount: 20,
      colorKey: 'primary',
      iconKey: 'group',
    ),
  ];
  for (final l in leadership) {
    await fs.addLeadershipRole(uid, l);
  }

  // Pick real competitions with the furthest-out deadlines for good countdowns.
  const wantedCompetitions = [
    'Global Academic Championship',
    'Diamond Challenge 2027',
    'Regeneron ISEF 2027 - National Qualifier',
  ];
  final now = DateTime.now();
  for (final name in wantedCompetitions) {
    final entry = kCompetitions.firstWhere((c) => c.name == name);
    await fs.saveMyCompetition(
      uid,
      MyCompetition(
        name: entry.name,
        deadline: entry.deadline,
        url: entry.url,
        categoryKey: entry.categoryKey,
        savedAt: now,
      ),
    );
  }

  // Pick real scholarships with far-out deadlines.
  const wantedScholarships = [
    'NYU Abu Dhabi Undergraduate Scholarship',
    'UWC (United World Colleges) Scholarship',
  ];
  for (final name in wantedScholarships) {
    final entry = kScholarships.firstWhere((s) => s.name == name);
    await fs.saveMyScholarship(
      uid,
      MyScholarship(
        name: entry.name,
        provider: entry.provider,
        deadline: entry.deadline,
        url: entry.url,
        region: entry.region,
        category: entry.category,
        savedAt: now,
      ),
    );
  }

  // Real university applications — target university plus one reach school.
  const wantedApplications = [
    (
      'University of Oxford',
      'Computer Science',
      ApplicationStatus.preparing,
      2026,
      10,
      15,
    ),
    (
      'Imperial College London',
      'Computing',
      ApplicationStatus.researching,
      2027,
      1,
      29,
    ),
  ];
  for (final (name, program, status, y, m, d) in wantedApplications) {
    final entry = kUniversities.firstWhere((u) => u.name == name);
    await fs.addUniversityApplication(
      uid,
      UniversityApplication(
        name: entry.name,
        program: program,
        deadline: DateTime(y, m, d),
        portalUrl: entry.url,
        status: status,
        savedAt: now,
      ),
    );
  }

  // ─── Gamification / GCI ────────────────────────────────────────────────────
  // Everything below was previously missing entirely, leaving the seeded
  // account at gciScore: null, totalXp: 0, earnedBadges: []. Values are
  // chosen to read as a genuinely dedicated, high-achieving student rather
  // than a suspicious maxed-out account: strong but non-round, comfortably
  // below any ceiling.

  // Score is on a /1000 scale (see gci_screen.dart's _gciColor thresholds);
  // 861 clears the top emerald-tier cutoff (800+) without being a suspicious
  // 1000. Count fields mirror what was actually seeded above.
  await fs.saveGciEntry(
    uid: uid,
    score: 861,
    anonymousId: _anonymousId(uid),
    name: demoName,
    schoolYear: yearLevel,
    interests: interests,
    subjectCount: 5,
    achievementCount: 3,
    leadershipCount: 2,
    competitionCount: 3,
    coachCount: 3,
  );

  // Level = floor(sqrt(totalXp / 50)) + 1 (see Gamification.levelForXp), so
  // 4500 XP lands at level 10 with ~47% progress into level 11 — solidly
  // mid-tier and visibly still climbing, not freshly leveled or capped out.
  // addXp increments rather than sets, so re-running this seeder would
  // otherwise pile up another +4500 every time — read the current value and
  // only add the shortfall.
  const targetXp = 4500;
  final currentXp = (await fs.profileStream(uid).first)?.totalXp ?? 0;
  if (currentXp < targetXp) await fs.addXp(uid, targetXp - currentXp);

  // All but 'dedicated', which Gamification.computeEarnedBadgeIds only
  // unlocks at a 30-day streak — awarding it alongside the 16-day streak
  // below would be internally inconsistent with the app's own unlock logic.
  await fs.awardBadges(uid, [
    'first_steps',
    'getting_started',
    'on_track',
    'well_rounded',
  ]);

  // Competition Readiness Check (12 questions) — 10/12 correct (83%), score
  // reflects _kBaseCorrectPoints=10 plus a modest average speed bonus per
  // correct answer (study_battle_screen.dart), not the maximum possible 180.
  // Each attempt is its own auto-ID document, so clear any previously
  // seeded result for this quiz first to avoid piling up duplicates.
  const battleQuizId = 'competition-readiness-check';
  await fs.deleteStudyBattleResultsFor(uid: uid, quizId: battleQuizId);
  await fs.saveStudyBattleResult(
    uid: uid,
    quizId: battleQuizId,
    score: 118,
    correctCount: 10,
    totalQuestions: 12,
    displayName: demoName,
  );

  // 16-day streak: past the 'on_track' badge's 7-day threshold, nowhere
  // near the 'dedicated' badge's 30-day one (kept consistent with the badge
  // list above) — genuinely impressive without reading as implausible.
  await fs.recordDailyActivity(uid, newStreak: 16, activeDate: now);
}
