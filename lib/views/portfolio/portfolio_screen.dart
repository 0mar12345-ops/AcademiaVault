import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/firestore_service.dart';
import '../../widgets/glass_card.dart';

// ─── Portfolio provider (reads public portfolio collection) ───────────────────

final _portfolioProvider = StreamProvider.autoDispose
    .family<PortfolioSnapshot?, String>((ref, uid) {
      return FirestoreService.instance.portfolioStream(uid);
    });

// ─── Screen ──────────────────────────────────────────────────────────────────

class PortfolioScreen extends ConsumerStatefulWidget {
  final String uid;
  const PortfolioScreen({super.key, required this.uid});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  bool _viewRecorded = false;

  @override
  Widget build(BuildContext context) {
    final portfolioAsync = ref.watch(_portfolioProvider(widget.uid));
    final currentUid = ref.watch(currentUidProvider);
    final isOwner = currentUid == widget.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: portfolioAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            'Could not load portfolio: $e',
            style: TextStyle(color: AppColors.rose, fontSize: 13),
          ),
        ),
        data: (snap) {
          if (snap == null) {
            return _NotPublished(isOwner: isOwner);
          }
          if (!snap.portfolioPublic && !isOwner) {
            return _PrivatePortfolio();
          }
          // Record once per screen mount for non-owners viewing a public portfolio.
          if (!isOwner && !_viewRecorded) {
            _viewRecorded = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              FirestoreService.instance.recordPortfolioView(widget.uid);
            });
          }
          return _PortfolioBody(
            snap: snap,
            uid: widget.uid,
            isOwner: isOwner,
            ref: ref,
          );
        },
      ),
    );
  }
}

// ─── Not published yet ────────────────────────────────────────────────────────

