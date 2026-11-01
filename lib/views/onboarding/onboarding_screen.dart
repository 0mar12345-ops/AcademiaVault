import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/scholarships_data.dart';
import '../../data/universities_data.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../services/gamification_service.dart';
import '../../widgets/cookie_consent.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/university_picker.dart';

// ─── Static data ─────────────────────────────────────────────────────────────

class _Category {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  const _Category({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _Goal {
  final String label;
  final IconData icon;
  final Color color;
  const _Goal({required this.label, required this.icon, required this.color});
}

const _kYearOptions = [
  'Year 10',
  'Year 11',
  'Year 12',
  'Grade 11',
  'Grade 12',
  'IB Year 1',
  'IB Year 2',
  'A-Level Year 1',
  'A-Level Year 2',
];

const _kCurriculumOptions = [
  'British / A-Level',
  'IB Diploma',
  'American / AP',
  'CBSE / Indian',
  'Other',
];

final _kCategories = <_Category>[
  _Category(
    key: 'math',
    label: 'Math',
    icon: Icons.functions_rounded,
    color: AppColors.primary,
  ),
  _Category(
    key: 'physics',
    label: 'Physics',
    icon: Icons.science_rounded,
    color: AppColors.teal,
  ),
  _Category(
    key: 'science',
    label: 'Science',
    icon: Icons.biotech_rounded,
    color: AppColors.emerald,
  ),
  _Category(
    key: 'engineering',
    label: 'Engineering',
    icon: Icons.build_rounded,
    color: AppColors.teal,
  ),
  _Category(
    key: 'computerScience',
    label: 'Computer Science',
    icon: Icons.code_rounded,
    color: AppColors.emerald,
  ),
  _Category(
    key: 'business',
    label: 'Business',
    icon: Icons.business_center_rounded,
    color: AppColors.rose,
  ),
  // Key intentionally set to 'humanities' rather than the legacy 'essay' —
  // the live competitions dataset now has 3x more entries tagged
  // 'humanities' than 'essay', so this label matches more real content in
  // the Matchmaker's "For You" filter.
  _Category(
    key: 'humanities',
    label: 'Essay & Humanities',
    icon: Icons.article_rounded,
    color: AppColors.violet,
  ),
  _Category(
    key: 'writing',
    label: 'Writing',
    icon: Icons.edit_note_rounded,
    color: AppColors.primary,
  ),
  // Merged with the old standalone "Arts & Design" bucket to avoid a
  // confusing near-duplicate; key points at 'visualArts', which has more
  // entries than the legacy 'arts' key in the competitions dataset.
  _Category(
    key: 'visualArts',
    label: 'Visual Arts & Design',
    icon: Icons.palette_rounded,
    color: AppColors.amber,
  ),
];

final _kGoals = <_Goal>[
  _Goal(
    label: 'Get into a top university',
    icon: Icons.school_rounded,
    color: AppColors.teal,
  ),
  _Goal(
    label: 'Win an international competition',
    icon: Icons.emoji_events_rounded,
    color: AppColors.amber,
  ),
  _Goal(
    label: 'Build my portfolio',
    icon: Icons.auto_awesome_rounded,
    color: AppColors.violet,
  ),
  _Goal(
    label: 'Find scholarships',
    icon: Icons.savings_rounded,
    color: AppColors.emerald,
  ),
  _Goal(
    label: 'All of the above',
    icon: Icons.rocket_launch_rounded,
    color: AppColors.primary,
  ),
];

List<String> _analyzingLines(String? targetUniversity) => [
  'Analyzing your profile...',
  'Finding your competitions...',
  (targetUniversity != null && targetUniversity.isNotEmpty)
      ? 'Calibrating your path to $targetUniversity...'
      : 'Building your Strategy Hub...',
];

// ─── Screen ──────────────────────────────────────────────────────────────────

enum _Phase { questions, analyzing, result }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Phase _phase = _Phase.questions;
  int _q = 0;
  bool _advancing = false;
  bool _saving = false;

  final _nameController = TextEditingController();
  String? _yearLevel;
  String? _curriculum;
  final Set<String> _interests = {};
  String? _goal;
  String? _targetUniversity;
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    // Pre-fill name when signing in with Google
    final googleName = ref.read(authStateProvider).valueOrNull?.displayName;
    if (googleName?.isNotEmpty == true) {
      _nameController.text = googleName!.split(' ').first;
    }
    // Carry over whatever theme the visitor already picked (e.g. via the
    // landing page toggle while signed out) instead of resetting to Dark.
    _themeMode = ref.read(themeModeProvider);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _firstName {
    final n = _nameController.text.trim();
    return n.isEmpty ? '' : n.split(' ').first;
  }

  // ─── Navigation ────────────────────────────────────────────────────────────

  void _goToQuestion(int index) {
    if (!mounted) return;
    setState(() {
      _q = index;
      _advancing = false;
    });
  }

  void _selectYear(String y) {
    if (_advancing) return;
    setState(() {
      _yearLevel = y;
      _advancing = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () => _goToQuestion(2));
  }

  void _selectCurriculum(String c) {
    if (_advancing) return;
    setState(() {
      _curriculum = c;
      _advancing = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () => _goToQuestion(3));
  }

  void _selectGoal(String g) {
    if (_advancing) return;
    setState(() {
      _goal = g;
      _advancing = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () => _goToQuestion(5));
  }

  void _selectUniversity(String name) {
    if (_advancing) return;
    setState(() {
      _targetUniversity = name;
      _advancing = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _phase = _Phase.analyzing);
    });
  }

  void _skipUniversity() {
    if (mounted) setState(() => _phase = _Phase.analyzing);
  }

  void _onAnalyzingDone() {
    if (mounted) setState(() => _phase = _Phase.result);
  }

  // ─── Save & complete ───────────────────────────────────────────────────────

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final uid = ref.read(currentUidProvider);
      if (uid == null) return;
      final name = _nameController.text.trim();
      final initials = name
          .split(' ')
          .take(2)
          .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
          .join();
      final profile = UserProfile(
        name: name,
        school: '',
        curriculum: _curriculum ?? '',
        yearLevel: _yearLevel ?? '',
        initials: initials,
        interests: _interests.toList(),
        primaryGoal: _goal ?? '',
        targetUniversity: _targetUniversity ?? '',
      );
      await ref.read(firestoreServiceProvider).saveProfile(uid, profile);
      await ref.read(themeModeProvider.notifier).setMode(_themeMode, uid: uid);
      await ref
          .read(firestoreServiceProvider)
          .addXp(uid, Gamification.xpPerOnboarding);
      await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
      if (mounted) context.go('/dashboard');
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save profile: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ─── Recommendations ───────────────────────────────────────────────────────

  List<_Recommendation> _buildRecommendations() {
    final competitionRecs = <_Recommendation>[];
    if (_interests.contains('math') || _interests.contains('physics')) {
      competitionRecs.add(
        _Recommendation(
          title: 'IYMC - International Youth Math Challenge',
          subtitle: 'Opens soon',
          icon: Icons.functions_rounded,
          color: AppColors.primary,
        ),
      );
    }
    if (_interests.contains('writing') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'John Locke Institute Essay Competition',
          subtitle: 'Recommended for your interests',
          icon: Icons.edit_note_rounded,
          color: AppColors.primary,
        ),
      );
    }
    if (_interests.contains('humanities') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'MIT Inspire Research Competition',
          subtitle: 'Recommended for your interests',
          icon: Icons.article_rounded,
          color: AppColors.violet,
        ),
      );
    }
    if (_interests.contains('computerScience') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'Congressional App Challenge',
          subtitle: 'Build & submit your project',
          icon: Icons.code_rounded,
          color: AppColors.emerald,
        ),
      );
    }
    if (_interests.contains('science') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'ISEF - International Science & Engineering Fair',
          subtitle: 'Applications open',
          icon: Icons.biotech_rounded,
          color: AppColors.emerald,
        ),
      );
    }
    if (_interests.contains('engineering') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'American Rocketry Challenge (TARC)',
          subtitle: 'Build & launch your project',
          icon: Icons.build_rounded,
          color: AppColors.teal,
        ),
      );
    }
    if (_interests.contains('business') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'DECA Competitive Events',
          subtitle: 'Recommended for your interests',
          icon: Icons.business_center_rounded,
          color: AppColors.rose,
        ),
      );
    }
    if (_interests.contains('visualArts') && competitionRecs.length < 3) {
      competitionRecs.add(
        _Recommendation(
          title: 'Sony World Photography Awards Youth Competition',
          subtitle: 'Recommended for your interests',
          icon: Icons.palette_rounded,
          color: AppColors.amber,
        ),
      );
    }
    if (competitionRecs.isEmpty) {
      competitionRecs.add(
        _Recommendation(
          title: 'Explore your Strategy Hub',
          subtitle: 'Personalised competition matches',
          icon: Icons.explore_rounded,
          color: AppColors.primary,
        ),
      );
    }

    final recs = <_Recommendation>[...competitionRecs.take(2)];

    final goal = _goal ?? '';
    final wantsScholarships =
        goal == 'Find scholarships' || goal == 'All of the above';
    final wantsPortfolio =
        goal == 'Build my portfolio' || goal == 'All of the above';

    if (wantsScholarships) {
      final upcoming = List<ScholarshipEntry>.from(kScholarships)
        ..removeWhere((s) => s.isPast)
        ..sort((a, b) => a.deadline.compareTo(b.deadline));
      for (final s in upcoming.take(2)) {
        recs.add(
          _Recommendation(
            title: s.name,
            subtitle: 'Recommended scholarship',
            icon: Icons.savings_rounded,
            color: AppColors.emerald,
          ),
        );
      }
    }

    if (wantsPortfolio) {
      recs.add(
        _Recommendation(
          title: 'Build your Portfolio',
          subtitle: 'Showcase your work — find it in My Profile',
          icon: Icons.auto_awesome_rounded,
          color: AppColors.violet,
        ),
      );
    }

    if (recs.isEmpty) {
      recs.add(
        _Recommendation(
          title: 'Explore your Strategy Hub',
          subtitle: 'Personalised competition matches',
          icon: Icons.explore_rounded,
          color: AppColors.primary,
        ),
      );
    }

    return recs.take(5).toList();
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: switch (_phase) {
          _Phase.questions => _buildQuestions(),
          _Phase.analyzing => _AnalyzingView(
            onDone: _onAnalyzingDone,
            targetUniversity: _targetUniversity,
          ),
          _Phase.result => _buildResult(),
        },
      ),
    );
  }

  Widget _buildQuestions() {
    // Reserve exactly as much bottom space as the globally-mounted cookie
    // banner (see cookie_consent.dart) currently occupies, so it never
    // overlaps a question's Continue button — e.g. the subjects question.
    final bannerHeight = ref.watch(cookieBannerHeightProvider);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: KeyedSubtree(
                    key: ValueKey(_q),
                    child: _buildQuestion(_q),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _DotIndicator(count: 6, index: _q),
              if (bannerHeight > 0)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: bannerHeight,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(int q) {
    switch (q) {
      case 0:
        return _NameQuestion(
          controller: _nameController,
          onContinue: () => _goToQuestion(1),
        );
      case 1:
        return _YearQuestion(
          name: _firstName,
          selected: _yearLevel,
          onSelect: _selectYear,
        );
      case 2:
        return _CurriculumQuestion(
          name: _firstName,
          selected: _curriculum,
          onSelect: _selectCurriculum,
        );
      case 3:
        return _SubjectsQuestion(
          name: _firstName,
          selected: _interests,
          onToggle: (key) => setState(
            () => _interests.contains(key)
                ? _interests.remove(key)
                : _interests.add(key),
          ),
          onContinue: () => _goToQuestion(4),
        );
      case 4:
        return _GoalQuestion(selected: _goal, onSelect: _selectGoal);
      default:
        return _UniversityQuestion(
          name: _firstName,
          selected: _targetUniversity,
          onSelect: _selectUniversity,
          onSkip: _skipUniversity,
        );
    }
  }

  Widget _buildResult() {
    final name = _firstName.isNotEmpty ? _firstName : 'Scholar';
    final recs = _buildRecommendations();
    final targetUni = findUniversityByName(_targetUniversity);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ShieldLogo(size: 56),
              const SizedBox(height: 24),
              Text(
                'Welcome to AcademiaVault, $name.',
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Your profile is ready. Here\'s what we found for you.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              // Summary card
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.school_rounded,
                          size: 17,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _yearLevel ?? '-',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _interests.map((key) {
                        final cat = _kCategories.firstWhere(
                          (c) => c.key == key,
                          orElse: () => _kCategories.first,
                        );
                        return CategoryBadge(
                          label: cat.label,
                          color: cat.color,
                          icon: cat.icon,
                        );
                      }).toList(),
                    ),
                    if ((_goal ?? '').isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.flag_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _goal!,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (targetUni != null) ...[
                const SizedBox(height: 20),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.flag_circle_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Your target university',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        targetUni.name,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final fact in targetUni.keyFacts.take(2))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(
                                  Icons.circle,
                                  size: 4,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  fact,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Explore all ${kUniversities.length} universities in our directory',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _ThemeModeSection(
                selected: _themeMode,
                onSelect: (m) => setState(() => _themeMode = m),
              ),
              const SizedBox(height: 28),

              Text(
                'Recommended for you',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              ...recs.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecommendationTile(rec: r),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _finish,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withAlpha(120),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Enter My Vault →',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '+${Gamification.xpPerOnboarding} XP — you\'ll earn more as you complete quizzes, lessons, and track competitions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Recommendation {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _Recommendation({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _RecommendationTile extends StatelessWidget {
  final _Recommendation rec;
  const _RecommendationTile({required this.rec});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rec.color.withAlpha(30),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(rec.icon, size: 19, color: rec.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  rec.subtitle,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Theme mode selector ─────────────────────────────────────────────────────

class _ThemeModeSection extends StatelessWidget {
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelect;
  const _ThemeModeSection({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette_rounded, size: 17, color: AppColors.violet),
              SizedBox(width: 10),
              Text(
                'Choose your look',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ThemePreviewOption(
                  label: 'Dark',
                  palette: AppColors.dark,
                  selected: selected == ThemeMode.dark,
                  onTap: () => onSelect(ThemeMode.dark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ThemePreviewOption(
                  label: 'Light',
                  palette: AppColors.light,
                  selected: selected == ThemeMode.light,
                  onTap: () => onSelect(ThemeMode.light),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewOption extends StatelessWidget {
  final String label;
  final AppColorPalette palette;
  final bool selected;
  final VoidCallback onTap;
  const _ThemePreviewOption({
    required this.label,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 64,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 8,
                      width: 34,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: palette.border),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 14,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shield logo ──────────────────────────────────────────────────────────────

class _ShieldLogo extends StatelessWidget {
  final double size;
  const _ShieldLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/app_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        Icons.shield_rounded,
        color: AppColors.primary,
        size: size * 0.55,
      ),
    );
  }
}

// ─── Dot indicator ─────────────────────────────────────────────────────────────

class _DotIndicator extends StatelessWidget {
  final int count;
  final int index;
  const _DotIndicator({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// ─── Question 1: Name ─────────────────────────────────────────────────────────

class _NameQuestion extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onContinue;
  const _NameQuestion({required this.controller, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "What's your name?",
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontSize: 34),
          ),
          const SizedBox(height: 40),
          TextField(
            controller: controller,
            autofocus: true,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (v) {
              if (v.trim().isNotEmpty) onContinue();
            },
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              filled: false,
              hintText: 'First name is fine',
              hintStyle: TextStyle(
                color: AppColors.textMuted,
                fontSize: 26,
                fontWeight: FontWeight.w500,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.border, width: 1.5),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 36),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty;
              return AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: hasText ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !hasText,
                  child: _ContinueButton(onTap: onContinue),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Question 2: Year ─────────────────────────────────────────────────────────

class _YearQuestion extends StatelessWidget {
  final String name;
  final String? selected;
  final ValueChanged<String> onSelect;
  const _YearQuestion({
    required this.name,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty
              ? 'Which year are you in?'
              : 'Which year are you in, $name?',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 28),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            physics: const AlwaysScrollableScrollPhysics(),
            children: _kYearOptions.map((y) {
              final isSelected = y == selected;
              return _SelectableCard(
                label: y,
                selected: isSelected,
                color: AppColors.primary,
                onTap: () => onSelect(y),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─── Question 3: Curriculum ────────────────────────────────────────────────────

class _CurriculumQuestion extends StatelessWidget {
  final String name;
  final String? selected;
  final ValueChanged<String> onSelect;
  const _CurriculumQuestion({
    required this.name,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty
              ? 'What curriculum do you follow?'
              : 'What curriculum do you follow, $name?',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 28),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            physics: const AlwaysScrollableScrollPhysics(),
            children: _kCurriculumOptions.map((c) {
              final isSelected = c == selected;
              return _SelectableCard(
                label: c,
                selected: isSelected,
                color: AppColors.primary,
                onTap: () => onSelect(c),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─── Question 4: Subjects ──────────────────────────────────────────────────────

class _SubjectsQuestion extends StatelessWidget {
  final String name;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onContinue;
  const _SubjectsQuestion({
    required this.name,
    required this.selected,
    required this.onToggle,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty
              ? 'What subjects excite you most?'
              : 'What subjects excite you most, $name?',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            physics: const AlwaysScrollableScrollPhysics(),
            children: _kCategories.map((cat) {
              final isSelected = selected.contains(cat.key);
              return _SelectableCard(
                label: cat.label,
                icon: cat.icon,
                selected: isSelected,
                color: cat.color,
                onTap: () => onToggle(cat.key),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: selected.isNotEmpty ? 1 : 0,
          child: IgnorePointer(
            ignoring: selected.isEmpty,
            child: _ContinueButton(onTap: onContinue),
          ),
        ),
      ],
    );
  }
}

// ─── Question 5: Goal ─────────────────────────────────────────────────────────

class _GoalQuestion extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  const _GoalQuestion({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "What's your biggest goal right now?",
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 28),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: _kGoals.map((g) {
                final isSelected = g.label == selected;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SelectableCard(
                    label: g.label,
                    icon: g.icon,
                    selected: isSelected,
                    color: g.color,
                    dense: true,
                    onTap: () => onSelect(g.label),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Question 6: Target university ─────────────────────────────────────────────

class _UniversityQuestion extends StatelessWidget {
  final String name;
  final String? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onSkip;
  const _UniversityQuestion({
    required this.name,
    required this.selected,
    required this.onSelect,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return UniversityPicker(
      title: name.isEmpty
          ? 'Where are you aiming to study?'
          : 'Where are you aiming to study, $name?',
      subtitle:
          'This helps us personalise your competition and scholarship recommendations.',
      selected: selected,
      onSelect: onSelect,
      onSkip: onSkip,
    );
  }
}

// ─── Shared: selectable card ───────────────────────────────────────────────────

class _SelectableCard extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final bool dense;

  const _SelectableCard({
    required this.label,
    this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: dense
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: selected ? color.withAlpha(22) : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? color.withAlpha(160) : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: dense
          ? Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: selected
                          ? color.withAlpha(35)
                          : AppColors.surfaceBright,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: selected ? color : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected ? color : AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 20, color: color),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withAlpha(35)
                            : AppColors.surfaceBright,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 21,
                        color: selected ? color : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? color : AppColors.textSecondary,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
    );

    return ClickableCursor(
      child: GestureDetector(onTap: onTap, child: card),
    );
  }
}

// ─── Continue button ────────────────────────────────────────────────────────

class _ContinueButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ContinueButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'Continue',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Analyzing sequence ─────────────────────────────────────────────────────

class _AnalyzingView extends StatefulWidget {
  final VoidCallback onDone;
  final String? targetUniversity;
  const _AnalyzingView({required this.onDone, this.targetUniversity});

  @override
  State<_AnalyzingView> createState() => _AnalyzingViewState();
}

class _AnalyzingViewState extends State<_AnalyzingView>
    with TickerProviderStateMixin {
  late final AnimationController _progress;
  late final AnimationController _pulse;
  late final List<String> _lines = _analyzingLines(widget.targetUniversity);
  int _lineIndex = 0;
  Timer? _lineTimer;
  Timer? _doneTimer;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _lineTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_lineIndex >= _lines.length - 1) {
        timer.cancel();
        return;
      }
      setState(() => _lineIndex++);
    });

    _doneTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    _pulse.dispose();
    _lineTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) => Transform.scale(
                    scale: 1 + _pulse.value * 0.1,
                    child: child,
                  ),
                  child: const _ShieldLogo(size: 68),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 24,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _lines[_lineIndex],
                      key: ValueKey(_lineIndex),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _progress.value,
                    minHeight: 3,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