class _NotPublished extends StatelessWidget {
  final bool isOwner;
  const _NotPublished({required this.isOwner});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off_rounded,
                color: AppColors.textMuted,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                isOwner ? 'No portfolio published yet' : 'Portfolio not found',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap "My Portfolio" in the Vault to publish your profile.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (Navigator.canPop(context))
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Go Back',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivatePortfolio extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_rounded, color: AppColors.textMuted, size: 48),
              const SizedBox(height: 16),
              Text(
                'This portfolio is private',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'The owner has made their portfolio private.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Portfolio body ───────────────────────────────────────────────────────────

class _PortfolioBody extends StatelessWidget {
  final PortfolioSnapshot snap;
  final String uid;
  final bool isOwner;
  final WidgetRef ref;

  const _PortfolioBody({
    required this.snap,
    required this.uid,
    required this.isOwner,
    required this.ref,
  });

  void _share(BuildContext context) {
    const baseUrl = 'https://app.academiavault.com';
    final url = '$baseUrl/portfolio/$uid';
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Portfolio link copied.'),
        backgroundColor: AppColors.emerald,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _togglePublic(BuildContext context, bool isPublic) async {
    try {
      await FirestoreService.instance.publishPortfolio(
        uid,
        PortfolioSnapshot(
          name: snap.name,
          yearLevel: snap.yearLevel,
          interests: snap.interests,
          gciScore: snap.gciScore,
          portfolioPublic: !isPublic,
          updatedAt: DateTime.now(),
          subjects: snap.subjects,
          achievements: snap.achievements,
          leadership: snap.leadership,
          competitions: snap.competitions,
        ),
      );
      // Also update the user's profile doc
      final profile = ref.read(profileProvider).valueOrNull;
      if (profile != null) {
        await FirestoreService.instance.saveProfile(
          uid,
          UserProfile(
            name: profile.name,
            school: profile.school,
            curriculum: profile.curriculum,
            yearLevel: profile.yearLevel,
            initials: profile.initials,
            interests: profile.interests,
            portfolioPublic: !isPublic,
            leaderboardName: profile.leaderboardName,
            leaderboardOptIn: profile.leaderboardOptIn,
            memberId: profile.memberId,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not update: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _AppBar(
          snap: snap,
          uid: uid,
          isOwner: isOwner,
          onShare: () => _share(context),
          onTogglePublic: (v) => _togglePublic(context, snap.portfolioPublic),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Interests
              if (snap.interests.isNotEmpty) ...[
                _SectionLabel('Interests'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: snap.interests
                      .map(
                        (i) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGlow,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withAlpha(80),
                            ),
                          ),
                          child: Text(
                            i,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
              ],

              // Academic Subjects
              if (snap.subjects.isNotEmpty) ...[
                _SectionLabel('Academic Subjects'),
                ...snap.subjects.map((s) => _SubjectRow(s)),
                const SizedBox(height: 24),
              ],

              // Achievements
              if (snap.achievements.isNotEmpty) ...[
                _SectionLabel('Achievements & Awards'),
                ...snap.achievements.map((a) => _AchievementRow(a)),
                const SizedBox(height: 24),
              ],

              // Leadership
              if (snap.leadership.isNotEmpty) ...[
                _SectionLabel('Leadership & Activities'),
                ...snap.leadership.map((r) => _LeadershipRow(r)),
                const SizedBox(height: 24),
              ],

              // Competitions
              if (snap.competitions.isNotEmpty) ...[
                _SectionLabel('Competitions'),
                ...snap.competitions.map((c) => _CompetitionRow(c)),
                const SizedBox(height: 8),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

// ─── App bar ─────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  final PortfolioSnapshot snap;
  final String uid;
  final bool isOwner;
  final VoidCallback onShare;
  final ValueChanged<bool> onTogglePublic;

  const _AppBar({
    required this.snap,
    required this.uid,
    required this.isOwner,
    required this.onShare,
    required this.onTogglePublic,
  });

  @override
  Widget build(BuildContext context) {
    final initials = snap.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();
    final gciColor = snap.gciScore != null
        ? _scoreColor(snap.gciScore!)
        : AppColors.textMuted;

    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.surface, AppColors.surfaceElevated],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nav row
                Row(
                  children: [
                    if (Navigator.canPop(context))
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    const Spacer(),
                    if (isOwner) ...[
                      Row(
                        children: [
                          Text(
                            'Public',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Switch(
                            value: snap.portfolioPublic,
                            onChanged: onTogglePublic,
                            activeThumbColor: AppColors.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      ClickableCursor(
                        child: GestureDetector(
                          onTap: onShare,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGlow,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.primary.withAlpha(80),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.share_rounded,
                                  color: AppColors.primary,
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Share',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),

                // Hero: avatar + name + year
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.violet],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            snap.name,
                            style: Theme.of(
                              context,
                            ).textTheme.displayMedium?.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            snap.yearLevel,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          if (snap.gciScore != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.leaderboard_rounded,
                                  size: 13,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'GCI ${snap.gciScore}/1000',
                                  style: TextStyle(
                                    color: gciColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                if (!snap.portfolioPublic && isOwner) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.amber.withAlpha(60)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_off_rounded,
                          size: 12,
                          color: AppColors.amber,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Portfolio is private. Only you can see this',
                          style: TextStyle(
                            color: AppColors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _scoreColor(int score) {
    if (score >= 800) return AppColors.emerald;
    if (score >= 600) return AppColors.teal;
    if (score >= 400) return AppColors.gold;
    return AppColors.amber;
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ─── Subject row ──────────────────────────────────────────────────────────────

class _SubjectRow extends StatelessWidget {
  final Map<String, dynamic> data;
  const _SubjectRow(this.data);

  @override
  Widget build(BuildContext context) {
    final name = data['name'] as String? ?? '';
    final code = data['code'] as String? ?? '';
    final score = (data['score'] as num?)?.toDouble() ?? 0;
    final max = (data['maxScore'] as num?)?.toDouble() ?? 100;
    final pct = max == 0 ? 0.0 : score / max;
    final grade = _grade(pct);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontSize: 13),
                  ),
                  Text(
                    code,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              '${score.toStringAsFixed(0)}/${max.toStringAsFixed(0)}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                grade,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _grade(double pct) {
    if (pct >= 0.95) return 'A*';
    if (pct >= 0.80) return 'A';
    if (pct >= 0.70) return 'B+';
    if (pct >= 0.60) return 'B';
    if (pct >= 0.50) return 'C';
    return 'D';
  }
}

// ─── Achievement row ──────────────────────────────────────────────────────────

class _AchievementRow extends StatelessWidget {
  final Map<String, dynamic> data;
  const _AchievementRow(this.data);

  @override
  Widget build(BuildContext context) {
    final title = data['title'] as String? ?? '';
    final org = data['organization'] as String? ?? '';
    final desc = data['description'] as String? ?? '';
    final level = data['level'] as String? ?? '';
    final fmt = DateFormat('d MMM yyyy');
    final date = data['date'] != null
        ? fmt.format(DateTime.fromMillisecondsSinceEpoch(data['date'] as int))
        : '';

    final levelColor = switch (level) {
      'International' || 'National' => AppColors.amber,
      'State' => AppColors.teal,
      _ => AppColors.primary,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.amber.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.emoji_events_rounded,
                color: AppColors.amber,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(fontSize: 13),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: levelColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: levelColor.withAlpha(60)),
                        ),
                        child: Text(
                          level,
                          style: TextStyle(
                            color: levelColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    org,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      desc,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      date,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Leadership row ───────────────────────────────────────────────────────────

class _LeadershipRow extends StatelessWidget {
  final Map<String, dynamic> data;
  const _LeadershipRow(this.data);

  @override
  Widget build(BuildContext context) {
    final role = data['role'] as String? ?? '';
    final org = data['organization'] as String? ?? '';
    final period = data['period'] as String? ?? '';
    final count = data['memberCount'] as int? ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.teal.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.shield_rounded,
                color: AppColors.teal,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontSize: 13),
                  ),
                  Text(
                    '$org · $period',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (count > 0)
              Text(
                '$count members',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Competition row ──────────────────────────────────────────────────────────

class _CompetitionRow extends StatelessWidget {
  final Map<String, dynamic> data;
  const _CompetitionRow(this.data);

  @override
  Widget build(BuildContext context) {
    final name = data['name'] as String? ?? '';
    final isPast = data['isPast'] as bool? ?? false;
    final fmt = DateFormat('d MMM yyyy');
    final deadline = data['deadline'] != null
        ? fmt.format(
            DateTime.fromMillisecondsSinceEpoch(data['deadline'] as int),
          )
        : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.violet.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.emoji_events_outlined,
                color: AppColors.violet,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (deadline.isNotEmpty)
                    Text(
                      deadline,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: (isPast ? AppColors.textMuted : AppColors.emerald)
                    .withAlpha(20),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                isPast ? 'Completed' : 'Registered',
                style: TextStyle(
                  color: isPast ? AppColors.textMuted : AppColors.emerald,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
